import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/cloud_migrator.dart';
import '../../data/local_store.dart';
import '../../data/repository/account_data_repository.dart';
import '../../domain/band_account.dart';
import '../../domain/profile_save.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/profile_move.dart';
import '../../state/providers.dart';
import '../../state/route_depth.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../widgets/profile_switcher.dart';

/// Moves this device's local profiles into [uid]'s account, reporting each
/// profile as it lands, and returning the id of the band the profile should
/// open on (the locally-active migrated one) — or null when nothing moved.
/// Throws [CloudUploadException] when it cannot: the caller owes the artist a
/// sentence that is true, which means it has to know what went wrong.
/// The provider itself is null where there is no cloud to move them to (no
/// Firebase) — the offer then never comes up at all.
///
/// A provider so the gate's decisions (when to ask, when to record the
/// answer) can be tested without a live Firestore behind them.
typedef CloudUploadRunner = Future<String?> Function(
  String uid, {
  Set<String>? selectedBandIds,
  void Function(String bandName, int done, int total)? onProgress,
});

final cloudUploadRunnerProvider = Provider<CloudUploadRunner?>((ref) {
  final ambient = ref.watch(firestoreProvider);
  if (ambient == null) return null;
  final sessions = ref.watch(accountSessionsProvider);
  // This provider is built again when the account leaves, and the move goes on
  // asking after that.
  final container = ref.container;
  return (uid, {selectedBandIds, onProgress}) {
    final session = sessions.sessionFor(uid);
    final move = container.read(profileMoveProvider.notifier).running(uid);
    return CloudMigrator(
      local: ref.read(localStoreProvider),
      secure: ref.read(secureStoreProvider),
      // The TARGET account's OWN Firestore, not the ambient one. The ambient
      // handle is keyed on the ACTIVE profile, and a move can perfectly well
      // run while the local profile is still active — that is what a move is
      // — in which case the ambient instance is the default app, whose signed
      // -in uid is the relay's transport credential and not this account at
      // all. Every write into users/{uid}/… would then be denied by a rule
      // that is doing its job. main() resolves the resumed upload the same
      // way, for the same reason.
      db: session?.firestore ?? ambient,
      accountHere: () =>
          container.read(_openAccountProvider) == uid &&
          identical(sessions.sessionFor(uid), session),
      onConfirmed: () => move?.confirmed = true,
      linkOn: container.read(stripeKeyProvider.notifier).linkOn,
    ).uploadLocalBands(uid,
        selectedBandIds: selectedBandIds, onProgress: onProgress);
  };
});

/// The account that is open and signed in, or null. Both halves matter: the
/// user of the default app stays signed in while the local profile is open,
/// and a sign-in names the user a moment before its account opens.
final _openAccountProvider = Provider<String?>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  final active =
      ref.watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  return uid == active ? uid : null;
});

/// One question waiting for its answer. A later sign-in of the same account is
/// a new one, so the gate compares them by identity.
class _Offer {
  _Offer(this.uid, {required this.freshSignIn});

  final String uid;

  /// Whether it came from a genuine SIGN-IN rather than a switch to an account
  /// this device already knew. Only a fresh sign-in owes the artist a word when
  /// there is nothing left to ask (see [_CloudUploadOfferGateState._maybeOffer])
  /// — a deliberate account switch is not a relocation to explain.
  final bool freshSignIn;
}

/// Invisible wrapper that watches for a sign-in and offers to move this
/// device's local profiles (jars, settings, history, secrets) into it. Sits
/// at the app root because the sign-in sheets pop themselves before the
/// offer could run from their own contexts.
///
/// Four invariants, all learned the hard way:
///
/// * The offer waits until the navigator is back on the root screen. A
///   sign-in mid-onboarding pushes the next step in the same beat, and a
///   dialog raised then lands UNDER that opaque route — shown, never seen.
/// * The "offered" flag is written only once the user ANSWERED. Marking it up
///   front burned the single chance to ask, and the local profiles stayed
///   stranded on the device with no way to bring them over.
/// * The answer is remembered per PROFILE, not per account. "This uid was
///   asked, ever" welded the door shut from the other side: a local profile
///   created after the first answer was never mentioned again, and it too
///   stayed stranded. Declining still silences the profiles it was about —
///   nobody gets nagged on every profile switch — but a new profile is a
///   new question.
/// * The question belongs to the account that is open. When that account is
///   left, the question goes with it, also from the screen: an answer given
///   later would be about an account nobody is in.
///
/// A crashed upload resumes at the start ([resumeCloudUpload]) without asking
/// again; and this
/// dialog is a convenience, not the only door — Settings carries a
/// permanent "move profiles into this account" row (see [runCloudUpload]).
class CloudUploadOfferGate extends ConsumerStatefulWidget {
  const CloudUploadOfferGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CloudUploadOfferGate> createState() =>
      _CloudUploadOfferGateState();
}

class _CloudUploadOfferGateState extends ConsumerState<CloudUploadOfferGate> {
  bool _running = false;

  /// The question of the open account, until it is answered — held until the
  /// user is back on the root screen, where it can actually be seen.
  _Offer? _pending;

  /// The account a sign-in just brought to this device. The controller
  /// publishes the user BEFORE the directory adopts it, so at that moment a
  /// fresh sign-in is the uid the directory doesn't have yet.
  String? _freshUid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_resume());
    });
  }

  Future<void> _resume() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final uid = container.read(localStoreProvider).readCloudUploadPending()?.uid;
    final resumed = resumeCloudUpload(container);
    container.read(profileMoveProvider.notifier).resumed = resumed;
    final move = await resumed;
    if (move == null || !mounted) return;
    // Not on the stage: the audience sees that, too.
    if (ref.read(liveSessionProvider) != null) {
      final ended = Completer<void>();
      final set = ref.listenManual(liveSessionProvider, (_, live) {
        if (live == null && !ended.isCompleted) ended.complete();
      });
      await ended.future;
      set.close();
      // It says what to do in the account, so that one has to be open.
      if (!mounted || ref.read(_openAccountProvider) != uid) return;
    }
    // A new move that waited for this one has its own message.
    if (ref.read(profileMoveWindowProvider) != null) return;
    final stayed = _stayed(context.s, ref.read(localStoreProvider), move.bandIds);
    if (stayed.isEmpty && !move.closed) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
      duration: Duration(seconds: stayed.isEmpty ? 4 : 10),
      content: Text(_movedText(context.s, stayed)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider.select((s) => s.user?.uid),
        (previous, uid) {
      if (uid != null && uid != previous) {
        _freshUid =
            ref.read(accountsDirectoryProvider).contains(uid) ? null : uid;
      }
    });
    ref.listen(_openAccountProvider, (previous, uid) {
      if (uid == previous) return;
      if (uid == null) {
        _pending = null;
        return;
      }
      _pending = _Offer(uid, freshSignIn: uid == _freshUid);
      _freshUid = null;
      _offerWhenVisible();
    });
    ref.listen(routeDepthProvider, (previous, depth) {
      if (depth == 0) _offerWhenVisible();
    });
    return widget.child;
  }

  /// Whether [offer] is still the question to ask. Forgets it when its account
  /// is no longer open: the listeners above pause while a screen covers them.
  bool _stands(_Offer offer) {
    if (ref.read(_openAccountProvider) != offer.uid &&
        identical(_pending, offer)) {
      _pending = null;
    }
    return identical(_pending, offer);
  }

  void _offerWhenVisible() {
    if (_pending == null || _running) return;
    if (ref.read(routeDepthProvider) != 0) return; // something is on top
    // Next frame, not this instant: the depth reaches zero in the MIDDLE of
    // the pop that got us there (onboarding ends with popUntil), and a dialog
    // pushed then is simply popped along with everything else. Let the
    // navigator finish, then ask.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final offer = _pending;
      if (offer == null || _running) return;
      if (ref.read(routeDepthProvider) != 0) return;
      if (!_stands(offer)) return;
      unawaited(_maybeOffer(offer));
    });
  }

  Future<void> _maybeOffer(_Offer offer) async {
    if (_running) return;
    final uid = offer.uid;
    final upload = ref.read(cloudUploadRunnerProvider);
    final local = ref.read(localStoreProvider);
    if (upload == null) {
      _pending = null;
      return;
    }
    // Anything worth moving? A profile counts once it was named or holds any
    // data — pristine placeholder profiles travel as noise, not value.
    final saving = local.readProfileSave();
    final worthMoving = [
      for (final band in local.bandsWorthKeeping())
        // On its way into an account already ("Save your profile").
        if (saving == null ||
            saving.step == SaveStep.look ||
            !(saving.only?.contains(band.id) ?? true))
          band,
    ];
    // …and anything left to ASK about? The flag means "this account
    // answered about THESE profiles", never "answered, ever" — a profile
    // created after the first answer is a new question. A profile already
    // answered (declined before) is silenced, not re-offered: the way to move
    // it after a "not now" is the permanent Settings door.
    final answered = local.readCloudUploadOfferedBands(uid).toSet();
    final unanswered = [
      for (final band in worthMoving)
        if (!answered.contains(band.id)) band,
    ];
    if (unanswered.isEmpty) {
      _pending = null;
      // Nothing to ask — but a fresh sign-in still just relocated the
      // artist onto this account's bands. When local profiles remain
      // (asked before, declined), the switch owes them a word: silence
      // here reads as "my band is gone".
      if (offer.freshSignIn && worthMoving.isNotEmpty && mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
          content: Text(context.s.t('account.profile_upload.kept_local')),
        ));
      }
      return;
    }
    if (!mounted) return;

    // Held across the awaits: another route settling must not stack a second
    // dialog on top of the offer already asking.
    _running = true;
    // The rows' methods summaries read the LOCAL band each is about — the
    // ambient repository may already be the cloud mirror this sign-in brought
    // up, which knows nothing of these bands and would print "not set up" for
    // every one of them.
    final localRepo =
        LocalStoreRepository(local, () => ref.read(secureStoreProvider));
    try {
      final selected = await showMoveProfilesDialog(
        context,
        ref,
        unanswered,
        uid: uid,
        dataSource: localRepo,
      );
      // The account left while the question was open: whatever was tapped is
      // no answer of anybody.
      if (!mounted || !_stands(offer)) return;
      // Dismissed without an answer (barrier tap, back button): the question
      // stands, so nothing is recorded and the next chance asks it again. A
      // decline is an empty list — answered, moving nothing.
      if (selected == null) return;
      _pending = null;
      await local
          .markCloudUploadOffered(uid, [for (final b in unanswered) b.id]);
      // A decline moves nothing; and the account may have been left while the
      // answer was written down.
      if (selected.isEmpty ||
          !mounted ||
          ref.read(_openAccountProvider) != uid) {
        return;
      }
      await runCloudUpload(context, ref, uid,
          selectedBandIds: selected.toSet());
    } finally {
      _running = false;
      // An account opened meanwhile has a question of its own. The one just
      // dismissed waits for the next return to the root screen.
      if (mounted && !identical(_pending, offer)) _offerWhenVisible();
    }
  }
}

/// Runs the move itself: the progress dialog, the upload, the outcome
/// snackbar, and landing the artist on the profile they just moved in.
/// Shared by the sign-in offer above and the permanent Settings row ("Move
/// profiles into this account") — the one-shot dialog must never be the
/// only door to the migrator. The caller has already asked; this only does.
///
/// A move that still goes on after a restart comes first. Then this one moves
/// what the artist picked now, whatever is left of the older one.
///
/// When the account leaves meanwhile, the window closes at once: a write to a
/// stopped database may never get an answer. The screen of the caller may be
/// gone by then, so nothing here needs it for that.
Future<void> runCloudUpload(
  BuildContext context,
  WidgetRef ref,
  String uid, {
  Set<String>? selectedBandIds,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final upload = container.read(cloudUploadRunnerProvider);
  if (upload == null || container.read(_openAccountProvider) != uid) return;
  final s = context.s;
  // What is still on the screen about the move before is not true any more.
  final messenger = ScaffoldMessenger.maybeOf(context)?..clearSnackBars();
  final local = container.read(localStoreProvider);
  final moves = container.read(profileMoveProvider.notifier);
  final move = moves.begin(
      uid,
      selectedBandIds ??
          {
            for (final band in local.readAccountsRegistry()?.accounts ??
                const <BandAccount>[])
              band.id,
          });
  final toldBefore = _told(container);

  final left = Completer<void>();
  // On the container: the listeners of a covered screen pause.
  final account = container.listen(_openAccountProvider, (_, open) {
    if (open != uid && !left.isCompleted) left.complete();
  });
  final progress = ValueNotifier<String>('');
  CloudUploadException? failure;
  String? migratedBandId;
  // What an older move took into another account while this one waited for it.
  final elsewhere = <String>[];
  Future<void> run() async {
    try {
      final before = local.readCloudUploadPending();
      final bands = _bandsOf(local, move.bandIds);
      await moves.resumed;
      if (before != null && before.uid != uid) {
        elsewhere.addAll([
          for (final band in bands)
            if (before.bandIds.contains(band.id) && !local.hasBand(band.id))
              _nameOf(s, band),
        ]);
      }
      if (left.isCompleted) return;
      final older = local.readCloudUploadPending();
      if (older != null) {
        await local.endCloudUpload(older.uid);
        await local.forgetCloudUploadOffered(
            older.uid, older.bandIds.toSet().difference(move.bandIds));
      }
      migratedBandId = await upload(uid, selectedBandIds: selectedBandIds,
          onProgress: (band, done, total) {
        progress.value = s.t('account.profile_upload.progress_profile', {
          'profile': band,
          'done': '$done',
          'total': '$total',
        });
      });
    } on CloudUploadException catch (e) {
      // Kept, not swallowed. The migrator has already logged it and — when the
      // failure is permanent — dropped the pending flag, so this is the last
      // time the artist hears about it until they ask again.
      failure = e;
    } catch (e, st) {
      // A runner that is not the migrator (a stub, a future provider): still a
      // failure, and still not something to say "it will resume" about.
      failure = CloudUploadException(e, st, transient: false);
    }
  }

  final over = Future.any([run(), left.future]);
  final window = container.read(profileMoveWindowProvider.notifier)..open(uid);
  unawaited(showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _ProgressDialog(progress: progress, over: over),
  ));
  await over;
  account.close();
  window.close();
  if (left.isCompleted || (failure?.accountLeft ?? false)) {
    return _cutOff(container, move, toldBefore);
  }
  moves.end(move);
  final landOn = migratedBandId;
  final stayed =
      failure == null ? _stayed(s, local, move.bandIds) : const <String>[];
  // Three different things happened; the artist is told which. Only a
  // transient failure keeps the pending flag, so only it may promise a resume
  // — a permanent one says what broke and leaves the profiles where they are.
  messenger?.showSnackBar(SnackBar(
    duration: Duration(seconds: failure == null && stayed.isEmpty && elsewhere.isEmpty ? 4 : 10),
    content: Text(switch (failure) {
      null => _movedText(s, stayed, elsewhere: elsewhere),
      final f when f.transient => s.t('account.profile_upload.failed_offline'),
      _ => s.t('account.profile_upload.failed'),
    }),
  ));
  if (failure == null && landOn != null) {
    await _activateMigrated(container, uid, landOn);
  }
}

List<BandAccount> _bandsOf(LocalStore local, Set<String> ids) => [
      for (final band
          in local.readAccountsRegistry()?.accounts ?? const <BandAccount>[])
        if (ids.contains(band.id)) band,
    ];

String _nameOf(AppLocalizations s, BandAccount band) =>
    band.name.trim().isEmpty
        ? s.t('widgets.profile_switcher.unnamed')
        : band.name;

/// The names of the profiles of a move that are still on this device.
List<String> _stayed(AppLocalizations s, LocalStore local, Set<String> moved) =>
    [for (final band in _bandsOf(local, moved)) _nameOf(s, band)];

/// What a move that is through did. It says that the profiles live in the
/// account only when all of them do. Those in [elsewhere] went into another one.
String _movedText(AppLocalizations s, List<String> stayed,
        {List<String> elsewhere = const []}) =>
    [
      if (elsewhere.isNotEmpty)
        s.t('account.profile_upload.elsewhere',
            {'profiles': elsewhere.join(', ')}),
      if (stayed.isNotEmpty)
        s.t('account.profile_upload.stayed', {'profiles': stayed.join(', ')}),
      if (elsewhere.isEmpty && stayed.isEmpty)
        s.t('account.profile_upload.done'),
    ].join('\n\n');

/// Changes when somebody tells the artist that an account is gone.
(int, int) _told(ProviderContainer container) => (
      container.read(accountGoneProvider),
      container.read(signedOutHereProvider),
    );

/// The account of [move] left before the server had everything: the artist
/// reads that the profiles are still here, and the next sign-in asks again.
Future<void> _cutOff(ProviderContainer container, ProfileMove move,
    (int, int) toldBefore) async {
  if (move.confirmed) return;
  final uid = move.uid;
  final local = container.read(localStoreProvider);
  await local.endCloudUpload(uid);
  await local.forgetCloudUploadOffered(uid, move.bandIds);
  // Whoever tells that the account is gone says this, too.
  if (container.read(stripeKeyProvider.notifier).isLeaving(uid) ||
      _told(container) != toldBefore) {
    return;
  }
  // Another account is open: it asks about the profiles itself.
  final moves = container.read(profileMoveProvider.notifier);
  final open = container.read(_openAccountProvider);
  open == null || open == uid ? moves.tell() : moves.end(move);
}

/// Goes on with a move that the end of the app cut off. Nobody looks at it, so
/// it says nothing about a failure: the migrator logs the reason.
///
/// Without a session it ends: a later sign-in is a new question. A session that
/// only failed to open may be back at the next start, and so may Firebase.
///
/// Returns the profiles of the move once it is through, and whether the one that
/// was open on this device moved. Null when it is not through.
Future<({Set<String> bandIds, bool closed})?> resumeCloudUpload(ProviderContainer container) async {
  final local = container.read(localStoreProvider);
  final pending = local.readCloudUploadPending();
  final sessions = container.read(accountSessionsProvider);
  if (pending == null || !sessions.available) return null;
  final (:uid, :bandIds) = pending;
  if (!sessions.hasSlot(uid)) {
    await local.endCloudUpload(uid);
    await local.forgetCloudUploadOffered(uid, bandIds.toSet());
    return null;
  }
  final session = sessions.sessionFor(uid);
  final db = session?.firestore;
  if (db == null) return null;
  final moves = container.read(profileMoveProvider.notifier);
  final move = moves.begin(uid, bandIds.toSet());
  final toldBefore = _told(container);
  bool here() => identical(sessions.sessionFor(uid), session);

  final left = Completer<void>();
  final changes = sessions.changes.listen((_) {
    if (!here() && !left.isCompleted) left.complete();
  });
  ({Set<String> bandIds, bool closed})? through;
  Future<void> run() async {
    try {
      // Not [cloudUploadRunnerProvider]: another account may be open.
      await CloudMigrator(
        local: local,
        secure: container.read(secureStoreProvider),
        db: db,
        accountHere: here,
        onConfirmed: () => move.confirmed = true,
        linkOn: container.read(stripeKeyProvider.notifier).linkOn,
      ).uploadLocalBands(uid);
      through = (
        bandIds: move.bandIds,
        closed: container.read(appStateProvider.notifier).onProfilesMoved(),
      );
    } catch (_) {
      // Logged by the migrator.
    }
  }

  await Future.any([run(), left.future]);
  unawaited(changes.cancel());
  here() ? moves.end(move) : await _cutOff(container, move, toldBefore);
  return through;
}

/// Says how far the move is, and closes itself, and nothing else, when [over]
/// completes. A sign-out may have closed it before, or put a page above it.
class _ProgressDialog extends StatefulWidget {
  const _ProgressDialog({required this.progress, required this.over});

  final ValueNotifier<String> progress;
  final Future<void> over;

  @override
  State<_ProgressDialog> createState() => _ProgressDialogState();
}

class _ProgressDialogState extends State<_ProgressDialog> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.over.then((_) => _close()));
  }

  void _close() {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: widget.progress,
                  builder: (context, value, child) => Text(value.isEmpty
                      ? context.s.t('account.profile_upload.progress')
                      : value),
                ),
              ),
            ],
          ),
        ),
      );
}

/// Lands the artist on the profile they just moved in. The user's mental
/// model is "I moved MY band here" — without this, the uploaded bands
/// arrive through the snapshot listener, the current (unrelated,
/// pre-existing) cloud band stays valid, and the app dumps the artist on
/// it: reads as data loss. The uploaded band reaches the mirror through
/// that listener, so give it a moment to be switchable-to.
Future<void> _activateMigrated(
  ProviderContainer container,
  String uid,
  String bandId,
) async {
  for (var i = 0; i < 40; i++) {
    // The signed-in account may have changed while we waited — the band
    // is not this profile's to switch to any more.
    if (container.read(_openAccountProvider) != uid) return;
    if (container.read(appStateProvider).accounts.any((a) => a.id == bandId)) {
      await container.read(appStateProvider.notifier).switchAccount(bandId);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
}

/// The move-in question, with a checkbox per profile when there is a choice to
/// make. Returns the ids to move — every profile ticked by default, so "move
/// everything" is still one confirm and the old all-or-nothing outcome is the
/// zero-effort one. An empty list is a decline ("Not now"): answered, moving
/// nothing. Null is a dismissal (barrier tap, Back): no answer, the question
/// stands. Those are the three outcomes the gate tells apart — a decline is
/// remembered per profile, a dismissal is not.
///
/// The dialog closes by itself, with null, when the account [uid] is left.
///
/// A single eligible profile gets no checkbox: there is nothing to choose
/// between, so it stays the plain confirm the offer has always been, and its
/// "Move profiles" button reads exactly as before.
///
/// [dataSource] overrides where each row's methods summary is read from — the
/// caller passes the local store's repository so a local band's payment
/// methods still render while a freshly signed-in cloud account is the active
/// profile (its mirror knows nothing of these bands).
Future<List<String>?> showMoveProfilesDialog(
  BuildContext context,
  WidgetRef ref,
  List<BandAccount> profiles, {
  required String uid,
  AccountDataRepository? dataSource,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (context) => _MoveProfilesDialog(
        uid: uid, profiles: profiles, dataSource: dataSource),
  );
}

class _MoveProfilesDialog extends ConsumerStatefulWidget {
  const _MoveProfilesDialog(
      {required this.uid, required this.profiles, this.dataSource});

  /// The account the profiles would move into.
  final String uid;

  final List<BandAccount> profiles;
  final AccountDataRepository? dataSource;

  @override
  ConsumerState<_MoveProfilesDialog> createState() => _MoveProfilesDialogState();
}

class _MoveProfilesDialogState extends ConsumerState<_MoveProfilesDialog> {
  // All ticked by default — the artist who wants the old "move everything"
  // outcome does nothing but confirm.
  late final Set<String> _selected = {for (final b in widget.profiles) b.id};

  void _toggle(String id) => setState(() {
        if (!_selected.remove(id)) _selected.add(id);
      });

  @override
  Widget build(BuildContext context) {
    ref.listen(_openAccountProvider, (_, open) {
      if (open == widget.uid) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      Navigator.of(context).removeRoute(route);
    });
    final s = context.s;
    final c = context.lt;
    final single = widget.profiles.length == 1;
    final count = _selected.length;
    // Honest about the selection: one profile reads "profile", several read
    // "N profiles", and none disables the button (below) rather than lie.
    final moveLabel = count <= 1
        ? s.t('account.profile_upload.move_one')
        : s.t('account.profile_upload.move_selected', {'count': '$count'});
    return AlertDialog(
      scrollable: true,
      title: Text(s.t('account.profile_upload.title')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.t('account.profile_upload.body'),
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          // The key leaves the device with the profile, so this is said in
          // the question itself, not only on the Stripe screen.
          Text(
            s.t('account.profile_upload.stripe_key'),
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              height: 1.45,
              color: c.text,
            ),
          ),
          if (!single) ...[
            const SizedBox(height: 12),
            Text(
              s.t('account.profile_upload.pick_hint'),
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 12.5,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            for (final band in widget.profiles)
              ProfileRow(
                band: band,
                enabled: true,
                dataSource: widget.dataSource,
                onTap: () => _toggle(band.id),
                trailing: Checkbox(
                  value: _selected.contains(band.id),
                  onChanged: (_) => _toggle(band.id),
                ),
              ),
          ],
        ],
      ),
      actions: [
        TextButton(
          // A decline: answered, moving nothing.
          onPressed: () => Navigator.of(context).pop(<String>[]),
          child: Text(s.t('account.profile_upload.decline')),
        ),
        FilledButton(
          // Nothing ticked has nothing to move — the button says so by being
          // dead rather than moving zero profiles and calling it a success.
          onPressed: count == 0
              ? null
              : () => Navigator.of(context).pop(
                    single
                        ? [widget.profiles.single.id]
                        : _selected.toList(),
                  ),
          child: Text(single ? s.t('account.profile_upload.accept') : moveLabel),
        ),
      ],
    );
  }
}
