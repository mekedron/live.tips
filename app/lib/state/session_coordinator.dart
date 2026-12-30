import 'dart:async';

import '../core/one_tab.dart';
import '../data/repository/account_data_repository.dart';
import '../data/stripe/stripe_client.dart';
import '../data/tip_channel.dart';
import '../data/tip_source.dart';
import '../domain/live_session.dart';
import '../domain/tip.dart';
import '../domain/vessel_count.dart';

/// How a session comes to exist on this device.
enum SessionStartMode {
  /// "Go live" — a brand-new session created here.
  fresh,

  /// Recovering the crash snapshot after an app restart.
  resume,

  /// Joining a session another device is already running (cloud accounts).
  join,
}

/// The account already runs a live session somewhere — thrown by a cloud
/// start so the UI can point at the Join banner instead of silently forking
/// the night into two sessions.
class SessionAlreadyActiveException implements Exception {
  const SessionAlreadyActiveException(this.bandId);

  /// The band the running session belongs to.
  final String bandId;

  @override
  String toString() => 'SessionAlreadyActiveException($bandId)';
}

/// A resumed snapshot's session is no longer the account's active one —
/// another device stopped (or replaced) it while this device was away. The
/// coordinator has already archived what the snapshot held; there is nothing
/// left to resume.
class SessionSupersededException implements Exception {
  const SessionSupersededException({required this.elsewhere});

  /// Another device ended it. Not when it was stopped on this one, or when the
  /// account cannot say.
  final bool elsewhere;
}

/// A [SessionCoordinator.stop] that was asked to COMMIT the archive could not
/// get it to land (offline, a revoked handle, a network that never answered).
///
/// Only a durable stop throws it, and only the two callers that are about to
/// destroy the write queue ask for one — for them "the write is queued" is not
/// an answer, because the queue is what they are about to delete. The set is
/// over regardless: the caller logs this and finishes its teardown, and what
/// survives of the night is the tips already in `sessions/{id}/tips`, which the
/// history reads back (see [FirestoreRepository.readSessionHistory]).
class ArchiveNotCommittedException implements Exception {
  const ArchiveNotCommittedException(this.sessionId, this.cause);

  final String sessionId;

  /// What the write actually failed with — a timeout, permission-denied on a
  /// revoked device, a dead handle.
  final Object cause;

  @override
  String toString() => 'ArchiveNotCommittedException($sessionId): $cause';
}

/// The controller-side surface a coordinator drives. Everything lands back
/// in [LiveSessionController]: tips go through the one ingest path
/// (attribution, confetti, dedupe by id), health through the one error
/// mapper — so the stage behaves identically whatever the transport.
class SessionEvents {
  const SessionEvents({
    required this.onTips,
    required this.onPollOk,
    required this.onPollError,
    required this.onRelayHealth,
    required this.onRemoteGoal,
    required this.onRemoteCapacity,
    required this.onRemoteRequests,
    required this.onTipsUpdated,
    required this.onRemoteEnded,
    required this.onRefused,
    required this.onLeadershipTaken,
  });

  /// Freshly arrived tips, chronological. NOT exactly-once — the consumer
  /// dedupes by tip id.
  final void Function(List<Tip> fresh) onTips;

  /// The tip feed is healthy (a poll succeeded / the listener delivered).
  final void Function() onPollOk;

  /// The tip feed failed; the raw error — wording is the controller's job.
  final void Function(Object error) onPollError;

  /// A relay (push feed) health transition.
  final void Function(RelayHealth health) onRelayHealth;

  /// The goal changed on ANOTHER device (cloud sessions only).
  final void Function(int goalMinor) onRemoteGoal;

  /// The size of the vessel in the account, and what was full when it became
  /// that size (cloud sessions only). Same LWW + equal-value-drop discipline as
  /// [onRemoteGoal]. Every device counts on from here.
  final void Function(VesselCount count) onRemoteCapacity;

  /// Song-request state (the open flag, when the artist chose it, and the
  /// played/skipped statuses) from the coordination doc (cloud sessions only).
  /// The time is null when an older app wrote it. Echoes of this device's own
  /// edits arrive here too — the controller drops equal values, exactly
  /// like [onRemoteGoal].
  final void Function(bool open, int? atMs, Map<String, String> statuses)
      onRemoteRequests;

  /// Tips ALREADY in the session whose docs were rewritten (cloud sessions
  /// only) — a "Mark verified" on another device, typically. Not new money:
  /// the controller replaces in place, no confetti, no newTips batch.
  final void Function(List<Tip> updated) onTipsUpdated;

  /// The session was stopped on ANOTHER device (cloud sessions only) — the
  /// controller tears down without a summary; the stopping device owns it.
  final void Function() onRemoteEnded;

  /// The account does not take a set that already runs here (cloud sessions
  /// only). It ends like one stopped elsewhere, but no other device ended it.
  /// [playsOn]: because an older set still runs, on another device or in another
  /// tab.
  final void Function({required bool playsOn}) onRefused;

  /// THIS device just took a dead leader's session over (cloud sessions
  /// only; the lease lapsed). The transports are already up — the controller
  /// republishes the jar request state, because the fan page listens to the
  /// leader alone and the old one may have died with its last publish
  /// unsent. Never fires on a leading START: [SessionCoordinator.start]
  /// returns with leadership settled and the controller publishes there.
  final void Function() onLeadershipTaken;
}

/// The account did not answer, so the set that was stopped or discarded here
/// stays so and cannot be joined yet.
class DiscardStandsException implements Exception {
  const DiscardStandsException();
}

/// The account's coordination doc (`users/{uid}/live/current`), decoded.
/// One doc per ACCOUNT — that is what makes "one active session per
/// account" structural rather than best-effort.
class ActiveSessionInfo {
  const ActiveSessionInfo({
    required this.active,
    required this.bandId,
    required this.sessionId,
    required this.startedAtMs,
    required this.currency,
    required this.goalMinor,
    required this.capacityMinor,
    required this.goalUpdatedAtMs,
    required this.leaderDeviceId,
    required this.leaderLeaseUntilMs,
    this.endedAtMs,
    this.bankedMinor = 0,
    this.bankedJars = 0,
  });

  final bool active;
  final String bandId;
  final String sessionId;
  final int startedAtMs;
  final String currency;
  final int goalMinor;

  /// The session's banking denominator. A doc written by an old build has no
  /// capacity field — [fromData] falls back to the goal, which reproduces
  /// that build's own banking math exactly.
  final int capacityMinor;
  final int goalUpdatedAtMs;

  /// Which device runs the Stripe poll + relay feed right now, and until
  /// when its claim is presumed alive (heartbeaten on every poll tick).
  final String leaderDeviceId;
  final int leaderLeaseUntilMs;
  final int? endedAtMs;

  /// What was full when the vessel got its size, see [VesselCount].
  final int bankedMinor;
  final int bankedJars;

  /// Null for a missing or malformed doc — a broken doc must never take
  /// the banner (or a join) down with it.
  static ActiveSessionInfo? fromData(Map<String, dynamic>? data) {
    if (data == null) return null;
    final bandId = data['bandId'];
    final sessionId = data['sessionId'];
    if (bandId is! String || sessionId is! String) return null;
    final goalMinor = (data['goalMinor'] as num?)?.toInt() ?? 0;
    final count = VesselCount.inDoc(data, 0).count;
    return ActiveSessionInfo(
      active: data['active'] == true,
      bandId: bandId,
      sessionId: sessionId,
      startedAtMs: (data['startedAtMs'] as num?)?.toInt() ?? 0,
      currency: data['currency'] as String? ?? 'usd',
      goalMinor: goalMinor,
      capacityMinor: count.sizeMinor,
      bankedMinor: count.bankedMinor,
      bankedJars: count.bankedJars,
      goalUpdatedAtMs: (data['goalUpdatedAtMs'] as num?)?.toInt() ?? 0,
      leaderDeviceId: data['leaderDeviceId'] as String? ?? '',
      leaderLeaseUntilMs: (data['leaderLeaseUntilMs'] as num?)?.toInt() ?? 0,
      endedAtMs: (data['endedAtMs'] as num?)?.toInt(),
    );
  }
}

/// The size of a vessel for the goal of a set. [storedMinor] is the size the set
/// has in the account, null in a set of a very old app.
typedef SizeInSet = int Function(int goalMinor, int? storedMinor);

/// The transport half of a live session: where tips come from, where the
/// crash snapshot and the finished set are persisted, and — for cloud
/// accounts — how this device coordinates with the account's other devices.
/// One coordinator per session: the controller creates it at start/resume/
/// join and it dies with the session. The controller keeps everything the
/// stage watches (LiveState, attribution, confetti, lock, error wording);
/// the coordinator keeps everything that touches a backing store or another
/// device.
abstract interface class SessionCoordinator {
  /// What [LiveState.relay] should start out as, read before [start]: null
  /// when the session runs without a push feed (the stage shows no second
  /// pill then).
  RelayHealth? get relayHealthSeed;

  /// Whether this session's tip feed is a DURABLE collection that redelivers
  /// every tip of the session on each attach — the cloud tips subcollection.
  /// The controller then derives celebration from the device-local presented
  /// watermark (#71): an at-least-once replay must not re-celebrate money
  /// this device already showed, and a mid-set joiner's backfill must render
  /// without a confetti storm. Local feeds are consume-once (pendingTips
  /// delivery is deletion; the Stripe poll cursors forward), so every
  /// arrival is genuinely new there and the watermark stays out of the way.
  bool get replaysTips;

  /// Brings the transports up for [session]: persists the recovery snapshot,
  /// primes/attaches the tip feeds, and starts delivering [SessionEvents].
  /// Transport failures are reported through the events (the session still
  /// starts, unhealthy) — only COORDINATION refusals throw:
  /// [SessionAlreadyActiveException] and [SessionSupersededException].
  Future<void> start(
    LiveSession session, {
    String? resumeCursor,
    SessionStartMode mode = SessionStartMode.fresh,
  });

  /// The controller ingested [fresh] into [session] — the cue to persist the
  /// crash snapshot (and, on cloud, publish the tips to the other devices).
  void onTipsIngested(LiveSession session, List<Tip> fresh);

  /// The goal changed on THIS device — persist it (and, on cloud, tell the
  /// other devices).
  void onGoalEdited(LiveSession session);

  /// The vessel capacity changed on THIS device (a stage-look edit mid-set)
  /// — persist it (and, on cloud, tell the other devices). The
  /// [onGoalEdited] mold.
  void onCapacityEdited(LiveSession session);

  /// Gives the running set the size of the vessel on this stage, which [sizeFor]
  /// knows. It is asked when the size is sent, because goal and vessel
  /// can change until then. The size comes back through
  /// [SessionEvents.onRemoteCapacity].
  void matchCapacity(SizeInSet sizeFor);

  /// The request state (open flag / song statuses) changed on THIS device —
  /// persist it (and, on cloud, tell the other devices). The [onGoalEdited]
  /// mold, reading both values off [session].
  void onRequestsEdited(LiveSession session);

  /// The artist verified [tip] here ([session] already holds the replaced
  /// copy) — persist the snapshot and, on cloud, rewrite the tip's doc so
  /// every device's listener sees the flip.
  void onTipVerified(LiveSession session, Tip tip);

  /// Whether THIS device is the one that publishes jar request state (the
  /// open window + live queue) to the relay. Local sessions always do;
  /// cloud sessions publish from the LEADER only — a follower's flips ride
  /// `live/current` and the leader republishes, so the fan page has exactly
  /// one voice per session.
  bool get publishesRequests;

  /// Whether it also publishes the queue after a tip. A leader that was away and
  /// has lost the lead does not: the new one does, and this one may have missed
  /// tips. Presses still go out from it, its own and those of other devices.
  bool get passesOnTips;

  /// Whether the SERVER computes the fan-page queue totals for this session
  /// (#71 Phase 3). On a cloud session the jar is routed — the claim installs
  /// ownerUid+bandId on every attach — and each accepted request tip bumps
  /// requestsLive.songs inside the tip POST's own transaction; the publisher's
  /// queue then has to name its set, and the server takes only the verdicts
  /// from it. Local sessions keep publishing the whole
  /// queue: their tips flow through pendingTips, which the server never
  /// aggregates — the leader's mirror IS the fan page's only source.
  bool get serverComputesRequestTotals;

  /// Ends the session: tears the transports down, archives [session]
  /// (endedAt already set), and clears the crash snapshot. The coordinator
  /// is spent afterwards; [dispose] becomes a no-op.
  ///
  /// [durable] is for the two callers that destroy the account's write queue
  /// the moment this returns — the venue end-of-stint and the revocation
  /// guard both sign out and DELETE the account's `FirebaseApp` (and a venue
  /// device runs with persistence off, so it has no on-disk queue to replay
  /// from at all). They need the archive to have LANDED, not merely to have
  /// been issued: a durable stop waits for it, and throws
  /// [ArchiveNotCommittedException] when it cannot get it there. It also does
  /// NOT clear the crash snapshot then — an uncommitted set is not a finished
  /// one.
  ///
  /// A normal stop leaves it false: the stage must not wait on the network to
  /// end a set, and on a device with persistence the queued mutation really
  /// is durable — it replays at the next launch.
  ///
  /// A sign-out can come right after a normal stop. Then this is called a
  /// second time, with [durable], once the first call has ended.
  Future<void> stop(LiveSession session, {bool durable = false});

  /// Completes during a [stop], as soon as it is known whether that has ended
  /// the set, for the account's other devices too. False when the account could
  /// not be reached or refused: then the set may go on elsewhere. Not at all
  /// when the [stop] fails before that.
  Future<bool> get endReached;

  /// Whether another device was in the set when this one last heard of it. It
  /// goes on there if this device cannot end it any more.
  bool get othersThere;

  /// Redials push feeds immediately (the app returned to the foreground).
  void reconnectNow();

  /// Tears the transports down without archiving — the abandon path
  /// (controller teardown, remote-ended). Idempotent.
  Future<void> dispose();
}

/// The ids of the tips in all of [sets] but [except]. A tip counts in one set.
Set<String> tipsOfOtherSets(Iterable<LiveSession> sets, String except) => {
      for (final set in sets)
        if (set.id != except)
          for (final tip in set.tips) tip.id,
    };

/// Exactly today's single-device behavior: the Stripe poll timer, the relay
/// TipChannel, the crash snapshot on every ingest, and the local history
/// archive on stop. No other device exists as far as this coordinator is
/// concerned, so [SessionEvents.onRemoteGoal]/[onRemoteEnded] never fire.
class LocalSessionCoordinator implements SessionCoordinator {
  LocalSessionCoordinator({
    required String accountId,
    required AccountDataRepository repository,
    required TipSource source,
    required TipChannel? relay,
    required int pollIntervalSec,
    required SessionEvents events,
    OneTab Function(String name) openTab = oneTab,
  })  : _accountId = accountId,
        _openTab = openTab,
        _repo = repository,
        _source = source,
        _relays = [?relay],
        _pollIntervalSec = pollIntervalSec,
        _events = events;

  final String _accountId;
  final AccountDataRepository _repo;
  final TipSource _source;

  /// The last one is that of the band's page now. The ones before it belong to
  /// pages it had earlier in this set: a tip can still come through them.
  final List<TipChannel> _relays;
  final int _pollIntervalSec;
  final SessionEvents _events;

  /// Playing the set, among the tabs of this browser. Another one asks before it
  /// discards the set.
  final OneTab Function(String name) _openTab;
  OneTab? _tab;

  Timer? _timer;
  final _relayTipsSubs = <StreamSubscription<Tip>>[];
  StreamSubscription<RelayHealth>? _relayStatusSub;
  bool _polling = false;
  int _skipTicks = 0;
  bool _disposed = false;
  bool _stopped = false;
  String _sessionId = '';

  @override
  RelayHealth? get relayHealthSeed =>
      _relays.isEmpty ? null : RelayHealth.connecting;

  // Consume-once feeds: the relay queue deletes on delivery, the poll only
  // moves forward — nothing here replays a tip this device already showed.
  @override
  bool get replaysTips => false;

  @override
  Future<void> start(
    LiveSession session, {
    String? resumeCursor,
    SessionStartMode mode = SessionStartMode.fresh,
  }) async {
    _sessionId = session.id;
    _tab = _openTab(session.id)..take();
    await _repo.saveActiveSession(_accountId, session, resumeCursor);

    _relays.forEach(_listenTo);

    try {
      await _source.prime(session.startedAt,
          resumeCursor: resumeCursor,
          backfill: mode == SessionStartMode.resume);
      _events.onPollOk();
    } catch (e) {
      _events.onPollError(e);
    }

    final seconds = _pollIntervalSec.clamp(2, 60);
    _timer = Timer.periodic(Duration(seconds: seconds), (_) => _tick());
    unawaited(_tick());
  }

  /// The band has a new tip page, whose feed is [relay]. A tip that comes twice
  /// counts once.
  void addRelay(TipChannel relay) {
    if (_disposed) {
      unawaited(relay.dispose());
      return;
    }
    _relays.add(relay);
    _listenTo(relay);
  }

  void _listenTo(TipChannel relay) {
    // Subscribe BEFORE start(): broadcast streams don't replay, and the
    // first status transition arrives as soon as the socket opens.
    _relayTipsSubs.add(relay.tips.listen((tip) => _events.onTips([tip])));
    // An old page is on its way out: its end is no fault of the set.
    _relayStatusSub?.cancel();
    _relayStatusSub = relay.status.listen(_events.onRelayHealth);
    relay.start();
  }

  Future<void> _tick() async {
    if (_polling || _disposed) return;
    if (_skipTicks > 0) {
      _skipTicks--;
      return;
    }
    _polling = true;
    try {
      final fresh = await _source.pollNew();
      if (_disposed) return;
      _events.onPollOk();
      // First, so that the snapshot written with the tips has the position
      // after them.
      _source.accept();
      if (fresh.isEmpty) return;
      // A poll reaches back a minute before the set, into the one before it.
      final others = tipsOfOtherSets(
          _repo.readSessionHistory(_accountId), _sessionId);
      _events.onTips([
        for (final tip in fresh)
          if (!others.contains(tip.id)) tip,
      ]);
    } catch (e) {
      if (e is StripeApiException && e.isRateLimited) _skipTicks = 3;
      if (!_disposed) _events.onPollError(e);
    } finally {
      _polling = false;
    }
  }

  @override
  void onTipsIngested(LiveSession session, List<Tip> fresh) {
    unawaited(_repo.saveActiveSession(_accountId, session, _source.cursor));
  }

  @override
  void onGoalEdited(LiveSession session) {
    unawaited(_repo.saveActiveSession(_accountId, session, _source.cursor));
  }

  @override
  void onCapacityEdited(LiveSession session) {
    unawaited(_repo.saveActiveSession(_accountId, session, _source.cursor));
  }

  @override
  void matchCapacity(SizeInSet sizeFor) {}

  // Request state and verified flips live inside the session object itself;
  // with no other device to tell, persisting the crash snapshot is the whole
  // job here.
  @override
  void onRequestsEdited(LiveSession session) {
    unawaited(_repo.saveActiveSession(_accountId, session, _source.cursor));
  }

  @override
  void onTipVerified(LiveSession session, Tip tip) {
    unawaited(_repo.saveActiveSession(_accountId, session, _source.cursor));
  }

  @override
  bool get publishesRequests => true;

  @override
  bool get passesOnTips => true;

  @override
  bool get serverComputesRequestTotals => false;

  // [durable] is a no-op here: prefs are the store, the write is awaited, and
  // there is no queue between this device and it.
  @override
  Future<bool> get endReached => Future.value(_stopped);

  @override
  bool get othersThere => false;

  @override
  Future<void> stop(LiveSession session, {bool durable = false}) async {
    if (_stopped) return; // saved by the first stop
    _stopped = true;
    _teardown();
    await _repo.appendSessionToHistory(_accountId, session);
    await _repo.clearActiveSession(_accountId);
  }

  @override
  void reconnectNow() {
    for (final relay in _relays) {
      relay.reconnectNow();
    }
  }

  @override
  Future<void> dispose() async => _teardown();

  void _teardown() {
    if (_disposed) return;
    _disposed = true;
    _tab?.release();
    _timer?.cancel();
    _timer = null;
    for (final sub in _relayTipsSubs) {
      sub.cancel();
    }
    _relayStatusSub?.cancel();
    _relayStatusSub = null;
    _source.dispose();
    for (final relay in _relays) {
      unawaited(relay.dispose());
    }
    _polling = false;
    _skipTicks = 0;
  }
}
