import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository/account_data_repository.dart';
import '../data/repository/firestore_repository.dart';
import '../data/tip_channel.dart';
import '../data/stripe/stripe_problem.dart';
import '../domain/tip.dart';
import '../domain/app_account.dart';
import '../domain/fx_rates.dart';
import '../domain/live_session.dart';
import '../domain/rollover_math.dart';
import '../domain/stage_settings.dart';
import '../domain/stopped_set.dart';
import '../domain/vessel_count.dart';
import 'jar_requests_publisher.dart';
import 'providers.dart';
import 'session_coordinator.dart';
import 'set_settler.dart';
import 'tip_page_closer.dart';

enum PollHealth { connecting, ok, error }

class LiveState {
  const LiveState({
    required this.session,
    this.health = PollHealth.connecting,
    this.problem,
    this.locked = false,
    this.lastTip,
    this.confettiTick = 0,
    this.newTips = const [],
    this.relay,
  });

  final LiveSession session;
  final PollHealth health;

  /// Why the tips could not be read, while [health] is an error.
  final StripeProblem? problem;

  /// Health of the relay tip feed (MobilePay/Revolut fan page), or null
  /// when this session runs without a relay channel — the stage shows no
  /// second pill then. Never returns to null within a session. Cloud
  /// sessions are ALWAYS null here (#71): no device runs a relay channel —
  /// the server writes fan tips into the account, and the tips-listener's
  /// flow reports through [health] instead.
  final RelayHealth? relay;

  /// Stage lock: input is blocked until the artist authenticates.
  final bool locked;
  final Tip? lastTip;

  /// Increases once per newly arrived tip — UI listens and fires 🎉.
  /// Doubles as the serial for [newTips]: consumers act on the batch only
  /// when this advanced (the batch is CARRIED by later copyWith calls, so
  /// non-emptiness alone means nothing).
  final int confettiTick;

  /// Every tip added in the latest poll tick, with its jar attribution
  /// (fill delta, rollovers) — the stage renderers pour exactly this.
  final List<JarTipAttribution> newTips;

  LiveState copyWith({
    LiveSession? session,
    PollHealth? health,
    StripeProblem? problem,
    bool clearError = false,
    bool? locked,
    Tip? lastTip,
    int? confettiTick,
    List<JarTipAttribution>? newTips,
    RelayHealth? relay,
  }) =>
      LiveState(
        session: session ?? this.session,
        health: health ?? this.health,
        problem: clearError ? null : (problem ?? this.problem),
        locked: locked ?? this.locked,
        lastTip: lastTip ?? this.lastTip,
        confettiTick: confettiTick ?? this.confettiTick,
        newTips: newTips ?? this.newTips,
        relay: relay ?? this.relay,
      );
}

/// Why a set ended that was not stopped on this device.
enum SetEnd {
  /// Another device ended it.
  elsewhere,

  /// It began without internet, and the account has an older set that still
  /// runs.
  olderPlaysOn,
}

/// The end of [session] by a stop on this device.
class _Ending {
  _Ending(this.session, this.coordinator, {required this.signedOut});

  final LiveSession session;
  final SessionCoordinator? coordinator;

  /// Not the artist ends the set here, but the sign-out of this device.
  final bool signedOut;
  late final Future<void> stop;

  /// Ends when the tip page is closed, or left to [SetSettler]. Never throws.
  late final Future<void> page;

  /// Ends when the set is safely in its account, or with the error.
  Future<void>? saved;
}

/// Owns the active session's STATE: incoming-tip attribution, the goal,
/// stage lock, celebration serial, and error wording. Everything transport
/// — where tips come from, crash snapshots, the archive, other devices —
/// lives behind [SessionCoordinator], created per session through
/// [sessionCoordinatorFactoryProvider].
class LiveSessionController extends Notifier<LiveState?> {
  SessionCoordinator? _coordinator;

  /// Keeps the fan page's request state truthful (open window + queue).
  /// Created per session alongside the coordinator; dies with it.
  JarRequestsPublisher? _publisher;

  /// The tip page [_publisher] talks to.
  String? _publisherPage;
  ProviderSubscription<FxRates?>? _fxSub;

  /// The set was resumed or joined with an old copy of the settings, and its
  /// size is compared with the vessel once the server has confirmed them.
  bool _sizeUnchecked = false;

  /// The stop that runs, or the last one that did.
  _Ending? _ending;
  ({LiveSession session, SetEnd why})? _ended;

  /// The account the running set belongs to. The switcher can move meanwhile.
  String? _accountUid;

  /// WHERE this session persists, snapshotted at [_begin] alongside its key
  /// and jars — every persistence write goes to these slots, so a session can
  /// never leak data into another band's history. [AppState.storageId], not
  /// the band id: a demo set belongs to demo's namespace, and writing it
  /// under the active band put a night that never happened into the artist's
  /// own History (#52).
  String _accountId = '';

  /// The device-local presented watermark (#71), loaded at [_begin] for
  /// sessions whose feed replays ([SessionCoordinator.replaysTips]): the
  /// `createdAt` ms of the newest tip THIS device has celebrated, plus the
  /// ids sitting at that exact millisecond (Stripe timestamps are
  /// second-resolution — see [LocalStore.readTipsPresented]). Null for
  /// consume-once feeds (local profiles, demo) — every arrival is genuinely
  /// new there and celebrates exactly as it always has.
  ({int ms, Set<String> ids})? _presented;

  @override
  LiveState? build() {
    ref.onDispose(_teardown);
    return null;
  }

  /// Starts a brand-new session. Throws [SessionAlreadyActiveException]
  /// when the account already runs one on another device (cloud profiles) —
  /// the caller points the artist at the Join banner.
  /// [requestsOpen] is the Go-live toggle's word on taking song requests
  /// tonight; null falls back to the band's master switch — a band that
  /// enabled the feature starts open, everyone else starts (and stays) shut.
  Future<void> start({required int goalMinor, bool? requestsOpen}) async {
    final app = ref.read(appStateProvider);
    // Demo, Stripe, or a relay jar — any of them can host a session; only a
    // fully unconfigured app has nothing to run one against. A band switch
    // in flight means the state is about to be someone else's — refuse.
    if (!app.connected || app.switching) return;
    final now = DateTime.now();
    final session = LiveSession(
      id: 'ses_${now.millisecondsSinceEpoch.toRadixString(36)}',
      startedAt: now,
      currency: app.currency,
      goalMinor: goalMinor,
      capacityMinor: app.settings.stage.resolvedCapacityMinor(
        goalMinor: goalMinor,
        currency: app.currency,
      ),
      requestsOpen: requestsOpen ?? app.takesSongRequests,
    );
    session.requestsOpenAtMs = _pressedAt(session);
    unawaited(ref
        .read(appStateProvider.notifier)
        .updateBand((band) => band.copyWith(lastGoalMinor: goalMinor)));
    await _begin(session, mode: SessionStartMode.fresh);
  }

  /// Restores the session persisted before a crash/app restart. The stored
  /// event cursor means tips made while the app was dead still count. On a
  /// cloud profile the coordinator reconciles with `live/current` first —
  /// a session stopped elsewhere meanwhile resumes as nothing.
  Future<bool> resumeStored() async {
    final app = ref.read(appStateProvider);
    if (app.switching) return false;
    final repo = ref.read(accountDataRepositoryProvider);
    final stored = repo.readActiveSession(app.storageId);
    if (stored == null) return false;
    // An older app stored it. No switch from before is news to it.
    stored.requestsOpenAtMs ??= _pressedAt(stored);
    final resumed = await _begin(stored,
        resumeCursor: repo.readActiveCursor(app.storageId),
        mode: SessionStartMode.resume);
    // The requests can have been switched in the settings meanwhile.
    if (resumed) followSwitch();
    return resumed;
  }

  /// Attaches to the session another device is running (cloud profiles) —
  /// a follower: no poll, no relay channel, tips arrive over the listener.
  ///
  /// A set that was stopped or discarded here and still waits for another device
  /// is neither any more. Throws [DiscardStandsException] when the account does
  /// not answer to that.
  Future<bool> join(ActiveSessionInfo info) async {
    final app = ref.read(appStateProvider);
    if (app.switching) return false;
    final repo = ref.read(accountDataRepositoryProvider);
    final settler = ref.read(setSettlerProvider);
    if (repo is FirestoreRepository &&
        settler.stoppedHere(repo.uid, info.sessionId)) {
      try {
        await settler.takeBack(repo.uid, info.sessionId);
      } catch (e) {
        debugPrint('stop not taken back: ${e.runtimeType}');
        throw const DiscardStandsException();
      }
      if (!ref.mounted || state != null) return false;
      final now = ref.read(appStateProvider);
      if (now.switching || now.storageId != app.storageId) return false;
    }
    final session = LiveSession(
      id: info.sessionId,
      startedAt: DateTime.fromMillisecondsSinceEpoch(info.startedAtMs),
      currency: info.currency,
      goalMinor: info.goalMinor,
      capacityMinor: info.capacityMinor,
      bankedMinor: info.bankedMinor,
      bankedJars: info.bankedJars,
    );
    return _begin(session, mode: SessionStartMode.join);
  }

  /// The artist does not want the set that waits to be resumed. It ends, also in
  /// the account, and is not in the history. Its tips stay there one by one.
  ///
  /// Completes when this device has let go of the set. What became of it comes
  /// with [onAnswer]: in an account that takes a moment, and without internet
  /// [SetSettler] goes on with it later.
  Future<void> discardStored({void Function(Discarded how)? onAnswer}) async {
    final app = ref.read(appStateProvider);
    final repo = ref.read(accountDataRepositoryProvider);
    final set = repo.readActiveSession(app.storageId);
    Discarded? how;
    if (set != null && !app.demo) {
      set.endedAt ??= DateTime.now();
      if (repo is FirestoreRepository) {
        final settler = ref.read(setSettlerProvider);
        final discarded = StoppedSet(
          uid: repo.uid,
          bandId: app.storageId,
          session: set,
          led: false,
          serverKeepsCards: app.stripeMoved,
          discarded: true,
        );
        unawaited(settler.answerTo(discarded).then((how) => onAnswer?.call(how)));
        await settler.add(discarded);
      } else {
        how = await _discardHere(repo, app, set);
      }
    }
    await repo.clearActiveSession(app.storageId);
    ref.read(storedSessionProvider.notifier).refresh();
    if (how != null) onAnswer?.call(how);
  }

  /// [discardStored] without an account.
  Future<Discarded> _discardHere(
      AccountDataRepository repo, AppState app, LiveSession set) async {
    final tab = ref.read(oneTabProvider)(set.id);
    final alone = await tab.tryTake();
    tab.release();
    if (!alone) return Discarded.playsOn;
    // The app was closed during its stop.
    if (repo.readSessionHistory(app.storageId).any((s) => s.id == set.id)) {
      return Discarded.alreadyStopped;
    }
    await repo.appendRelayHistory(app.storageId, [
      for (final tip in set.tips)
        if (tip.livemode) tip,
    ]);
    ref.read(relayHistoryProvider.notifier).refresh();
    if (app.relayJar != null) {
      await ref.read(setSettlerProvider).closePage((
        owner: kLocalAccountId,
        bandId: app.storageId,
        sessionId: set.id,
        endedAt: set.endedAt!,
      ));
    }
    return Discarded.ended;
  }

  Future<bool> _begin(LiveSession session,
      {String? resumeCursor, required SessionStartMode mode}) async {
    _teardown();
    final app = ref.read(appStateProvider);
    _accountId = app.storageId;
    final repo = ref.read(accountDataRepositoryProvider);
    _accountUid = repo is FirestoreRepository && !app.demo ? repo.uid : null;
    // Rates for the goal bar when a set mixes currencies (a £5 Monzo tip in a
    // EUR session). Whatever is cached right now — the stage never waits on the
    // network — and the listener below swaps in a fresher table if one lands
    // mid-set, which re-totals the existing tips rather than leaving them out.
    session.fx = ref.read(fxRatesProvider);
    _fxSub?.close();
    _fxSub = ref.listen<FxRates?>(fxRatesProvider, (_, rates) {
      final current = state;
      if (current == null) return;
      current.session.fx = rates;
      current.session.recount();
      state = current.copyWith();
    });
    // A restored session may owe rollovers (goal edits, older builds).
    session.applyRollovers();

    final coordinator = ref.read(sessionCoordinatorFactoryProvider)(
      SessionEvents(
        onTips: _ingest,
        onPollOk: _markPollOk,
        onPollError: _reportError,
        onRelayHealth: (health) => state = state?.copyWith(relay: health),
        onRemoteGoal: _applyRemoteGoal,
        onRemoteCapacity: _applyRemoteCapacity,
        onRemoteRequests: _applyRemoteRequests,
        onTipsUpdated: _applyUpdatedTips,
        onRemoteEnded: () => _endedBy(SetEnd.elsewhere),
        onRefused: ({required playsOn}) =>
            _endedBy(playsOn ? SetEnd.olderPlaysOn : null),
        onLeadershipTaken: _onLeadershipTaken,
      ),
    );
    _coordinator = coordinator;
    _makePublisher(coordinator);

    // Load the presented watermark BEFORE the coordinator starts: a cloud
    // start attaches the tips listener inside start(), so the whole backlog
    // can flow through _ingest before _begin returns. First run on this
    // band (a fresh install, a brand-new device) seeds to NOW — the honest
    // choice between two evils: a reinstalled device joining a running set
    // must not throw a confetti storm over money it merely re-downloaded,
    // and the price is that a tip landing within the device's clock skew of
    // the seed renders quietly once. Seeding is a deliberate begin-time act,
    // never a reaction to a snapshot — a snapshot (least of all a from-cache
    // one) proves presence, not absence, and must not move the mark.
    if (coordinator.replaysTips) {
      final store = ref.read(localStoreProvider);
      final stored = store.readTipsPresented(_accountId);
      if (stored == null) {
        final now = DateTime.now().millisecondsSinceEpoch;
        unawaited(store.writeTipsPresented(_accountId, now, const []));
        _presented = (ms: now, ids: <String>{});
      } else {
        _presented = (ms: stored.ms, ids: stored.ids.toSet());
      }
    } else {
      _presented = null;
    }

    state = LiveState(session: session, relay: coordinator.relayHealthSeed);
    try {
      await coordinator.start(session,
          resumeCursor: resumeCursor, mode: mode);
    } on SessionSupersededException catch (e) {
      // The stored session was stopped while we were away; the coordinator
      // already archived what the snapshot held. The caller says so when
      // another device did it, unless the set has ended here meanwhile.
      final sayWhy = e.elsewhere &&
          identical(state?.session, session) &&
          !identical(session, _ending?.session);
      _teardown();
      state = null;
      ref.read(storedSessionProvider.notifier).refresh();
      if (sayWhy) rethrow;
      return false;
    } catch (_) {
      // Already running in another band or on another device, which the caller
      // shows, or refused. A set without its transports would stay at
      // "Connecting…" for ever.
      _teardown();
      state = null;
      ref.read(storedSessionProvider.notifier).refresh();
      rethrow;
    }
    ref.read(storedSessionProvider.notifier).refresh();
    // Tell the fan page where tonight's requests stand — arm (or re-arm)
    // the open window after a fresh start or a resume, and close a leftover
    // one when the artist went live with requests off. Only the publishing
    // device speaks (local: this one; cloud: the leader — a joining
    // follower stays quiet). Bands that never enabled the feature skip the
    // relay round-trip entirely: their fan page shows no request UI anyway.
    // On a routed jar it also names the set, and the previous night's leftover
    // map goes.
    if ((session.requestsOpen || app.takesSongRequests) &&
        coordinator.publishesRequests) {
      _publisher?.onOpenChanged(session, resetQueue: true);
    }
    // While no device was in the set, nobody sent the size of a new vessel.
    // An old copy of the settings must not have a say in it.
    final now = ref.read(accountDataRepositoryProvider);
    if (mode != SessionStartMode.fresh && runsOn(now)) {
      final repo = now as FirestoreRepository;
      if (repo.accountSettingsConfirmed) {
        matchVessel(keepsOlderSize: true);
      } else {
        _sizeUnchecked = true;
        unawaited(repo.whenSettingsConfirmed.then((_) {
          if (_sizeUnchecked && identical(state?.session, session)) {
            matchVessel(keepsOlderSize: true);
          }
        }));
      }
    }
    return true;
  }

  /// Applies freshly arrived tips — from the Stripe poll, the relay
  /// channel, or the cloud tips listener — to the session: attribution
  /// (fill deltas, rollovers), the newTips batch + confettiTick celebration
  /// serial, and the crash-recovery snapshot (via the coordinator).
  /// Duplicates (same tip id) are dropped by the session, so at-least-once
  /// feeds are safe to replay through here.
  void _ingest(List<Tip> fresh) {
    final current = state;
    if (current == null || fresh.isEmpty) return;
    final tips = <JarTipAttribution>[];
    for (final incoming in fresh) {
      final attributed = current.session.addTipAttributed(incoming);
      if (attributed != null) tips.add(attributed);
    }
    if (tips.isEmpty) return; // every one a duplicate — nothing changed
    // The celebration gate (#71): on a replaying feed, only tips this
    // device has not presented yet — newer than the watermark, or at its
    // exact millisecond without being among its ids — are NEW TO THIS
    // DEVICE. A mid-set joiner's backfill (or a re-attach replaying the
    // night) renders as money without a confetti storm. The mark advances
    // exactly here, on actual presentation, to the newest createdAt just
    // celebrated — never on snapshot arrival, so a from-cache snapshot can
    // prove tips into the session but can never push the mark past money
    // not yet shown.
    final mark = _presented;
    final unseen = mark == null
        ? tips
        : [
            for (final t in tips)
              if (t.tip.createdAt.millisecondsSinceEpoch > mark.ms ||
                  (t.tip.createdAt.millisecondsSinceEpoch == mark.ms &&
                      !mark.ids.contains(t.tip.id)))
                t,
          ];
    debugPrint('live ingest: +${tips.length} tip(s) '
        '(${unseen.length} unseen), total ${current.session.totalMinor}');
    if (unseen.isEmpty) {
      // Replayed money only: totals and the queue moved, the stage stays
      // quiet — the same restraint _applyUpdatedTips shows a rewrite.
      state = current.copyWith(session: current.session);
    } else {
      if (mark != null) _advancePresented(mark, unseen);
      state = current.copyWith(
        lastTip: unseen.last.tip,
        confettiTick: current.confettiTick + unseen.length,
        newTips: unseen,
      );
    }
    _coordinator?.onTipsIngested(
        current.session, [for (final t in tips) t.tip]);
    // Tip-page (relay) tips exist nowhere but this device — archive them so
    // History still has them after the session ends. Real money only: demo
    // relay tips (livemode:false) must never enter the archive. Replays
    // (relay redelivery, resume/backfill) are deduped by id in the store,
    // same as the session dedupes above, so double-writes are harmless.
    final relayTips = [
      for (final tip in tips)
        if (!tip.tip.verified && tip.tip.livemode) tip.tip,
    ];
    if (relayTips.isNotEmpty) {
      // Fire-and-forget like the snapshot above. setString updates the
      // SharedPreferences in-memory cache synchronously, so the refresh
      // below already sees the new tips — only the disk write is deferred.
      unawaited(ref
          .read(accountDataRepositoryProvider)
          .appendRelayHistory(_accountId, relayTips));
      ref.read(relayHistoryProvider.notifier).refresh();
    }
    // A request tip moved the queue — the fan page should follow (throttled;
    // a publishing storm never outruns the relay's quota).
    if (tips.any((t) => t.tip.songId != null)) _publishQueue();
  }

  /// Advances the presented watermark past [unseen] (all just celebrated):
  /// the newest createdAt wins, and the ids at that exact millisecond ride
  /// along — merged with the previous boundary when the millisecond stands
  /// still (two same-second Stripe tips across two batches).
  void _advancePresented(
      ({int ms, Set<String> ids}) mark, List<JarTipAttribution> unseen) {
    var newest = mark.ms;
    for (final t in unseen) {
      final ms = t.tip.createdAt.millisecondsSinceEpoch;
      if (ms > newest) newest = ms;
    }
    final ids = <String>{
      if (newest == mark.ms) ...mark.ids,
      for (final t in unseen)
        if (t.tip.createdAt.millisecondsSinceEpoch == newest) t.tip.id,
    };
    _presented = (ms: newest, ids: ids);
    unawaited(ref
        .read(localStoreProvider)
        .writeTipsPresented(_accountId, newest, ids.toList()));
  }

  /// Publishes the current queue if this device is the session's voice on
  /// the relay (see [SessionCoordinator.publishesRequests]). [pressed] on any
  /// device, or because of a tip ([SessionCoordinator.passesOnTips]).
  void _publishQueue({bool pressed = false}) {
    final current = state;
    if (current == null || !_speaks(pressed: pressed)) return;
    _publisher?.onQueueChanged(current.session);
  }

  /// Same, for open-flag flips — immediate, no throttle.
  void _publishOpen() {
    final current = state;
    if (current == null || !_speaks(pressed: true)) return;
    // A former leader may have missed tips.
    _publisher?.onOpenChanged(current.session,
        resetQueue: _speaks(pressed: false));
  }

  void _makePublisher(SessionCoordinator coordinator) {
    _publisherPage = ref.read(appStateProvider).relayJar?.jarId;
    _publisher = ref.read(jarRequestsPublisherFactoryProvider)(
        serverComputesTotals: coordinator.serverComputesRequestTotals);
  }

  /// The open band has another tip page by now. When it is the band of the
  /// running set, the new page hears where the requests stand, with everything
  /// fans have asked for so far: it knows nothing. Only the publishing device
  /// says it. One that takes over later says it then, because the old leader
  /// may not have come to it. While requests are off, it waits until they go on.
  ///
  /// Without an account the set also hears of tips from the page itself.
  void followPage() {
    final current = state;
    final coordinator = _coordinator;
    final app = ref.read(appStateProvider);
    if (current == null ||
        coordinator == null ||
        _publisher == null ||
        app.storageId != _accountId ||
        app.relayJar?.jarId == _publisherPage) {
      return;
    }
    // Not [JarRequestsPublisher.onStop]: the old page is deleted.
    _publisher?.dispose();
    _makePublisher(coordinator);
    if (coordinator.publishesRequests &&
        (current.session.requestsOpen || app.takesSongRequests)) {
      _publisher?.onNewPage(current.session);
    }
    if (coordinator is LocalSessionCoordinator) {
      final relay = ref.read(relayChannelFactoryProvider)(
          demo: app.demo, jar: app.effectiveRelayJar, secret: app.relaySecret);
      if (relay != null) coordinator.addRelay(relay);
    }
  }

  /// [tips] of set [sessionId] of band [bandId], from a tip page that the band
  /// has no more ([OldTipPages]). The set may be running, wait to be resumed or
  /// be over. Completes when they are saved, and throws when they are not. A tip
  /// that the set has already counts once.
  Future<void> addLateTips(AccountDataRepository repo, String bandId,
      String sessionId, List<Tip> tips) async {
    final ending = _ending;
    if (ending?.session.id == sessionId) {
      try {
        await ending!.stop;
      } catch (_) {
        // Its own caller hears of it.
      }
    }
    final running = state?.session;
    if (running?.id == sessionId) {
      _ingest(tips);
      // Also without [tips]: the set can have heard them itself just now.
      await repo.saveActiveSession(bandId, running!, null);
      return;
    }
    if (tips.isEmpty) return;
    // Read and written without a pause: the set can be resumed any moment.
    final stored = repo.readActiveSession(bandId);
    if (stored?.id == sessionId) {
      stored!.fx = ref.read(fxRatesProvider);
      tips.forEach(stored.addTipAttributed);
      final saved = repo.saveActiveSession(bandId, stored, null);
      ref.read(storedSessionProvider.notifier).refresh();
      await saved;
    } else {
      LiveSession? past;
      for (final set in repo.readSessionHistory(bandId)) {
        if (set.id == sessionId) past = set;
      }
      if (past != null) {
        past.fx = ref.read(fxRatesProvider);
        tips.forEach(past.addTipAttributed);
        await repo.appendSessionToHistory(bandId, past);
      } else if (repo is FirestoreRepository) {
        // The account's sets may not be here yet.
        throw StateError('set not found');
      }
      // A set the artist has discarded: History still shows its tips.
    }
    await repo.appendRelayHistory(bandId, tips);
    ref.read(relayHistoryProvider.notifier).refresh();
  }

  bool _speaks({required bool pressed}) =>
      (pressed
          ? _coordinator?.publishesRequests
          : _coordinator?.passesOnTips) ??
      false;

  /// This device took a dead leader's session over (cloud only): it is the
  /// fan page's one voice now, so re-arm the request window and republish
  /// the queue exactly the way a leading start does in [_begin] — the old
  /// leader may have died with its last publish unsent. Same gate as there:
  /// bands that never enabled the feature skip the relay round-trip, and
  /// the session's own request state arrived off `live/current` before the
  /// takeover fired (the doc listener delivers requests before it bids).
  void _onLeadershipTaken() {
    final current = state;
    if (current == null || !(_coordinator?.publishesRequests ?? false)) return;
    if (current.session.requestsOpen ||
        ref.read(appStateProvider).takesSongRequests) {
      _publisher?.onOpenChanged(current.session, resetQueue: true);
    }
  }

  void _markPollOk() {
    final current = state;
    if (current == null || current.health == PollHealth.ok) return;
    state = current.copyWith(health: PollHealth.ok, clearError: true);
  }

  void _reportError(Object e) {
    debugPrint('live poll error: $e');
    final problem = stripeProblemOf(e);
    if (problem.needsNewKey && ref.read(appStateProvider).stripeReports) {
      // The tips arrive without this key: nothing is wrong with the set.
      return _markPollOk();
    }
    state = state?.copyWith(health: PollHealth.error, problem: problem);
  }

  /// The app is on screen again — redial the relay feed rather than wait for
  /// the OS to surface a socket that died while we were suspended. No-op for
  /// sessions without a relay jar.
  void relayReconnectNow() => _coordinator?.reconnectNow();

  void editGoal(int goalMinor) {
    final current = state;
    if (current == null || goalMinor <= 0) return;
    current.session.goalMinor = goalMinor;
    // Under the Auto vessel the capacity IS the goal — the edit moves both
    // (and lowering it can instantly owe rollovers).
    // Another device may have changed the vessel, so ask the newest settings.
    final settings = ref.read(appStateProvider.notifier).newestSettings;
    final auto = settings.stage.vessel == JarVessel.auto;
    if (auto) current.session.resize(goalMinor);
    state = current.copyWith(session: current.session);
    _coordinator?.onGoalEdited(current.session);
    if (auto) {
      _coordinator?.onCapacityEdited(current.session);
      matchVessel();
    }
    unawaited(ref
        .read(appStateProvider.notifier)
        .updateBand((band) => band.copyWith(lastGoalMinor: goalMinor)));
  }

  /// The vessel capacity changed mid-set (a stage-look edit while live). The
  /// [editGoal] mold: equal values are free — the stage-look sheet calls
  /// this on EVERY edit, and only a real capacity move should bank/sync.
  void editCapacity(int capacityMinor) {
    final current = state;
    if (current == null || capacityMinor <= 0) return;
    if (current.session.capacityMinor == capacityMinor) return;
    current.session.resize(capacityMinor);
    state = current.copyWith(session: current.session);
    _coordinator?.onCapacityEdited(current.session);
  }

  /// The artist picked a vessel on this device: the set counts with its size
  /// at once.
  void fitVessel() {
    final session = state?.session;
    if (session == null) return;
    editCapacity(_vesselSize(session, session.goalMinor));
    matchVessel();
  }

  /// Another vessel came with the account's settings.
  void followVessel() {
    if (!_sizeUnchecked) matchVessel();
  }

  /// Gives the set in the account the size of the vessel on this stage, worked
  /// out when it is sent. Also for a vessel picked on another device: that one
  /// may not be in the set, and then nobody else sends its size.
  ///
  /// With [keepsOlderSize] a set stays at the size an older app gave this
  /// vessel: nobody has changed it since.
  void matchVessel({bool keepsOlderSize = false}) {
    final session = state?.session;
    if (session == null) return;
    _sizeUnchecked = false;
    _coordinator?.matchCapacity((goal, stored) => keepsOlderSize &&
            stored != null &&
            ref
                .read(appStateProvider)
                .settings
                .stage
                .isOlderSize(stored, session.currency)
        ? stored
        : _vesselSize(session, goal));
  }

  int _vesselSize(LiveSession session, int goalMinor) =>
      ref.read(appStateProvider).settings.stage.resolvedCapacityMinor(
            goalMinor: goalMinor,
            currency: session.currency,
          );

  /// Whether the running set belongs to the account that [repo] serves.
  bool runsOn(AccountDataRepository repo) =>
      state != null && repo is FirestoreRepository && repo.uid == _accountUid;

  /// A goal edit landed from another device (last-write-wins through the
  /// coordination doc). Echoes of our own edits arrive here too — equal
  /// values are dropped so nothing loops.
  void _applyRemoteGoal(int goalMinor) {
    final current = state;
    if (current == null || goalMinor <= 0) return;
    if (current.session.goalMinor == goalMinor) return;
    current.session.goalMinor = goalMinor;
    state = current.copyWith(session: current.session);
  }

  /// The size and the full vessels in the account — [_applyRemoteGoal]'s
  /// discipline.
  void _applyRemoteCapacity(VesselCount count) {
    final current = state;
    if (current == null || count.sizeMinor <= 0) return;
    if (!current.session.countFrom(count)) return;
    state = current.copyWith(session: current.session);
  }

  /// The mid-set pause/resume for song requests. Session state first, then
  /// the other devices (coordination doc), then the fan page — immediately,
  /// because "we stopped taking requests" must not wait out a throttle.
  void toggleRequestsOpen() =>
      setRequestsOpen(!(state?.session.requestsOpen ?? false));

  /// [toggleRequestsOpen]'s explicit form. Equal state is a no-op, so an echo
  /// costs no relay call.
  void setRequestsOpen(bool open) {
    final current = state;
    if (current == null || current.session.requestsOpen == open) return;
    _setOpen(current, open, _pressedAt(current.session));
  }

  /// The switch in the settings, on this device or another one, reaches the
  /// RUNNING set: a set that went live before the feature was enabled could
  /// otherwise never take a request until it was stopped and restarted. Only one
  /// that is newer than the last press in the set counts, so an edit of the songs
  /// or a tap that arrives late does not end a pause.
  void followSwitch() {
    final current = state;
    final app = ref.read(appStateProvider);
    final pressed = current?.session.requestsOpenAtMs;
    final switched = app.band.songRequests.switchedAtMs;
    if (current == null ||
        pressed == null ||
        switched == null ||
        switched <= pressed ||
        app.storageId != _accountId) {
      return;
    }
    _setOpen(current, app.takesSongRequests, switched);
  }

  /// The time of a press in [session] now. Later than anything it follows, which
  /// may have come from a device whose clock is ahead.
  int _pressedAt(LiveSession session) => [
        DateTime.now().millisecondsSinceEpoch,
        (session.requestsOpenAtMs ?? 0) + 1,
        ref.read(appStateProvider).band.songRequests.switchedAtMs ?? 0,
      ].reduce(max);

  void _setOpen(LiveState current, bool open, int at) {
    final session = current.session;
    final changed = session.requestsOpen != open;
    session.requestsOpen = open;
    session.requestsOpenAtMs = at;
    state = current.copyWith(session: session);
    _coordinator?.onRequestsEdited(session);
    if (changed) _publishOpen();
  }

  /// Marks a request played/skipped ([LiveSession.statusPlayed]/
  /// [LiveSession.statusSkipped]); null puts it back in the queue.
  void setSongStatus(String songId, String? status) {
    final current = state;
    if (current == null) return;
    if (status == null) {
      current.session.clearSongStatus(songId);
    } else {
      current.session.setSongStatus(songId, status);
    }
    state = current.copyWith(session: current.session);
    _coordinator?.onRequestsEdited(current.session);
    _publishQueue(pressed: true);
  }

  /// The artist vouched for a fan-declared (relay) tip: flip it to verified
  /// in place. Survives a crash via the snapshot the coordinator persists,
  /// and reaches other devices through the rewritten tip doc.
  void markVerified(String tipId) {
    final current = state;
    if (current == null) return;
    Tip? match;
    for (final tip in current.session.tips) {
      if (tip.id == tipId) {
        match = tip;
        break;
      }
    }
    if (match == null || match.verified) return;
    final verified = match.copyWith(verified: true);
    current.session.replaceTip(verified);
    state = current.copyWith(session: current.session);
    _coordinator?.onTipVerified(current.session, verified);
    _publishQueue(pressed: true);
  }

  /// Request state landed from another device through the coordination doc. The
  /// last press counts, by its time [atMs]. An older app does not note that:
  /// then what arrives last counts. Echoes of our own edits arrive here too —
  /// equal state is dropped, the same discipline as [_applyRemoteGoal]. When
  /// THIS device is the publisher (the leader), a follower's flip is
  /// republished to the fan page from here — that is the only road a follower's
  /// edit has to it.
  ///
  /// A former leader does so, too. A late message of its own can reach the page
  /// after the newer press of another device, and only this puts it right.
  void _applyRemoteRequests(
      bool open, int? atMs, Map<String, String> statuses) {
    final current = state;
    if (current == null) return;
    final session = current.session;
    final here = session.requestsOpenAtMs;
    // The account does not know the press of this device yet.
    final newerHere = atMs != null && here != null && here > atMs;
    if (newerHere) open = session.requestsOpen;
    final openChanged = session.requestsOpen != open;
    if (!newerHere) {
      session.requestsOpenAtMs = atMs ??
          (openChanged || here == null
              ? DateTime.now().millisecondsSinceEpoch
              : here);
    }
    if (openChanged || !mapEquals(session.songStatuses, statuses)) {
      session.requestsOpen = open;
      session.replaceSongStatuses(statuses);
      state = current.copyWith(session: session);
      if (openChanged) {
        _publishOpen();
      } else {
        _publishQueue(pressed: true);
      }
    }
    if (newerHere) _coordinator?.onRequestsEdited(session);
    // It may have been switched in the settings before this device joined.
    followSwitch();
  }

  /// Rewritten tip docs from the cloud listener — the same money the
  /// session already holds, updated in place. Deliberately NOT the ingest
  /// path: no confetti, no newTips batch, no relay archive append.
  void _applyUpdatedTips(List<Tip> updated) {
    final current = state;
    if (current == null) return;
    var changed = false;
    for (final tip in updated) {
      changed = current.session.replaceTip(tip) || changed;
    }
    if (!changed) return;
    state = current.copyWith(session: current.session);
    _publishQueue();
  }

  void setLocked(bool locked) {
    state = state?.copyWith(locked: locked);
  }

  /// Ends the session, archives it, and returns it for the summary screen.
  ///
  /// [durable] is passed straight to the coordinator: the callers that tear
  /// the account's Firebase app down right after this (the venue end-of-stint,
  /// the revocation guard) ask for a committed archive and get an
  /// [ArchiveNotCommittedException] when it cannot be had. The stage's own
  /// Stop leaves it false and stays instant — see [SessionCoordinator.stop].
  ///
  /// A second stop of the same set waits for the first. A [durable] one then
  /// makes sure that the set is saved. It also waits for the word to the tip
  /// page: its caller ends the session that this needs.
  Future<LiveSession?> stop({bool durable = false}) =>
      _end(durable: durable, signedOut: false);

  Future<LiveSession?> _end(
      {required bool durable, required bool signedOut}) async {
    final session = state?.session;
    if (session == null) return null;
    var ending = _ending;
    if (ending == null || !identical(ending.session, session)) {
      ending = _ending = _Ending(session, _coordinator, signedOut: signedOut);
      final stop = ending.stop = _stop(ending, durable: durable);
      if (durable) ending.saved = stop;
    }
    try {
      await (durable ? ending.saved ??= _save(ending) : ending.stop);
    } finally {
      if (durable) await ending.page;
    }
    return session;
  }

  Future<void> _save(_Ending ending) async {
    try {
      await ending.stop;
    } catch (_) {
      // Its own caller hears of it. Here only the second try counts.
    }
    await ending.coordinator?.stop(ending.session, durable: true);
  }

  Future<void> _stop(_Ending ending, {required bool durable}) async {
    _coordinator = null;
    final session = ending.session..endedAt = DateTime.now();
    // The set is over and must not wait on the relay. Ungated on leadership —
    // ANY device may stop the whole session, and the leader learns of it
    // through onRemoteEnded, which never sends the close.
    final publisher = _publisher;
    _publisher = null;
    final stopped = Completer<void>();
    ending.page = _closePage(publisher, ending, stopped.future)
        .catchError((Object e) => debugPrint('tip page: ${e.runtimeType}'));
    _fxSub?.close();
    _fxSub = null;
    try {
      await ending.coordinator?.stop(session, durable: durable);
    } finally {
      stopped.complete();
      // The set is over whatever the archive did — the transports are down and
      // the stage must not be left on a night that ended. A failure goes on to
      // the caller: it is the one that knows what it is about to destroy.
      //
      // The saved set is gone only now, and Home may have looked before.
      ref.read(storedSessionProvider.notifier).refresh();
      // Another set may be running by now: a sign-out does not wait for ever.
      if (identical(state?.session, session)) {
        state = null;
        // Tips that arrived during the set aren't in the home preview's cached
        // Stripe query — refresh it so Recent tips reflects the night just
        // played.
        ref.invalidate(recentTipsProvider);
        // An account flip that landed mid-set held its profile reload back —
        // this is the moment it runs (see AppStateNotifier.onSessionEnded).
        ref.read(appStateProvider.notifier).onSessionEnded();
      }
    }
  }

  /// Tells the tip page that [session] is over. What does not get through is
  /// kept, and [SetSettler] tries again, but not before the account has heard of
  /// the end ([stopped]) or could not: until then it says that the set runs.
  ///
  /// A device that does not lead the set first waits until the account has its
  /// end. When that did not get there, the set goes on elsewhere, with its
  /// requests. Then the page is left to [SetSettler], which asks the account.
  ///
  /// So does a leader that was signed out while another device was in the set:
  /// the account may not listen to it any more.
  Future<void> _closePage(JarRequestsPublisher? publisher, _Ending ending,
      Future<void> stopped) async {
    if (publisher == null) return;
    final session = ending.session;
    final coordinator = ending.coordinator;
    // Asked before the stop, which takes the lead away.
    final leads = coordinator == null ||
        coordinator.passesOnTips &&
            !(ending.signedOut && coordinator.othersThere);
    if (!publisher.hasPage) {
      await publisher.onStop(session);
      return;
    }
    final settler = ref.read(setSettlerProvider);
    final page = (
      owner: _accountUid ?? kLocalAccountId,
      bandId: _accountId,
      sessionId: session.id,
      endedAt: session.endedAt!,
    );
    // Kept first, because the app may be closed next. Not waited for: a slow
    // storage must not hold up the close.
    unawaited(settler.holdPage(page));
    // Not for the whole stop, which goes on with the last tips.
    final ended = leads ||
        await Future.any(
            [coordinator.endReached, stopped.then((_) => false)]);
    if (!ended) publisher.dispose();
    final closed = ended &&
        await publisher
            .onStop(session)
            .timeout(TipPageCloser.patience, onTimeout: () => false);
    if (closed) {
      await settler.closed(page);
    } else {
      await stopped;
      settler.releasePage(page);
    }
  }

  /// What the artist has to hear about the end of [session]. Null after a Stop,
  /// a sign-out or the end of the account here, and for another artist. Whoever
  /// asks says it, so it is answered once.
  SetEnd? takeWhyEnded(LiveSession session) {
    final ended = _ended;
    if (!identical(session, ended?.session)) return null;
    _ended = null;
    final repo = ref.read(accountDataRepositoryProvider);
    final uid = repo is FirestoreRepository ? repo.uid : null;
    return uid == _accountUid ? ended!.why : null;
  }

  /// The session ended without a Stop here: tear down to "no session"
  /// WITHOUT the summary — only the stopping device gets the return value,
  /// and the archive is already its doing.
  void _endedBy(SetEnd? why) {
    final session = state?.session;
    // Not when the artist has pressed Stop here meanwhile.
    if (session != null &&
        why != null &&
        !identical(session, _ending?.session)) {
      _ended = (session: session, why: why);
    }
    _abandon();
  }

  void _abandon() {
    if (state == null) return;
    _teardown();
    state = null;
    ref.read(storedSessionProvider.notifier).refresh();
    ref.invalidate(recentTipsProvider);
    ref.read(appStateProvider.notifier).onSessionEnded();
  }

  /// Account [uid] was deleted. Its set ends like one that was stopped on
  /// another device: there is nothing left to archive it in.
  void accountDeleted(String uid) {
    if (_accountUid == uid) _abandon();
  }

  /// This device was signed out of account [uid], which is still there: its set
  /// is archived in it when that is possible. [open] says that the account is
  /// the open one, and then a demo set ends as well.
  Future<void> accountSignedOut(String uid, {required bool open}) async {
    if (_accountUid == uid || open && _accountUid == null) {
      await _end(durable: true, signedOut: true);
    }
  }

  void _teardown() {
    _sizeUnchecked = false;
    _fxSub?.close();
    _fxSub = null;
    // The abandon path: cancel any pending publish WITHOUT closing the
    // window: a session ended elsewhere is the stopping device's to close (see
    // [JarRequestsPublisher.dispose] for messages that crossed).
    _publisher?.dispose();
    _publisher = null;
    final coordinator = _coordinator;
    _coordinator = null;
    if (coordinator != null) unawaited(coordinator.dispose());
  }
}

final liveSessionProvider =
    NotifierProvider<LiveSessionController, LiveState?>(
        LiveSessionController.new);

/// The active band's session persisted for crash/restart recovery — watched
/// separately from [liveSessionProvider] because discarding/resuming it
/// never changes [LiveState] (which stays null throughout), so nothing would
/// tell widgets to rebuild. Refreshed explicitly wherever the active-session
/// storage key is written or cleared; watching the account id rebuilds it on
/// every band switch.
class StoredSessionNotifier extends Notifier<LiveSession?> {
  @override
  LiveSession? build() {
    // storageId, not accountId: entering and leaving demo changes WHERE the
    // snapshot lives without changing the band, and the two must not be able
    // to see each other's unfinished sets (#52).
    final storageId =
        ref.watch(appStateProvider.select((s) => s.storageId));
    // The snapshot is device-local, but a band switch inside a cloud
    // profile arrives as a revision bump rather than a new account id.
    ref.watch(repoRevisionProvider);
    return ref
        .read(accountDataRepositoryProvider)
        .readActiveSession(storageId);
  }

  void refresh() => state = ref
      .read(accountDataRepositoryProvider)
      .readActiveSession(ref.read(appStateProvider).storageId);
}

final storedSessionProvider =
    NotifierProvider<StoredSessionNotifier, LiveSession?>(
        StoredSessionNotifier.new);
