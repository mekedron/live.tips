import 'package:flutter/foundation.dart';

import '../../core/stripe_onboarding.dart';
import '../../domain/stripe_connection.dart';
import '../../domain/stripe_device_state.dart';
import '../../domain/stripe_leftovers.dart';
import '../../domain/tip_jar.dart';
import '../local_store.dart';
import '../repository/account_data_repository.dart';
import '../repository/firestore_repository.dart';
import 'stripe_clean_up.dart';
import 'stripe_client.dart';
import 'stripe_hook_api.dart';
import 'stripe_requests.dart';

/// Why a key was not connected. Nothing is saved then, except after [offline]
/// and [server], where the next start of the app finishes what it can. An
/// attempt it was finishing also survives [terms].
enum StripeConnectFailure {
  /// A permission is missing; [StripeConnectException.checks] names it.
  permissions,

  /// Stripe does not accept the key at all.
  invalid,

  /// The key cannot see the band's tip link: another Stripe account.
  account,

  /// Test against live.
  mode,

  /// Stripe could not be reached.
  offline,

  /// live.tips could not be reached, or refused.
  server,

  /// Another device connected the band a moment ago.
  elsewhere,

  /// The artist has not accepted the current terms, and the webhook may not
  /// exist before that. Nothing was created.
  terms,
}

class StripeConnectException implements Exception {
  const StripeConnectException(this.failure,
      {this.checks, this.needsLive, this.outage = false});

  final StripeConnectFailure failure;

  /// With [StripeConnectFailure.mode]: the mode the key has to be in.
  final bool? needsLive;
  final KeyCheckResult? checks;

  /// With [StripeConnectFailure.offline]: Stripe did answer, only not now.
  final bool outage;

  @override
  String toString() => 'StripeConnectException(${failure.name})';
}

/// The words and the currency for a tip link that has to be created.
typedef TipPageDraft = ({
  String currency,
  String displayName,
  String thankYouMessage,
});

class StripeConnectResult {
  const StripeConnectResult({
    required this.jar,
    required this.hadTipLink,
    required this.newTipLink,
    required this.oldKeyTail,
    this.oldKeyLive,
    this.leftLinks = const [],
    this.pageHasOldLink = false,
  });

  /// The band's tip link now.
  final TipJar jar;

  /// The band had a tip link before, and whether it has another one now.
  final bool hadTipLink;
  final bool newTipLink;

  /// The last four characters of the key the band used until now. Null when
  /// there was none, or when it is this same key.
  final String? oldKeyTail;

  /// The mode of the key the band used until now. Null when there was none.
  final bool? oldKeyLive;

  /// The links of the account the band left.
  final List<String> leftLinks;

  /// The tip page could not be told: it still takes cards for the Stripe account
  /// the band left, until the app reaches it.
  final bool pageHasOldLink;

  bool get changedAccount => hadTipLink && newTipLink;
}

enum StripeCheckVerdict {
  /// Nothing to check: no key here, no tip link, or the band has not moved.
  nothing,

  /// The key works, and Stripe reports to the server.
  healthy,

  /// The key belongs to another Stripe account or mode. It stays on the
  /// device and is not used.
  unfit,

  /// The key works but may not create the webhook.
  needsPermission,

  /// The webhook has to be created, which waits until the artist accepts the
  /// current terms.
  needsTerms,
}

/// Connects a band's Stripe key that lives on this device, and keeps that
/// connection working. The key goes to Stripe and into the keychain; the
/// server gets the webhook's signing secret and never the key.
class StripeConnector {
  StripeConnector({
    required this.repo,
    required this.local,
    required this.api,
    required this.clientFor,
    required this.guest,
    required this.termsAccepted,
    required this.stillHere,
    required this.takesChanges,
    required this.beforeLeaving,
    required this.afterConnect,
    this.repairDelay = Duration.zero,
  });

  final FirestoreRepository repo;
  final LocalStore local;
  final StripeHookApi api;
  final StripeClient Function(String key) clientFor;

  /// A guest has one device, so there is nobody for the server to tell: no
  /// webhook, and the device asks Stripe itself.
  final bool guest;

  /// Asks the server whether the artist has accepted the current terms. They
  /// cover what Stripe reports, so no webhook is created before that. A guest
  /// has none and is not asked.
  final Future<bool> Function() termsAccepted;

  /// Whether the account is still signed in on this device. A key must not
  /// arrive in the keychain after the sign-out has cleared it.
  final bool Function() stillHere;

  /// Whether the account can learn of a change. While its sign-in has ended
  /// nothing is made at Stripe for it.
  final bool Function() takesChanges;

  /// Runs before the links of the Stripe account the band leaves go off: its fan
  /// page has to show the new one by then. An error stops the connect there. The
  /// old key and the old links are still in place, and the next try or the next
  /// check goes on.
  final Future<void> Function(
      String bandId, TipJar jar, List<String> leaving) beforeLeaving;

  /// What the rest of the app has to do once the band's key is saved. An error
  /// means that it has to be done again, and false that the database has not
  /// confirmed all of it.
  final Future<bool> Function(String bandId, StripeConnectResult result)
      afterConnect;

  /// How long a broken connection is watched before it is repaired.
  final Duration repairDelay;

  StripeDeviceState _notes(String bandId) =>
      local.readStripeDeviceState(bandId);

  Future<void> _note(String bandId,
          StripeDeviceState Function(StripeDeviceState) change) =>
      local.saveStripeDeviceState(bandId, change(_notes(bandId)));

  // --- Connecting ---

  /// Makes [key] this band's key on this device.
  ///
  /// The band's tip link is kept when the key can see it. When it cannot, only
  /// [changeAccount] goes on, with a new link; that is the artist's decision.
  Future<StripeConnectResult> connect(
    String bandId,
    String key, {
    required TipPageDraft draft,
    bool changeAccount = false,
  }) async {
    // First, so that a no leaves nothing behind.
    await _requireTerms();
    var band = await _fetch(bandId);
    final unfinished = await repo.readPendingKey(bandId);
    if (unfinished != null && _accepted(bandId, band)) {
      final done = await _finish(bandId, unfinished);
      if (unfinished == key) return done;
      band = await _fetch(bandId);
    } else if (_notes(bandId).taken) {
      await leaveBehind(bandId, band);
      // The band had that link and lost it again: it may be switched off.
      await _note(bandId, (n) => n.copyWith(pendingJar: null));
    }
    final oldJar = band.tipJar;
    if (oldJar != null &&
        !changeAccount &&
        stripeKeyIsLive(key) != oldJar.livemode) {
      // The key itself says so: nothing to ask Stripe.
      throw StripeConnectException(StripeConnectFailure.mode,
          needsLive: oldJar.livemode);
    }
    final requests = StripeRequests(clientFor(key));
    try {
      final checks = await _atStripe(
          () => requests.checkKeyPermissions(webhook: !guest));
      if (!checks.allOk) {
        throw StripeConnectException(StripeConnectFailure.permissions,
            checks: checks);
      }
      final misfit = oldJar == null
          ? null
          : await _atStripe(() => misfitOf(requests, key, oldJar));
      if (misfit != null && !changeAccount) throw StripeConnectException(misfit);

      final fits = oldJar != null && misfit == null;
      await _leaveAttempt(bandId, unfinished, key, requests, band,
          draft: fits ? null : draft);
      final oldKey = band.connection == null
          ? await repo.readApiKey(bandId)
          : null;
      await _note(
          bandId,
          (n) => n.copyWith(
                leavingLinks: fits || oldJar == null
                    ? const []
                    : [
                        oldJar.paymentLinkId,
                        ...{
                          ...band.settings.songRequests.stripeLinkTargets.keys,
                          ...n.replacedLinks,
                        }..remove(oldJar.paymentLinkId),
                      ],
                leavingSongs: fits || oldJar == null
                    ? const {}
                    : band.settings.songRequests.stripeLinkTargets
                        .map((id, song) => MapEntry(id, song.title)),
                leavingName: fits ? null : oldJar?.displayName,
                oldKeyHint: oldKey == null || oldKey.length < 12
                    ? band.connection?.keyHint
                    : stripeKeyHint(oldKey),
                taken: false,
                connected: false,
              ));
      if (!takesChanges()) throw _gone;
      final TipJar jar;
      if (fits) {
        jar = oldJar;
        await _switchOn(requests, oldJar,
            songs: band.settings.songRequests.stripeLinkTargets.keys);
        // It would pass for a new link.
        await _note(bandId, (n) => n.copyWith(pendingJar: null));
      } else {
        jar = await _newJar(bandId, key, requests, draft);
      }
      return await _connect(bandId, key, requests, band, jar: jar, kept: fits);
    } finally {
      requests.close();
    }
  }

  /// Before [key] takes the place of an attempt that was cut off: what that one
  /// made at Stripe and this one does not go on with. [draft] is what a new tip
  /// link would say, and null when the band keeps the one it has.
  ///
  /// In the same Stripe account [key] can do it, and [_register] looks for the
  /// webhook. In another one only the key of that attempt can: [unfinished], or
  /// the band's own when it was a repair. What stays there is kept for the
  /// artist, and stops nothing here.
  Future<void> _leaveAttempt(String bandId, String? unfinished, String key,
      StripeRequests requests, StripeBand band,
      {required TipPageDraft? draft}) async {
    final StripeDeviceState(pendingJar: made, :reservedId, :reservedJar) =
        _notes(bandId);
    if (made == null && reservedId == null || _accepted(bandId, band)) return;
    final jar = made ?? reservedJar ?? band.tipJar;
    if (jar != null &&
        await _atStripe(() => misfitOf(requests, key, jar)) == null) {
      if (made == null || draft != null && _says(made, draft)) return;
      return _undoAttempt(bandId, requests, key, waits: true);
    }

    final oldKey =
        unfinished ?? (made == null ? await repo.readApiKey(bandId) : null);
    final old = oldKey == null ? null : StripeRequests(clientFor(oldKey));
    await _undoAttempt(bandId, old, oldKey ?? key, waits: false);
    old?.close();
    await repo.deletePendingKey(bandId);
  }

  /// Removes at Stripe what the noted attempt made there: its webhook and its
  /// tip link. The caller knows that the band uses neither. [requests] works
  /// with [key], the key of that attempt, and is null when that key is gone.
  ///
  /// What stays is kept for the artist. After the server took the connect, only
  /// a link that no other device can know is: whoever took the band from there
  /// has told the artist the rest.
  ///
  /// An outage passes. With [waits] it is thrown, and the notes stay for the
  /// next try.
  Future<void> _undoAttempt(
      String bandId, StripeRequests? requests, String key,
      {required bool waits}) async {
    final StripeDeviceState(
      pendingJar: made,
      :reservedId,
      :reservedEndpoint,
      :reservedJar,
      :taken,
      :linkSaved
    ) = _notes(bandId);

    Future<bool> stays(Future<void> Function(StripeRequests) remove) async {
      if (requests == null) return true;
      try {
        await _atStripe(() => remove(requests));
        return false;
      } on StripeConnectException catch (e) {
        if (waits && e.failure == StripeConnectFailure.offline) rethrow;
      } catch (_) {}
      return true;
    }

    final webhook = reservedId != null &&
        await stays((requests) => _deleteReporting(requests, reservedId));
    final link = made != null &&
        await stays((requests) async {
          final id = made.paymentLinkId;
          // A key that may not change it can still see that it is off.
          if (await requests.linkActive(id) == false) return;
          await requests.deactivatePaymentLink(id);
        });
    final namesWebhook = webhook && !taken;
    final namesLink = link && !(taken && linkSaved);
    if (namesLink || namesWebhook) {
      final url = reservedId == null ? null : stripeWebhookUrl(reservedId);
      await local.keepStripeLeftovers(KeptLeftovers(
        made?.paymentLinkId ?? url!,
        StripeLeftovers.listing(
          bandName: _nameOf(bandId),
          pageName: made?.displayName,
          webhook: namesWebhook ? url : null,
          webhookIds: [if (namesWebhook) ?reservedEndpoint],
          linkList: [if (namesLink) StripeLeftLink(made.paymentLinkId)],
          livemode: (made ?? reservedJar)?.livemode ?? stripeKeyIsLive(key),
        ),
        uid: repo.uid,
      ));
    }
    await _note(
        bandId,
        (n) => n.copyWith(
            pendingJar: null,
            reservedId: null,
            reservedEndpoint: null,
            reservedJar: null));
  }

  static bool _says(TipJar jar, TipPageDraft draft) =>
      jar.currency == draft.currency && jar.displayName == draft.displayName;

  String _nameOf(String bandId) =>
      repo.listBands().where((b) => b.id == bandId).firstOrNull?.name ?? '';

  Future<void> _requireTerms() async {
    if (guest || await _atServer(termsAccepted)) return;
    throw const StripeConnectException(StripeConnectFailure.terms);
  }

  /// From "the key and the link fit together" to "everything is done".
  Future<StripeConnectResult> _connect(
    String bandId,
    String key,
    StripeRequests requests,
    StripeBand band, {
    required TipJar jar,
    required bool kept,
  }) async {
    if (!stillHere()) throw _gone;
    await repo.writePendingKey(bandId, key);
    await _note(bandId, (n) => n.copyWith(givenUp: false));
    try {
      if (guest) {
        // The server lets go of the key it held, if it did. It keeps the tip
        // page: only the notifier's disconnect clears that.
        if (band.connection case final old?) {
          await _atServer(() =>
              repo.disconnectStripe(bandId, connectionId: old.connectionId));
        }
      } else {
        await _register(bandId, key, requests, band, jar: jar, kept: kept);
      }
    } catch (e) {
      // After the first two nobody can say how far this got, and the third only
      // waits for the artist: the notes stay, and resuming sorts it out. Every
      // other failure is final.
      final unknown = e is StripeConnectException &&
          (e.failure == StripeConnectFailure.offline ||
              e.failure == StripeConnectFailure.server ||
              e.failure == StripeConnectFailure.terms);
      // Without a connection the next start of the app forgets it.
      if (!unknown) {
        await _bestEffort(() => _forgetAttempt(bandId, requests, key));
      }
      if (!stillHere()) await repo.deletePendingKey(bandId);
      rethrow;
    }
    return _finish(bandId, key);
  }

  static const _gone = StripeConnectException(StripeConnectFailure.server);

  /// Whether the server has taken the connect these notes are about.
  bool _accepted(String bandId, StripeBand band) {
    final notes = _notes(bandId);
    return notes.reservedId != null &&
            notes.reservedId == band.connection?.connectionId ||
        notes.pendingJar != null &&
            notes.pendingJar!.paymentLinkId == band.tipJar?.paymentLinkId;
  }

  /// Everything after the server took the connection. The key that is not
  /// confirmed and the notes about the attempt go last, so whatever stops this
  /// in the middle, the next check does it again from the start. Nothing here
  /// may drop the attempt: the server already listens to it.
  ///
  /// The same goes for a database that does not answer: the app may be closed
  /// before it has the new link. The next check brings it the link then.
  Future<StripeConnectResult> _finish(String bandId, String key) async {
    // First: another device can disconnect the band from here on.
    await _note(bandId, (n) => n.copyWith(taken: true));
    final notes = _notes(bandId);
    var made = notes.pendingJar;
    if (notes.connected) {
      // The artist can have changed the new link since.
      final now = repo.readTipJar(bandId);
      if (now != null && !notes.leavingLinks.contains(now.paymentLinkId)) {
        made = now;
      }
    }
    final requests = StripeRequests(clientFor(key));
    try {
      final linkSaved =
          made == null || await answeredSoon(repo.saveTipJar(bandId, made));
      var confirmed = linkSaved;
      if (!notes.connected) {
        await _note(bandId, (n) => n.copyWith(linkSaved: linkSaved));
        // With the old key, which the new one is about to replace.
        await _leaveAccount(bandId, key, notes, made);
        await _saveKey(bandId, key);
      } else if (!stillHere()) {
        throw _gone;
      }
      await _note(
          bandId,
          (n) => n.copyWith(
                // Of the account the band left: the new key cannot help there.
                staleEndpoints: notes.leavingLinks.isEmpty ? null : const [],
                leftWebhook: null,
                unfitFor: null,
                sawWebhook: !guest,
                // A band's first tip link has no past to catch up with.
                caughtUpToMs: made == null || notes.connected
                    ? n.caughtUpToMs
                    : DateTime.now().millisecondsSinceEpoch,
                connected: true,
                linkSaved: linkSaved,
                givenUp: false,
              ));
      final oldHint = notes.oldKeyHint;
      final oldTail = stripeKeyTail(oldHint ?? '');
      final result = StripeConnectResult(
        jar: made ?? repo.readTipJar(bandId)!,
        hadTipLink: made == null || notes.leavingLinks.isNotEmpty,
        newTipLink: made != null,
        oldKeyTail:
            oldTail.isEmpty || oldTail == stripeKeyTail(key) ? null : oldTail,
        oldKeyLive: oldHint == null ? null : stripeKeyIsLive(oldHint),
        leftLinks: notes.leavingLinks,
      );
      confirmed = await afterConnect(bandId, result) && confirmed;
      if (!guest) await _deleteStale(bandId, requests);
      if (!confirmed) return result;
      await _note(
          bandId,
          (n) => n.copyWith(
                pendingJar: null,
                leavingLinks: const [],
                leavingSongs: const {},
                leavingName: null,
                oldKeyHint: null,
                reservedId: null,
                reservedOver: null,
                reservedEndpoint: null,
                reservedJar: null,
                taken: false,
                connected: false,
                linkSaved: false,
              ));
      await repo.deletePendingKey(bandId);
      return result;
    } on StripeConnectException {
      rethrow;
    } catch (e) {
      debugPrint('stripe connect, finishing: ${e.runtimeType}');
      throw const StripeConnectException(StripeConnectFailure.server);
    } finally {
      requests.close();
    }
  }

  /// The key becomes the band's key on this device, unless the account left
  /// the device meanwhile: that took the unconfirmed key with it.
  Future<void> _saveKey(String bandId, String key) async {
    Future<bool> wanted() async =>
        stillHere() && await repo.readPendingKey(bandId) == key;
    if (await wanted()) {
      await repo.writeApiKey(bandId, key);
      await local.endStripeTripOf(bandId);
      if (await wanted()) return;
    }
    await repo.deleteApiKey(bandId);
    throw _gone;
  }

  /// After a change of the Stripe account: the old one's links stop selling
  /// and its webhook goes. Only the old key can do that.
  ///
  /// What stays there is kept on this device before the new key replaces the
  /// old one: after that nobody could find it out again.
  Future<void> _leaveAccount(String bandId, String newKey,
      StripeDeviceState notes, TipJar? made) async {
    if (notes.leavingLinks.isEmpty) return;
    final oldKey = await repo.readApiKey(bandId);
    // The new key is in place only after this ran to its end.
    if (oldKey == newKey) return;
    if (made != null) {
      await beforeLeaving(bandId, made, notes.leavingLinks);
    }
    await _cleanUpLeft(bandId, oldKey, notes);
  }

  /// The server took the connect that the notes are about, and since then the
  /// band was disconnected, connected again or deleted, by another device or by
  /// this one. That one does not know the links of the account the band had left
  /// before, so they go off here, or are kept for the artist. [band] is what the
  /// server has, and null when the band is gone.
  Future<void> leaveBehind(String bandId, StripeBand? band) async {
    final notes = _notes(bandId);
    if (!notes.taken || notes.leavingLinks.isEmpty) return;
    // The songs of a disconnected band may still lose theirs.
    final tipLink = band?.tipJar?.paymentLinkId;
    final used = {
      if (tipLink != null) ...[
        tipLink,
        ...band!.settings.songRequests.stripeLinkTargets.keys,
      ],
    };
    final left = notes.copyWith(leavingLinks: [
      for (final id in notes.leavingLinks)
        if (!used.contains(id)) id,
    ]);
    final oldKey = await repo.readApiKey(bandId);
    // Otherwise it was done before the new key was saved.
    if (left.leavingLinks.isNotEmpty &&
        !notes.connected &&
        (oldKey == null || oldKey != await repo.readPendingKey(bandId))) {
      await _cleanUpLeft(bandId, oldKey, left);
    }
    await _note(
        bandId,
        (n) => n.copyWith(
              leavingLinks: const [],
              leavingSongs: const {},
              leavingName: null,
              staleEndpoints: const [],
              replacedLinks: [
                for (final id in n.replacedLinks)
                  if (!left.leavingLinks.contains(id)) id,
              ],
            ));
  }

  /// Switches off what is in [notes] about the Stripe account the band left,
  /// with [oldKey]. What stays is kept for the artist.
  Future<void> _cleanUpLeft(
      String bandId, String? oldKey, StripeDeviceState notes) async {
    final tail = stripeKeyTail(notes.oldKeyHint ?? '');
    final oldConnection = notes.reservedOver;
    final stale = notes.staleEndpoints;
    final all = StripeLeftovers.listing(
      bandName: _nameOf(bandId),
      pageName: notes.leavingName,
      webhook: stale.isEmpty
          ? null
          : oldConnection == null
              ? notes.leftWebhook ?? stale.join(', ')
              : stripeWebhookUrl(oldConnection),
      webhookIds: stale,
      linkList: [
        for (final (i, id) in notes.leavingLinks.indexed)
          StripeLeftLink(id,
              song: notes.leavingSongs[id] ?? (i == 0 ? null : '')),
      ],
      livemode: tail.isEmpty || stripeKeyIsLive(notes.oldKeyHint!),
    );
    final left = await StripeCleanUp(
      requests: oldKey == null ? null : StripeRequests(clientFor(oldKey)),
      all: all,
      endpointIds: stale,
      linkIds: notes.leavingLinks,
    ).runAfterwards();
    final id = notes.leavingLinks.first;
    left.isEmpty
        ? await local.dropStripeLeftovers({(uid: repo.uid, id: id)})
        : await local
            .keepStripeLeftovers(KeptLeftovers(id, left, uid: repo.uid));
  }

  /// A link for a band that has none this key can see. The one an interrupted
  /// attempt already made is used again.
  Future<TipJar> _newJar(String bandId, String key, StripeRequests requests,
      TipPageDraft draft) async {
    final made = _notes(bandId).pendingJar;
    if (made != null &&
        _says(made, draft) &&
        await _atStripe(() async => await misfitOf(requests, key, made) == null)) {
      await _switchOn(requests, made);
      return made;
    }
    final jar = await _atStripe(() => requests.createTipJar(
          currency: draft.currency,
          displayName: draft.displayName,
          thankYouMessage: draft.thankYouMessage,
        ));
    await _note(bandId, (n) => n.copyWith(pendingJar: jar));
    return jar;
  }

  /// A disconnect that did not get to its end may have switched [jar] and the
  /// links of its [songs] off, and so may an attempt that was being undone. The
  /// band is connected with them now, so fans must be able to pay.
  Future<void> _switchOn(StripeRequests requests, TipJar jar,
      {Iterable<String> songs = const []}) async {
    final link = jar.paymentLinkId;
    if (await _atStripe(() => requests.linkActive(link)) != false) return;
    // The tip link last: while it is off, this is done again.
    for (final id in songs) {
      await _bestEffort(() => requests.activatePaymentLink(id));
    }
    await _atStripe(() => requests.activatePaymentLink(link));
  }

  /// Why the key and the link do not belong together, or null when they do.
  static Future<StripeConnectFailure?> misfitOf(
      StripeRequests requests, String key, TipJar jar) async {
    if (stripeKeyIsLive(key) != jar.livemode) return StripeConnectFailure.mode;
    return await requests.linkVisible(jar.paymentLinkId)
        ? null
        : StripeConnectFailure.account;
  }

  /// Creates the webhook endpoint and has the server listen to it. The only
  /// place that does, so the terms are asked for here, whoever calls.
  ///
  /// [expected], from a repair, is the connection that was found broken. When
  /// the band has another one by now, somebody else already repaired it.
  Future<void> _register(
    String bandId,
    String key,
    StripeRequests requests,
    StripeBand band, {
    required TipJar jar,
    required bool kept,
    ({String? connectionId})? expected,
  }) async {
    await _requireTerms();
    final links = kept
        ? band.settings.songRequests.stripeLinkTargets
        : const <String, ({String songId, String title})>{};
    for (var attempt = 0;; attempt++) {
      final startedAt = DateTime.now().millisecondsSinceEpoch;
      final reservation = await _atServer(() => api.reserve(bandId));
      if (expected != null && reservation.replaces != expected.connectionId) {
        throw const StripeConnectException(StripeConnectFailure.elsewhere);
      }
      await _sweepReserved(bandId, requests, active: reservation.activeId);
      await _note(
          bandId,
          (n) => n.copyWith(
              reservedId: reservation.connectionId,
              reservedOver: reservation.replaces,
              reservedEndpoint: null,
              reservedJar: jar));

      final ({String id, String secret}) endpoint;
      try {
        endpoint = await _atStripe(
            () => requests.createWebhookEndpoint(reservation.url));
      } catch (e) {
        // Stripe said no, so there is no webhook. Without an answer nobody
        // knows.
        if (e is! StripeConnectException ||
            e.failure != StripeConnectFailure.offline) {
          await _note(bandId, (n) => n.copyWith(reservedId: null));
        }
        rethrow;
      }
      await _note(bandId, (n) => n.copyWith(reservedEndpoint: endpoint.id));
      final outcome = await _activate(
        bandId,
        key,
        reservation,
        endpoint,
        jar: jar,
        links: links,
        sharesAccountWith: await _bandsOnThisAccount(bandId, key, requests),
      );
      String? replaced;
      switch (outcome) {
        case _Activated(:final replacedEndpointId):
          replaced = replacedEndpointId;
        case _Refused(:final reason):
          // Unless an earlier try did get through and only its answer was
          // lost, the server does not listen to this endpoint and never will.
          final now = await _atServer(() => api.reserve(bandId));
          if (now.activeId == reservation.connectionId) {
            replaced = now.activeReplacedEndpointId;
            break;
          }
          await _bestEffort(() async {
            await requests.deleteWebhookEndpoint(endpoint.id);
            await _note(bandId, (n) => n.copyWith(reservedId: null));
          });
          if (reason == 'reservation-gone' && attempt == 0) continue;
          throw StripeConnectException(reason == 'replaced'
              ? StripeConnectFailure.elsewhere
              : StripeConnectFailure.server);
      }
      repo.noteStripeConnection(
        bandId,
        StripeConnection(
          livemode: stripeKeyIsLive(key),
          keyHint: stripeKeyHint(key),
          connectedAtMs: DateTime.now().millisecondsSinceEpoch,
          custody: StripeConnection.kDeviceCustody,
          connectionId: reservation.connectionId,
          endpointId: endpoint.id,
        ),
      );
      await _note(
          bandId,
          (n) => n.withReported(
              reservation.connectionId, [jar.paymentLinkId, ...links.keys],
              atMs: startedAt));
      if (replaced != null) {
        await _bestEffort(() => _noteStale(bandId, replaced!));
      }
      return;
    }
  }

  Future<_Activation> _activate(
    String bandId,
    String key,
    HookReservation reservation,
    ({String id, String secret}) endpoint, {
    required TipJar jar,
    required StripeSongLinks links,
    required List<String> sharesAccountWith,
  }) async {
    Future<_Activation> call() async {
      try {
        return _Activated(await api.activate(
          bandId: bandId,
          connectionId: reservation.connectionId,
          replaces: reservation.replaces,
          endpointId: endpoint.id,
          signingSecret: endpoint.secret,
          livemode: stripeKeyIsLive(key),
          keyHint: stripeKeyHint(key),
          paymentLinkId: jar.paymentLinkId,
          requestLinks: links,
          sharesAccountWith: sharesAccountWith,
        ));
      } on StripeHookRefusal catch (e) {
        return _Refused(e.reason);
      }
    }

    try {
      return await call();
    } on StripeNetworkException {
      // The answer is lost, not necessarily the call. Repeating it is allowed
      // and tells.
      return _atServer(call);
    }
  }

  Future<void> _noteStale(String bandId, String endpointId) => _note(
      bandId,
      (n) => n.copyWith(
          staleEndpoints: {...n.staleEndpoints, endpointId}.toList()));

  /// Drops an attempt that failed for good: its endpoint, its link, its key.
  /// [requests] works with [key], the key of the attempt. Throws, with the
  /// attempt still there, when Stripe or the server cannot be reached.
  Future<void> _forgetAttempt(
      String bandId, StripeRequests requests, String key) async {
    await _note(bandId, (n) => n.copyWith(givenUp: true));
    // The server may have taken it after all. Then the band uses it.
    final band = await _fetch(bandId);
    if (_accepted(bandId, band)) return;
    await _undoAttempt(bandId, requests, key, waits: true);
    await leaveBehind(bandId, band);
    await _note(
        bandId,
        (n) => n.copyWith(
            pendingJar: null,
            leavingLinks: const [],
            leavingSongs: const {},
            leavingName: null,
            oldKeyHint: null,
            taken: false,
            connected: false,
            linkSaved: false));
    await repo.deletePendingKey(bandId);
    // Last: a key that is still there must not connect the band.
    await _note(bandId, (n) => n.copyWith(givenUp: false));
  }

  /// Deletes the endpoint an interrupted attempt may have left at Stripe. It
  /// is found by its address: the attempt never learned its id. [active] is
  /// the connection the server uses, and that one is never touched.
  Future<void> _sweepReserved(String bandId, StripeRequests requests,
      {required String? active}) async {
    final reserved = _notes(bandId).reservedId;
    if (reserved == null || reserved == active) return;
    await _atStripe(() => _deleteReporting(requests, reserved));
    await _note(bandId, (n) => n.copyWith(reservedId: null));
  }

  static Future<void> _deleteReporting(
      StripeRequests requests, String connectionId) async {
    for (final endpoint in await requests.listWebhookEndpoints()) {
      if (!endpoint.reportsTo(connectionId)) continue;
      await requests.deleteWebhookEndpoint(endpoint.id);
    }
  }

  Future<void> _deleteStale(String bandId, StripeRequests requests) async {
    for (final id in _notes(bandId).staleEndpoints) {
      await _bestEffort(() async {
        await requests.deleteWebhookEndpoint(id);
        await _note(
            bandId,
            (n) => n.copyWith(
                staleEndpoints: [...n.staleEndpoints]..remove(id)));
      });
    }
  }

  /// The account's other bands whose tip link this key can see. Stripe reports
  /// a tapped card to all of them, and the server has to know that.
  Future<List<String>> _bandsOnThisAccount(
      String bandId, String key, StripeRequests requests) async {
    final shared = <String>[];
    for (final band in repo.listBands()) {
      final jar = repo.readTipJar(band.id);
      if (band.id == bandId || jar == null) continue;
      await _bestEffort(() async {
        if (await misfitOf(requests, key, jar) == null) shared.add(band.id);
      });
    }
    return shared;
  }

  /// Makes [key], which came from another of the artist's devices, this
  /// device's key too. The band is connected already, so only this device's own
  /// check stands before it is saved: the key has to see the band's tip link.
  /// Throws with nothing saved.
  Future<void> adopt(String bandId, String key) async {
    // The old key is the only one that can finish that.
    if (_notes(bandId) case StripeDeviceState(taken: true, connected: false)) {
      await _resume(bandId);
    }
    final band = await _fetch(bandId);
    final jar = band.tipJar;
    final connection = band.connection;
    if (jar == null || connection != null && !connection.onDevices) {
      throw const StripeConnectException(StripeConnectFailure.account);
    }
    final requests = StripeRequests(clientFor(key));
    try {
      final misfit = await _atStripe(() => misfitOf(requests, key, jar));
      if (misfit != null) throw StripeConnectException(misfit);
      // An attempt with a key of its own is for the next check.
      if (await repo.readPendingKey(bandId) == null) {
        await _leaveAttempt(bandId, null, key, requests, band, draft: null);
      }
    } finally {
      requests.close();
    }
    if (!stillHere()) throw _gone;
    await repo.writeApiKey(bandId, key);
    if (!stillHere()) {
      await repo.deleteApiKey(bandId);
      throw _gone;
    }
    await _note(
        bandId,
        (n) => n.copyWith(
            unfitFor: null, sawWebhook: connection != null || n.sawWebhook));
  }

  // --- Checking and repairing ---

  /// Makes sure that the band's connection knows the band's links. One that
  /// another device made knows only the links the band had at that moment, and
  /// the server ignores a tip through any other.
  ///
  /// The tip link needs no key. A song link does ([_songsOf]): without
  /// [useKey], or when the key cannot tell, it waits for another device.
  ///
  /// Asks the server for the band every time, but reports nothing again that
  /// this device knows to be reported.
  Future<void> reportLinks(String bandId, {bool useKey = true}) async {
    if (guest) return;
    final startedAt = DateTime.now().millisecondsSinceEpoch;
    final band = await _fetch(bandId);
    final connection = band.connection;
    final connectionId = connection?.connectionId;
    if (connectionId == null || !connection!.onDevices) return;
    final tipLink = band.tipJar?.paymentLinkId;
    final songs = band.settings.songRequests.stripeLinkTargets;
    final links = [?tipLink, ...songs.keys];
    final notes = _notes(bandId);
    final known = {
      for (final link in links)
        if (notes.knows(connectionId, [link])) link,
    };
    try {
      if (tipLink != null && !known.contains(tipLink)) {
        await _atServer(() => api.syncLinks(bandId, paymentLinkId: tipLink));
        known.add(tipLink);
      }
      final missing = {
        for (final MapEntry(:key, :value) in songs.entries)
          if (!known.contains(key)) key: value,
      };
      final ours = <String, ({String songId, String title})>{};
      try {
        if (missing.isNotEmpty && useKey) {
          await _songsOf(bandId, connection, missing, ours);
        }
      } finally {
        // What it found counts, also when Stripe failed for the rest. The server
        // adds it to the connection the band has by then, so it must still be
        // the one that was looked at.
        if (ours.isNotEmpty &&
            (await _fetch(bandId)).connection?.connectionId == connectionId) {
          await _atServer(() async {
            try {
              await api.syncLinks(bandId, requestLinks: ours);
            } on StripeHookRefusal catch (e) {
              // It has no room for them, and will not have any later.
              if (e.reason != 'song-link-cap') rethrow;
            }
          });
          known.addAll(ours.keys);
        }
      }
    } finally {
      await _note(
          bandId,
          (n) => n.withReported(connectionId, known.toList(),
              atMs: startedAt, all: known.containsAll(links)));
    }
  }

  static const _maxLinkPages = 5;

  /// Adds to [ours] those of [songs] that are in the Stripe account of
  /// [connection], as far as this device's key can tell. When it throws, [ours]
  /// has what was found until then.
  ///
  /// While a band moves to another account it has the new connection before the
  /// new tip link, and that before the new song links. The server never forgets
  /// a song link and has room for [StripeHookApi.maxLinks], so those of the old
  /// account must not get there. A key that sees the connection's webhook is of
  /// its account, and a link that key sees is, too.
  ///
  /// It reads the account's links as a list. The account can have many that are
  /// not the band's, so after [_maxLinkPages] the rest is asked for one by one.
  Future<void> _songsOf(String bandId, StripeConnection connection,
      StripeSongLinks songs, StripeSongLinks ours) async {
    final key = await repo.readApiKey(bandId);
    final endpointId = connection.endpointId;
    if (key == null ||
        endpointId == null ||
        stripeKeyIsLive(key) != connection.livemode) {
      return;
    }
    final requests = StripeRequests(clientFor(key));
    try {
      if (await _atStripe(() => requests.getWebhookEndpoint(endpointId)) ==
          null) {
        return;
      }
      final left = {...songs};
      String? after;
      // Another page has to save requests: it is one, and so is each link.
      for (var page = 0; page < _maxLinkPages && page < left.length; page++) {
        final (:ids, :hasMore) = await _atStripe(
            () => requests.listPaymentLinks(startingAfter: after));
        for (final id in ids) {
          if (left.remove(id) case final song?) ours[id] = song;
        }
        if (!hasMore) return;
        after = ids.lastOrNull;
      }

      final all = left.entries.toList();
      const atOnce = 10;
      Object? failure;
      for (var i = 0; i < all.length; i += atOnce) {
        var answers = 0;
        await Future.wait([
          for (final MapEntry(key: link, value: song)
              in all.skip(i).take(atOnce))
            () async {
              try {
                if (await _atStripe(() => requests.linkVisible(link))) {
                  ours[link] = song;
                }
                answers++;
              } catch (e) {
                failure ??= e;
              }
            }(),
        ]);
        // Then it is not about single links.
        if (answers == 0) break;
      }
      if (failure case final failure?) throw failure;
    } on StripeConnectException catch (e) {
      // Only an outage passes. Everything else is for the check to find out.
      if (e.failure == StripeConnectFailure.offline) rethrow;
    } finally {
      requests.close();
    }
  }

  /// Finishes an interrupted connect, then makes sure that Stripe still
  /// reports to the server. Works only from what the server says now: a device
  /// that was offline must not repair from memory. Throws, with nothing
  /// changed, when Stripe or the server cannot be asked.
  Future<StripeCheckVerdict> check(String bandId) async {
    try {
      return await _check(bandId);
    } on StripeConnectException catch (e) {
      if (e.failure != StripeConnectFailure.terms) rethrow;
      return StripeCheckVerdict.needsTerms;
    }
  }

  Future<StripeCheckVerdict> _check(String bandId) async {
    await _resume(bandId);
    final key = await repo.readApiKey(bandId);
    if (key == null) return StripeCheckVerdict.nothing;
    final band = await _fetch(bandId);
    final jar = band.tipJar;
    final connection = band.connection;
    if (connection != null && !connection.onDevices) {
      return StripeCheckVerdict.nothing;
    }
    if (connection != null) {
      await _note(bandId, (n) => n.copyWith(sawWebhook: true));
    }
    if (jar == null) return StripeCheckVerdict.nothing;
    if (connection == null && _notes(bandId).sawWebhook) {
      // Another device is disconnecting the band; the tip link goes next.
      return StripeCheckVerdict.nothing;
    }

    final requests = StripeRequests(clientFor(key));
    try {
      if (await _atStripe(() => misfitOf(requests, key, jar)) != null) {
        await _note(bandId, (n) => n.copyWith(unfitFor: jar.paymentLinkId));
        return StripeCheckVerdict.unfit;
      }
      await _note(bandId, (n) => n.copyWith(unfitFor: null));
      if (guest) return StripeCheckVerdict.healthy;

      try {
        if (connection == null) {
          // Asked before anything is reserved: a key without the permission is
          // asked again at every start.
          await _atStripe(requests.listWebhookEndpoints);
        }
        if (!await _reports(requests, connection)) {
          if (await _atStripe(() => requests.linkActive(jar.paymentLinkId)) ==
              false) {
            // Somebody is disconnecting the band, and switched the link off
            // first. A new webhook would undo that.
            return StripeCheckVerdict.nothing;
          }
          // Another device may be in the middle of connecting or leaving, which
          // takes it two writes. Only what stays broken is repaired.
          await Future<void>.delayed(repairDelay);
          final now = await _fetch(bandId);
          if (now.connection?.connectionId != connection?.connectionId ||
              now.tipJar?.paymentLinkId != jar.paymentLinkId) {
            return await _check(bandId);
          }
          await _register(bandId, key, requests, band,
              jar: jar,
              kept: true,
              expected: (connectionId: connection?.connectionId));
          await _note(bandId,
              (n) => n.copyWith(reservedId: null, sawWebhook: true));
        }
      } on StripeConnectException catch (e) {
        if (e.failure != StripeConnectFailure.permissions) rethrow;
        return StripeCheckVerdict.needsPermission;
      }
      await _deleteStale(bandId, requests);
      return StripeCheckVerdict.healthy;
    } finally {
      requests.close();
    }
  }

  Future<bool> _reports(
      StripeRequests requests, StripeConnection? connection) async {
    final id = connection?.endpointId;
    final connectionId = connection?.connectionId;
    if (id == null || connectionId == null) return false;
    try {
      final endpoint = await _atStripe(() => requests.getWebhookEndpoint(id));
      return endpoint != null &&
          endpoint.enabled &&
          endpoint.hearsTips &&
          endpoint.reportsTo(connectionId);
    } on StripeConnectException catch (e) {
      // This key may not look. Another device's key made the endpoint.
      if (e.failure == StripeConnectFailure.permissions) return true;
      rethrow;
    }
  }

  /// A connect that did not get to its end: the app was killed, or an answer
  /// never came.
  Future<void> _resume(String bandId) async {
    final key = await repo.readPendingKey(bandId);
    if (key == null) return;
    final band = await _fetch(bandId);
    final requests = StripeRequests(clientFor(key));
    try {
      final reserved = _notes(bandId).reservedId;
      if (_accepted(bandId, band)) {
        // It did succeed; only this device never got to the end.
        if (reserved != null && band.connection?.connectionId == reserved) {
          final reservation = await _atServer(() => api.reserve(bandId));
          final replaced = reservation.activeReplacedEndpointId;
          if (reservation.activeId == reserved && replaced != null) {
            await _noteStale(bandId, replaced);
          }
        }
        await _finish(bandId, key);
        return;
      }

      if (_notes(bandId).givenUp) {
        return await _forgetAttempt(bandId, requests, key);
      }

      final made = _notes(bandId).pendingJar;
      if (_notes(bandId).taken && !guest) {
        // Another device has disconnected or connected the band since. That
        // stands, and so does a link this device still has to send.
        if (repo.readTipJar(bandId)?.paymentLinkId == made?.paymentLinkId) {
          await _note(bandId, (n) => n.copyWith(pendingJar: null));
        }
        return await _forgetAttempt(bandId, requests, key);
      }
      final jar = made ?? band.tipJar;
      final StripeConnectFailure? misfit;
      try {
        misfit = jar == null
            ? StripeConnectFailure.account
            : await _atStripe(() => misfitOf(requests, key, jar));
      } on StripeConnectException catch (e) {
        if (e.failure != StripeConnectFailure.offline) {
          await _forgetAttempt(bandId, requests, key);
        }
        rethrow;
      }
      if (misfit != null) {
        return await _forgetAttempt(bandId, requests, key);
      }

      final now = band.connection;
      if (now != null &&
          now.onDevices &&
          now.connectionId != _notes(bandId).reservedOver) {
        // Meanwhile another device connected the band. That connection stays,
        // and this key is good for everything else if it sees the same link.
        if (made != null) return await _forgetAttempt(bandId, requests, key);
        await _undoAttempt(bandId, requests, key, waits: true);
        await _finish(bandId, key);
        return;
      }
      if (await _atStripe(() => requests.linkActive(jar!.paymentLinkId)) ==
          false) {
        // Somebody switched it off since, as a disconnect does. That stands.
        return await _forgetAttempt(bandId, requests, key);
      }
      await _connect(bandId, key, requests, band,
          jar: jar!, kept: made == null);
    } finally {
      requests.close();
    }
  }

  // --- The connection test ---

  /// Causes the event that makes the server note "Stripe reaches us".
  Future<void> ping(String bandId) => _withKey(bandId, (requests) async {
        final band = await _fetch(bandId);
        final endpointId = band.connection?.endpointId;
        final jar = band.tipJar;
        if (endpointId == null || jar == null) return;
        await _atStripe(() async {
          final endpoint = await requests.getWebhookEndpoint(endpointId);
          if (endpoint == null) return;
          if (!endpoint.hearsPing) {
            await requests.setWebhookEvents(endpointId, testing: true);
          }
          await requests.ping(jar.paymentLinkId);
        });
      });

  /// After the test the webhook hears of tips and of nothing else.
  Future<void> settle(String bandId) => _withKey(bandId, (requests) async {
        final connection = repo.readStripeConnection(bandId);
        final endpointId = connection?.endpointId;
        if (endpointId == null || !connection!.verified) return;
        await _atStripe(() async {
          final endpoint = await requests.getWebhookEndpoint(endpointId);
          if (endpoint == null || !endpoint.hearsPing) return;
          await requests.setWebhookEvents(endpointId, testing: false);
        });
      });

  Future<void> _withKey(
      String bandId, Future<void> Function(StripeRequests) use) async {
    final key = await repo.readApiKey(bandId);
    if (key == null) return;
    final requests = StripeRequests(clientFor(key));
    try {
      await use(requests);
    } finally {
      requests.close();
    }
  }

  // --- Failures ---

  Future<StripeBand> _fetch(String bandId) => _atServer(() async {
        final band = await repo.fetchStripeBand(bandId);
        if (band == null) throw const StripeHookRefusal('no-band');
        return band;
      });

  Future<T> _atServer<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on StripeConnectException {
      rethrow;
    } catch (e) {
      debugPrint('stripe connect, live.tips: ${e.runtimeType}');
      throw const StripeConnectException(StripeConnectFailure.server);
    }
  }

  Future<T> _atStripe<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on StripeConnectException {
      rethrow;
    } on StripeApiException catch (e) {
      if (e.isAuthError) {
        throw const StripeConnectException(StripeConnectFailure.invalid);
      }
      if (e.isPermissionError) {
        throw StripeConnectException(StripeConnectFailure.permissions,
            checks: StripeRequests.permissionsWithout(e.resource,
                webhook: !guest));
      }
      // An outage and a rate limit pass; anything else Stripe explains.
      if (e.statusCode >= 500 || e.isRateLimited) {
        throw const StripeConnectException(StripeConnectFailure.offline,
            outage: true);
      }
      rethrow;
    } catch (e) {
      debugPrint('stripe connect, stripe: ${e.runtimeType}');
      throw const StripeConnectException(StripeConnectFailure.offline);
    }
  }

  static Future<void> _bestEffort(Future<void> Function() call) async {
    try {
      await call();
    } catch (_) {}
  }
}

sealed class _Activation {
  const _Activation();
}

class _Activated extends _Activation {
  const _Activated(this.replacedEndpointId);
  final String? replacedEndpointId;
}

class _Refused extends _Activation {
  const _Refused(this.reason);
  final String reason;
}
