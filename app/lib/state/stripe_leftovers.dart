import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/stripe_onboarding.dart';
import '../data/local_store.dart';
import '../data/repository/account_data_repository.dart';
import '../data/stripe/stripe_clean_up.dart';
import '../domain/stripe_leftovers.dart';
import '../domain/tip_jar.dart';
import 'auth_providers.dart';
import 'providers.dart';
import 'stripe_key_controller.dart';

/// What stays at Stripe after a band changed its Stripe account or was
/// deleted, until the artist says that everything is done. It is on the device's
/// disk, so a restart does not lose it, and only the account it belongs to sees
/// it. Everybody on this device does once that account is deleted, or when the
/// band is or was in the profile without an account.
///
/// It is saved before the server is asked, and stays out of sight until it is
/// known that the server did it ([StripeKeyController.settleLeftovers]).
class StripeLeftoversNotifier extends Notifier<List<KeptLeftovers>> {
  /// Kept already, but not to be shown yet: the clean-up still runs, or
  /// another dialog shows them.
  final _held = <LeftoversKey>{};

  LocalStore get _local => ref.read(localStoreProvider);

  /// Filled by [show], which the app calls at its start and whenever another
  /// account opens.
  @override
  List<KeptLeftovers> build() => const [];

  Future<void> show() async {
    if (!ref.mounted) return;
    state = [
      for (final kept in _local.readStripeLeftovers())
        if (!_held.contains(kept.key) && !kept.left.isEmpty && _due(kept)) kept,
    ];
    // Now: once the profile moves to an account, its link is gone from here.
    final never = {
      for (final kept in _local.readStripeLeftovers())
        if (!_held.contains(kept.key) && _neverDeleted(kept)) kept.key,
    };
    if (never.isNotEmpty) await _local.dropStripeLeftovers(never);
    if (!ref.mounted) return;
    // Not awaited: it tells the fan page, too, which can take long.
    unawaited(_finishDisconnects());
    await _forgetEnded();
  }

  /// The app was closed while a band without an account was disconnected. The
  /// artist has confirmed that, so it is finished now, and the list is due.
  Future<void> _finishDisconnects() async {
    for (final kept in _local.readStripeLeftovers()) {
      if (!_isLocalDisconnect(kept) || !_held.add(kept.key)) continue;
      try {
        final left = kept.unconfirmed!.newLink != null
            ? await _finishChange(kept)
            : await _finishDisconnect(kept);
        if (!ref.mounted) return;
        if (left == null) {
          _held.remove(kept.key);
          continue;
        }
        await settled(KeptLeftovers(
            kept.id, _asKnownNow(left, kept.unconfirmed!.bandId),
            uid: null));
      } catch (e) {
        // Locked keychain: the next look tries again.
        debugPrint('stripe disconnect: ${e.runtimeType}');
        _held.remove(kept.key);
        continue;
      }
      _held.remove(kept.key);
      await show();
    }
  }

  /// The list was saved when the artist confirmed. Since then it may have turned
  /// out that an account has band [bandId], too, and what its copy uses is not
  /// to be switched off ([OtherCopy]).
  StripeLeftovers _asKnownNow(StripeLeftovers left, String bandId) {
    final copy = ref.read(accountCopyProvider)(bandId);
    return !copy.exists || left.linkList.isEmpty
        ? left
        : left.withLinks([
            for (final link in left.linkList)
              if (link.inAccount || !copy.uses.contains(link.id))
                StripeLeftLink(link.id,
                    song: link.song,
                    inAccount: link.inAccount || copy.inDoubt(link.id)),
          ]);
  }

  /// The band has a key of another Stripe account, and the old key is gone.
  /// Returns what stays in the old account, or null while the fan page may still
  /// send fans to it: an artist who follows the list then would leave them with
  /// a card button that does nothing. After a day the list is due all the same,
  /// because the tips go to an account the artist has left.
  Future<StripeLeftovers?> _finishChange(KeptLeftovers kept) async {
    final mark = kept.unconfirmed!;
    // Another account may be open.
    final repo =
        LocalStoreRepository(_local, () => ref.read(secureStoreProvider));
    final keys = ref.read(stripeKeyProvider.notifier);
    if (!await keys.takesNewLink(repo, mark.bandId, mark.newLink!,
        replaces: kept.id)) {
      // Closed before the new key was saved: the band goes on as it was.
      return const StripeLeftovers(bandName: '');
    }
    final shown = await keys.followTipLink(repo, mark.bandId,
        gone: [for (final link in kept.left.linkList) link.id]);
    return shown || mark.agedAt(DateTime.now()) ? kept.left : null;
  }

  /// Returns what stays at Stripe. The band lets go before Stripe is asked: a
  /// slow network must not leave a dead tip link on Home, and what the artist
  /// connects meanwhile is not touched.
  Future<StripeLeftovers> _finishDisconnect(KeptLeftovers kept) async {
    const nothing = StripeLeftovers(bandName: '');
    final bandId = kept.unconfirmed!.bandId;
    final keys = ref.read(stripeKeyProvider.notifier);
    // Another account may be open.
    final repo =
        LocalStoreRepository(_local, () => ref.read(secureStoreProvider));
    // Throws when the keychain is locked, and then nothing may go.
    final key = await repo.readApiKey(bandId);
    if (!ref.mounted) return nothing;
    // The band is in an account by now, and its links with it.
    if (!(_local.readAccountsRegistry()?.contains(bandId) ?? false) &&
        _local.accountHasToo(bandId)) {
      return nothing;
    }
    // The list doubts a link that the notes say an account uses: nobody could
    // ask that account when the artist confirmed. The doubt stays.
    final noted = ref.read(accountCopyProvider)(bandId).uses;
    final cleanUp = await keys.cleanUpFor(bandId,
        data: repo,
        unsure: kept.left.linkList
            .any((link) => link.inAccount && noted.contains(link.id)));
    if (!ref.mounted) {
      cleanUp.requests?.close();
      return nothing;
    }
    if (!leavesWith(repo, bandId, kept.id)) {
      cleanUp.requests?.close();
      // Without a tip link only the links of the songs are still to go. With
      // another one the artist has connected Stripe again.
      if (repo.readTipJar(bandId) == null) {
        await keys.followTipLink(repo, bandId);
      }
      return kept.left;
    }
    // While the band still has the links.
    await keys.noteOwnPageLinks(repo, bandId);
    await ref.read(appStateProvider.notifier).disconnectStripe(repo, bandId);
    final (left, _) = await (
      _runAgain(cleanUp, kept.left),
      keys.followTipLink(repo, bandId, gone: cleanUp.linkIds, key: key),
    ).wait;
    return left;
  }

  /// [before] is what the first try left, as far as it got.
  static Future<StripeLeftovers> _runAgain(
      StripeCleanUp cleanUp, StripeLeftovers before) async {
    if (!cleanUp.possible) return before;
    try {
      return await cleanUp.run();
    } catch (_) {
      return before;
    }
  }

  static bool _isLocalDisconnect(KeptLeftovers kept) =>
      kept.uid == null && kept.unconfirmed?.leaving == StripeLeaving.disconnect;

  /// The session of an account that was perhaps deleted has ended by itself.
  /// The note of the try goes once nothing is left to show. The account and its
  /// key stay until it is known that it was deleted ([DeletedAccounts]).
  Future<void> _forgetEnded() async {
    final ended = {
      for (final uid in _triedToDelete())
        if (!_signedIn(uid)) uid,
    };
    for (final uid in ended) {
      if (!ref.mounted) return;
      final all = _local.readStripeLeftovers().where((kept) => kept.uid == uid);
      if (all.every((kept) => kept.isAccountTry)) {
        await _local.dropStripeLeftovers({for (final kept in all) kept.key});
      }
    }
  }

  /// The app was closed before it deleted the profile of [kept], which has no
  /// account: this device alone knows that, and the profile has its link still.
  bool _neverDeleted(KeptLeftovers kept) {
    final mark = kept.unconfirmed;
    return kept.uid == null &&
        mark?.leaving == StripeLeaving.profile &&
        leavesWith(LocalStoreRepository(_local, () => ref.read(secureStoreProvider)),
            mark!.bandId, kept.id);
  }

  /// The accounts of which nobody knows whether they are deleted. Without one
  /// whose answer is still awaited.
  Set<String> _triedToDelete() => {
        for (final kept in _local.readStripeLeftovers())
          if (kept.unconfirmed?.leaving == StripeLeaving.account &&
              !_held.contains(kept.key))
            ?kept.uid,
      };

  /// Whether an earlier try to delete account [uid] may have come through.
  bool maybeDeleted(String uid) => _triedToDelete().contains(uid);

  /// The same, and also while its answer is still awaited.
  bool triedToDelete(String uid) => _local.readStripeLeftovers().any((kept) =>
      kept.uid == uid &&
      kept.unconfirmed?.leaving == StripeLeaving.account);

  bool _due(KeptLeftovers kept) {
    final uid = kept.uid;
    if (uid == null) return !_neverDeleted(kept) && !_isLocalDisconnect(kept);
    return switch (kept.unconfirmed?.leaving) {
      null => uid == ref.read(authControllerProvider).user?.uid,
      // Nobody can ask any more whether the account is gone, and the artist
      // did want to delete it.
      StripeLeaving.account => !_signedIn(uid),
      // Goes with the account.
      StripeLeaving.profile ||
      StripeLeaving.disconnect =>
        !_signedIn(uid) && _triedToDelete().contains(uid),
    };
  }

  /// Another account may be open while this one is still signed in.
  bool _signedIn(String uid) =>
      ref.read(authControllerProvider).user?.uid == uid ||
      ref
              .read(accountSessionsProvider)
              .sessionFor(uid)
              ?.auth
              .currentUser
              ?.uid ==
          uid;

  /// The artist says that everything in [seen] is done, or it is known to be.
  Future<void> read(Iterable<KeptLeftovers> seen) async {
    final keys = {for (final kept in seen) kept.key};
    _held.removeAll(keys);
    await _local.dropStripeLeftovers(keys);
    await show();
    if (ref.mounted) _takeOffPages(seen);
  }

  /// A page that an account uses, too, showed the links of [seen] as long as a
  /// list named them. They are off now, and leave it. Best effort: the daily
  /// refresh of the page takes off what stays.
  void _takeOffPages(Iterable<KeptLeftovers> seen) {
    final off = {
      for (final kept in seen)
        for (final link in kept.left.linkList)
          if (!link.inAccount) link.id,
    };
    if (off.isEmpty) return;
    // Another account may be open.
    final repo =
        LocalStoreRepository(_local, () => ref.read(secureStoreProvider));
    for (final band in repo.listBands()) {
      final used = {
        ?repo.readTipJar(band.id)?.paymentLinkId,
        ...repo.readBandSettings(band.id).songRequests.stripeLinkTargets.keys,
      };
      final gone = off
          .intersection(_local.readOwnPageLinks(band.id).values.toSet())
          .difference(used);
      if (gone.isEmpty) continue;
      unawaited(ref
          .read(stripeKeyProvider.notifier)
          .followTipLink(repo, band.id, gone: gone));
    }
  }

  /// Keeps [kept] for a dialog that is about to show them itself. [read] or
  /// [release] follows.
  Future<void> hold(KeptLeftovers kept) async {
    _held.add(kept.key);
    await _local.keepStripeLeftovers(kept);
  }

  Future<void> release(KeptLeftovers kept) async {
    _held.remove(kept.key);
    await show();
  }

  /// The artist has closed the list with [seen] and wants to do it another time.
  Future<void> later(Iterable<KeptLeftovers> seen) async {
    final keys = {for (final kept in seen) kept.key};
    for (final kept in _local.readStripeLeftovers()) {
      if (keys.contains(kept.key) && !kept.later) {
        await _local.keepStripeLeftovers(kept.forLater());
      }
    }
    _held.removeAll(keys);
    await show();
  }

  /// Lists of account [uid] of which nobody knows yet whether they are due.
  /// Without the ones whose answer is still awaited.
  List<KeptLeftovers> unconfirmed(String uid) => [
        for (final kept in _local.readStripeLeftovers())
          if (kept.uid == uid &&
              kept.unconfirmed != null &&
              !_held.contains(kept.key))
            kept,
      ];

  /// Right before the server is asked to let go of the bands of [cleanUps]:
  /// saves everything there is, so that a lost answer or a closed app does not
  /// lose it. [confirm], [refused] or [unclear] follows. The bands are of
  /// account [of], or of the open one. When the app [resumes] a disconnect, it
  /// stays known that the artist connects again. With [newLink] a band without
  /// an account gets a key of another Stripe account, and this tip link.
  Future<StripeLeavingAttempt> begin(
      StripeLeaving leaving, List<StripeCleanUp> cleanUps,
      {String? of, bool resumes = false, TipJar? newLink}) async {
    // Without an account a list belongs to whoever has the device. An account can
    // open while such a band gets its new link.
    final local = newLink != null ||
        leaving != StripeLeaving.account &&
            ref.read(accountDataRepositoryProvider) is LocalStoreRepository;
    final uid =
        local ? null : of ?? ref.read(authControllerProvider).user?.uid;
    final own = [
      for (final cleanUp in cleanUps)
        if ((local || uid != null) && !cleanUp.all.isEmpty) cleanUp,
    ];
    // A link that an earlier try switched off is still off.
    final off = _local.readOffTipLinks();
    final now = DateTime.now().millisecondsSinceEpoch;
    final next = [
      if (uid != null && leaving == StripeLeaving.account)
        KeptLeftovers.accountTry(uid, atMs: now),
      for (final cleanUp in own)
        _unconfirmed(cleanUp, uid, leaving, now,
            tipLinkOff: leaving == StripeLeaving.disconnect &&
                off.contains(cleanUp.id),
            connectingAgain:
                resumes && isConnectingAgain(uid!, cleanUp.bandId),
            newLink: newLink),
    ];
    final keys = {for (final kept in next) kept.key};
    final attempt = StripeLeavingAttempt._(uid, leaving, own, keys, [
      for (final kept in _local.readStripeLeftovers())
        if (keys.contains(kept.key)) kept,
    ]);
    _held.addAll(keys);
    await _local.replaceStripeLeftovers(keys, next);
    return attempt;
  }

  static KeptLeftovers _unconfirmed(StripeCleanUp cleanUp, String? uid,
          StripeLeaving leaving, int? atMs,
          {bool tipLinkOff = false,
          bool connectingAgain = false,
          TipJar? newLink}) =>
      KeptLeftovers(
        cleanUp.id,
        cleanUp.all,
        uid: uid,
        unconfirmed: UnconfirmedLeaving(
          leaving,
          bandId: cleanUp.bandId,
          connectionId: cleanUp.connectionId,
          endpointIds: cleanUp.possible ? cleanUp.endpointIds : const [],
          linkIds: cleanUp.possible ? cleanUp.linkIds : const [],
          atMs: atMs,
          tipLinkOff: tipLinkOff,
          connectingAgain: connectingAgain,
          newLink: newLink,
        ),
      );

  /// The server still has the bands of [old], the lists of the same try as
  /// [any]: [cleanUps] is what they have at Stripe now, and what the lists say
  /// from here on. A band that has a list of another kind keeps that one.
  Future<void> follow(KeptLeftovers any, List<KeptLeftovers> old,
      List<StripeCleanUp> cleanUps) async {
    final uid = any.uid!;
    final mark = any.unconfirmed!;
    final keys = {for (final kept in old) kept.key};
    final others = [
      for (final kept in _local.readStripeLeftovers())
        if (!keys.contains(kept.key)) kept,
    ];
    bool taken(StripeCleanUp cleanUp) => others.any((kept) =>
        kept.uid == uid && (kept.id == cleanUp.id ||
            kept.unconfirmed?.bandId == cleanUp.bandId));
    await _local.replaceStripeLeftovers(keys, [
      for (final cleanUp in cleanUps)
        if (!cleanUp.all.isEmpty && !taken(cleanUp))
          _unconfirmed(cleanUp, uid, mark.leaving, mark.atMs),
    ]);
  }

  /// The clean-up of [attempt] ran before the server was asked, and only
  /// [left] stays.
  Future<void> narrow(StripeLeavingAttempt attempt, StripeLeftovers left) async {
    for (final cleanUp in attempt.cleanUps) {
      await _switchedOff(cleanUp, left);
    }
    for (final kept in _of(attempt)) {
      await _local.keepStripeLeftovers(KeptLeftovers(
        kept.id,
        left,
        uid: kept.uid,
        unconfirmed: kept.unconfirmed!
            .copyWith(endpointIds: const [], linkIds: const []),
      ));
    }
  }

  /// The disconnect of [attempt] has switched the tip link off.
  Future<void> tipLinkIsOff(StripeLeavingAttempt attempt) async {
    for (final kept in _of(attempt)) {
      await _local.keepStripeLeftovers(kept.withTipLinkOff());
    }
  }

  /// The disconnects of band [bandId] of account [uid] that are not finished.
  List<KeptLeftovers> _openDisconnects(String? uid, String bandId) => [
        for (final kept in _local.readStripeLeftovers())
          if (kept.uid == uid &&
              kept.unconfirmed?.leaving == StripeLeaving.disconnect &&
              kept.unconfirmed!.bandId == bandId)
            kept,
      ];

  /// The artist wants band [bandId] on Stripe again: pressed "Connect", or went
  /// for a key.
  Future<void> connectingAgain(String uid, String bandId) async {
    for (final kept in _openDisconnects(uid, bandId)) {
      await _local.keepStripeLeftovers(kept.withConnectingAgain());
    }
  }

  bool isConnectingAgain(String uid, String bandId) =>
      _openDisconnects(uid, bandId)
          .any((kept) => kept.unconfirmed!.connectingAgain);

  /// The links that band [bandId], which has no account, left in other Stripe
  /// accounts while its fan page may still have them.
  Set<String> linksOfOpenChanges(String bandId) => {
        for (final kept in _openDisconnects(null, bandId))
          if (kept.unconfirmed!.newLink != null)
            for (final link in kept.left.linkList) link.id,
      };

  /// Band [bandId] of account [uid] is disconnected, or connected again: no
  /// disconnect of it is open any more. Null is the profile without an account.
  /// With [link] only what is about that tip link: the band can have left others
  /// in other Stripe accounts.
  Future<void> closeDisconnect(String? uid, String bandId, {String? link}) {
    final keys = {
      for (final kept in _openDisconnects(uid, bandId))
        if (link == null || kept.id == link) kept.key,
    };
    _held.removeAll(keys);
    return _local.dropStripeLeftovers(keys);
  }

  /// The server did it. [cleanUp] follows, and shows what stays.
  Future<void> confirm(StripeLeavingAttempt attempt) async {
    final uid = attempt.uid;
    if (attempt.leaving == StripeLeaving.account) {
      if (uid != null) await _local.disownStripeLeftovers(uid);
      // The lists belong to nobody now, and the clean-up still runs.
      _held
        ..removeAll(attempt._keys)
        ..addAll([
          for (final cleanUp in attempt.cleanUps) (uid: null, id: cleanUp.id),
        ]);
      return;
    }
    for (final kept in _of(attempt)) {
      await settled(KeptLeftovers(kept.id, kept.left, uid: uid));
    }
  }

  /// The server did nothing. What an earlier attempt of unknown outcome had
  /// saved is kept: this refusal says nothing about that one.
  Future<void> refused(StripeLeavingAttempt attempt, {bool ask = true}) async {
    await _local.replaceStripeLeftovers(attempt._keys, [
      for (final kept in attempt._before)
        // Perhaps the artist went to connect again only during this try.
        kept.uid != null &&
                kept.unconfirmed?.leaving == StripeLeaving.disconnect &&
                isConnectingAgain(kept.uid!, kept.unconfirmed!.bandId)
            ? kept.withConnectingAgain()
            : kept,
    ]);
    await unclear(attempt, ask: ask);
  }

  /// It is known that the band let go, and that [kept] is what stays, in place of
  /// the list [before], whose account may be gone.
  Future<void> settled(KeptLeftovers kept, {KeptLeftovers? before}) async {
    final keys = {kept.key, ?before?.key};
    if (kept.left.isEmpty) _held.removeAll(keys);
    await _local.replaceStripeLeftovers(
        keys, [if (!kept.left.isEmpty) kept]);
  }

  /// Nobody knows what the server did, or a disconnect stopped half-way. The
  /// app looks into it at once, unless this is what it was doing ([ask]).
  Future<void> unclear(StripeLeavingAttempt attempt, {bool ask = true}) async {
    _held.removeAll(attempt._keys);
    await show();
    if (!ref.mounted || !ask) return;
    unawaited(
        ref.read(stripeKeyProvider.notifier).settleLeftovers(ask: true));
  }

  List<KeptLeftovers> _of(StripeLeavingAttempt attempt) => [
        for (final kept in _local.readStripeLeftovers())
          if (attempt._keys.contains(kept.key) && kept.unconfirmed != null) kept,
      ];

  /// What [cleanUp] has switched off is in no list any more, whoever's it is.
  Future<void> _switchedOff(StripeCleanUp cleanUp, StripeLeftovers left) =>
      _local.dropLeftLinks({
        for (final link in cleanUp.all.linkList)
          if (cleanUp.linkIds.contains(link.id)) link.id,
      }.difference({for (final link in left.linkList) link.id}));

  /// Runs [cleanUps] after [confirm] and shows what really stays.
  Future<void> cleanUp(List<StripeCleanUp> cleanUps) async {
    for (final cleanUp in cleanUps) {
      final left = await cleanUp.runAfterwards();
      final kept = _local
          .readStripeLeftovers()
          .where((kept) => kept.id == cleanUp.id && _held.contains(kept.key))
          .firstOrNull;
      if (kept != null) {
        left.isEmpty
            ? await _local.dropStripeLeftovers({kept.key})
            : await _local.keepStripeLeftovers(
                KeptLeftovers(kept.id, left, uid: kept.uid));
      }
      await _switchedOff(cleanUp, left);
      _held.removeWhere((key) => key.id == cleanUp.id);
    }
    await show();
  }
}

/// One try to let go of bands, from before the server is asked to its answer.
class StripeLeavingAttempt {
  const StripeLeavingAttempt._(
      this.uid, this.leaving, this.cleanUps, this._keys, this._before);

  final String? uid;
  final StripeLeaving leaving;
  final List<StripeCleanUp> cleanUps;

  /// What is kept for this try.
  final Set<LeftoversKey> _keys;

  /// What was kept for the same bands until this try.
  final List<KeptLeftovers> _before;

  /// An earlier try to delete the account may have come through.
  bool get again => _before
      .any((kept) => kept.unconfirmed?.leaving == StripeLeaving.account);
}

final stripeLeftoversProvider =
    NotifierProvider<StripeLeftoversNotifier, List<KeptLeftovers>>(
        StripeLeftoversNotifier.new);

/// Whether band [bandId] of [data] still has what the list [id] was made for:
/// its tip link, or a song link when it has no tip link.
bool leavesWith(AccountDataRepository data, String bandId, String id) {
  final jar = data.readTipJar(bandId);
  return jar != null
      ? jar.paymentLinkId == id
      : data
          .readBandSettings(bandId)
          .songRequests
          .stripeLinkTargets
          .containsKey(id);
}

/// What the bands of [repo] use at Stripe, as far as this device knows. Null
/// while it knows nothing about them yet.
StripeInUse? stripeInUse(AccountDataRepository repo) {
  if (!repo.isWarm) return null;
  final links = <String>{};
  final webhooks = <String>{};
  var songLinks = false;
  for (final band in repo.listBands()) {
    final songs =
        repo.readBandSettings(band.id).songRequests.stripeLinkTargets.keys;
    links.addAll([?repo.readTipJar(band.id)?.paymentLinkId, ...songs]);
    songLinks = songLinks || songs.isNotEmpty;
    final connection = repo.readStripeConnection(band.id);
    webhooks.addAll([
      ?connection?.endpointId,
      if (connection?.connectionId case final id?) stripeWebhookUrl(id),
    ]);
  }
  return StripeInUse(links: links, webhooks: webhooks, songLinks: songLinks);
}

/// [stripeInUse] of the open account, for a widget that is built again when it
/// changes.
StripeInUse? watchStripeInUse(WidgetRef ref) {
  ref.watch(repoRevisionProvider);
  // The local profile has no revision, only its state.
  ref.watch(appStateProvider.select((app) => (
        app.tipJar?.paymentLinkId,
        app.stripeConnection?.connectionId,
        app.band.songRequests,
        app.accounts.length,
      )));
  return stripeInUse(ref.watch(accountDataRepositoryProvider));
}

/// [all] without what the artist's bands use again, also when another device
/// connected them. Switching that off would cost the artist their tips, so
/// nothing is named while this device does not know what they use ([used] is
/// null).
List<KeptLeftovers> stillToCleanUp(
        List<KeptLeftovers> all, StripeInUse? used) =>
    [
      if (used != null)
        for (final kept in all)
          if (kept.without(used) case final rest when !rest.left.isEmpty) rest,
    ];

/// Counts up when it turns out that the open account was deleted after all,
/// and the app has left it: somebody has to tell the artist.
class AccountGoneNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void tell() => state++;
}

final accountGoneProvider =
    NotifierProvider<AccountGoneNotifier, int>(AccountGoneNotifier.new);

/// The same after the artist signed this device out of the open account from
/// another one.
final signedOutHereProvider =
    NotifierProvider<AccountGoneNotifier, int>(AccountGoneNotifier.new);

/// Counts up right before the app leaves the open account, because it was
/// deleted or this device was signed out of it: the pages above the first one
/// are about it, and close.
final accountClosingProvider =
    NotifierProvider<AccountGoneNotifier, int>(AccountGoneNotifier.new);
