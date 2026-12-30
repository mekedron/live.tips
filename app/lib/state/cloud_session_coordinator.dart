import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/one_tab.dart';
import '../data/firebase/firestore_redialer.dart';
import '../data/firebase/transact.dart';
import '../data/relay/jar_claimer.dart';
import '../data/repository/account_data_repository.dart';
import '../data/stripe/stripe_client.dart';
import '../data/stripe/stripe_hook_api.dart';
import '../data/tip_channel.dart';
import '../data/tip_source.dart';
import '../domain/live_session.dart';
import '../domain/stopped_set.dart';
import '../domain/tip.dart';
import '../domain/vessel_count.dart';
import 'session_coordinator.dart';
import 'set_settler.dart';

/// A signed-in account's session, coordinated across devices through
/// Firestore.
///
/// The shape:
///
/// * `users/{uid}/live/current` — the coordination doc. Fixed path, so one
///   active session per ACCOUNT is structural: two "Go live" taps contend on
///   the same doc and the transaction lets exactly one through. It carries
///   the session's identity, the goal, and the leader lease.
/// * `users/{uid}/bands/{bandId}/sessions/{sessionId}/tips/{tipId}` — the
///   live tips, doc id = tip id (Stripe/relay ids are stable), so any number
///   of writers stay idempotent. They are also the night's SAFETY NET: a set
///   whose finalize never landed is rebuilt from them by the history mirror
///   ([FirestoreRepository.readSessionHistory]), so the money survives a stop
///   that could not write.
/// * `…/sessions/{sessionId}` — written as a skeleton at start and finalized
///   with the full [LiveSession.toJson] on stop. The finalized doc IS the
///   archive entry the history mirror reads — stop must NOT also append via
///   the repository, or the night would be archived twice.
///
/// One device — the leader — runs the Stripe poll. While the server holds the
/// band's key, or there is no webhook, it writes its fresh tips to the tips
/// subcollection; for a band whose key is on the artist's devices it shows
/// them and hands them to the server, the one writer of card tips there. Fan-page (relay) tips do NOT pass through the
/// leader at all (#71): the SERVER writes them straight into the same
/// subcollection, so no client runs a relay channel and no queue needs a
/// reader — a dead leader can no longer strand fan money. EVERY device (the
/// leader included) ingests from the subcollection listener only: one code
/// path, identical ordering everywhere. The leader's own tips come back
/// through Firestore's latency-compensated local echo, so nothing is
/// delayed, and dedupe by tip id makes the echo safe.
///
/// The one relay call left is the CLAIM ([JarClaimer]): it installs the
/// jar's route (`ownerUid` + `bandId`) — what makes the server write direct
/// in the first place — and keeps this uid in the jar's `readerUids`. Every
/// device claims at attach; the call is idempotent and shared-uid, so the
/// duplication costs a round trip, not correctness.
///
/// The lease: the leader stamps `leaderLeaseUntilMs = now + 45s` on every
/// poll tick. ANY follower that watches the lease go stale by more than two
/// minutes may take leadership over (transaction again) — leading is serving
/// the session (the Stripe poll, the request-queue publish, the finalize,
/// the lease itself), and the Stripe key gates only the poller: a key-less
/// usurper polls [NullTipSource], exactly like the key-less device that
/// STARTS a session does. A zombie leader returning from a long sleep keeps
/// polling harmlessly: its tip writes are idempotent and its stop still
/// flips the same doc.
///
/// Without internet: "Go live" opens the stage all the same and claims the doc
/// when the server answers. Every write to the doc is a transaction that first
/// checks that the doc still names this set ([_write]), so nothing of this
/// device can land in another set later. A stop leaves a [StoppedSet] behind,
/// which [SetSettler] finishes. And when the connection is back, the leader
/// has the server put the tips of the meantime into the set ([_settle]).
class CloudSessionCoordinator implements SessionCoordinator {
  CloudSessionCoordinator({
    required FirebaseFirestore db,
    required String uid,
    required String bandId,
    required String deviceId,
    required AccountDataRepository repository,
    required TipSource source,
    required JarClaimer? claimer,
    required int pollIntervalSec,
    required SessionEvents events,
    required SetSettler settler,
    FirestoreRedialer? redialer,
    Future<int> Function(List<StripeTipReport> tips)? handOver,
    OneTab Function(String name) openTab = oneTab,
  })  : _db = db,
        _handOver = handOver,
        _openTab = openTab,
        _settler = settler,
        _redialer = redialer,
        _uid = uid,
        _bandId = bandId,
        _deviceId = deviceId,
        _repo = repository,
        _source = source,
        _claimer = claimer,
        _pollIntervalSec = pollIntervalSec,
        _events = events;

  /// How long a leader's claim stays presumed-alive past its last heartbeat.
  static const leaseMs = 45 * 1000;

  /// How long past the lease a leader must stay silent before a follower may
  /// conclude it is gone — generous, because a suspended app that wakes up
  /// mid-set should find its leadership where it left it.
  static const staleMs = 2 * 60 * 1000;

  /// Is a session with this lease still presumed alive?
  ///
  /// THE one definition of liveness, because `active: true` alone is a lie a
  /// crashed tab leaves behind: only a clean stop clears the flag, so a closed
  /// laptop keeps the account "live" forever. The lease is what actually
  /// decays. [_claim] takes a stale-leased session over; every guard that
  /// refuses an action because "a session is running" MUST agree with it, or a
  /// dead session locks the account out of adding and removing profiles.
  static bool leaseAlive(int leaderLeaseUntilMs, {int? nowMs}) {
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return leaderLeaseUntilMs > now - staleMs;
  }

  /// Until when each device but [deviceId] counts as being in the running set of
  /// [live], the data of `live/current`: the one that leads it, and those that
  /// have joined it. A device whose time grows is still there.
  static Map<String, int> othersIn(Map<String, dynamic> live, String deviceId) {
    final others = <String, int>{};
    void add(Object? device, Object? until) {
      if (device is! String || device == deviceId || until is! num) return;
      final ms = until.toInt();
      if (leaseAlive(ms) && ms > (others[device] ?? 0)) others[device] = ms;
    }

    (live[_watchers] as Map? ?? const {}).forEach(add);
    add(live['leaderDeviceId'], live['leaderLeaseUntilMs']);
    return others;
  }

  /// What takes [deviceId] out of the running set of [live], which goes on. When
  /// it leads the set, the device that was there last becomes the leader.
  /// Otherwise nobody could end the set before the lease is stale.
  static Map<String, dynamic> letGo(
      Map<String, dynamic> live, String deviceId) {
    final watchers = live[_watchers] as Map? ?? const {};
    final others = othersIn(live, deviceId).entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return {
      if (watchers.containsKey(deviceId))
        '$_watchers.$deviceId': FieldValue.delete(),
      if (live['leaderDeviceId'] == deviceId && others.isNotEmpty) ...{
        'leaderDeviceId': others.last.key,
        'leaderLeaseUntilMs': others.last.value,
      },
    };
  }

  /// What brings [deviceId] back into the running set of [live] after [letGo].
  /// It leads the set again if the device that got the lead then has not shown
  /// up since: its time is still the one it had as one that only joined.
  static Map<String, dynamic> comeBack(
      Map<String, dynamic> live, String deviceId) {
    final until = DateTime.now().millisecondsSinceEpoch + leaseMs;
    final leader = live['leaderDeviceId'];
    final joined = (live[_watchers] as Map?)?[leader];
    return leader == deviceId ||
            joined != null && joined == live['leaderLeaseUntilMs']
        ? {'leaderDeviceId': deviceId, 'leaderLeaseUntilMs': until}
        : {'$_watchers.$deviceId': until};
  }

  /// In `live/current`: the set was not stopped but discarded.
  static const discardedField = 'discarded';

  /// Until when each device that only joined the set counts as being there. It
  /// is renewed like the lease of the leader, and nothing else depends on it.
  static const _watchers = 'watchers';

  final FirebaseFirestore _db;
  final String _uid;
  final String _bandId;
  final String _deviceId;
  final AccountDataRepository _repo;
  final TipSource _source;
  final JarClaimer? _claimer;
  final int _pollIntervalSec;
  final SessionEvents _events;
  final SetSettler _settler;
  final FirestoreRedialer? _redialer;

  /// Gives polled tips to the server, for a band whose key is on the artist's
  /// devices: there the server is the only one to write card tips. Returns how
  /// many it wants to be sent again. Null for every other band, whose leader
  /// writes the tips itself.
  final Future<int> Function(List<StripeTipReport> tips)? _handOver;

  /// Leading the set, among the tabs of this browser.
  final OneTab Function(String name) _openTab;
  OneTab? _lead;

  String _sessionId = '';
  bool _isLeader = false;

  /// The account knows this set: the claim went through, or we joined.
  bool _claimed = false;

  /// The connection to the account is gone. The stage says so until it is back.
  bool _lost = false;

  /// Whether the doc listener has yet seen the session THIS device is running.
  /// Until it has, a doc naming another session is the pre-transaction doc
  /// echoing back, not news that our night ended — see [_onLiveDoc].
  bool _sawOwnSession = false;
  bool _disposed = false;
  bool _stopping = false;
  final _endReached = Completer<bool>();
  bool _takingOver = false;
  bool _polling = false;
  int _skipTicks = 0;
  int _lastLeaseUntilMs = 0;
  LiveSession? _session;

  Timer? _timer;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _docSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _tipsSub;

  static int get _nowMs => DateTime.now().millisecondsSinceEpoch;

  DocumentReference<Map<String, dynamic>> get _liveDoc =>
      _db.doc('users/$_uid/live/current');
  DocumentReference<Map<String, dynamic>> get _sessionDoc =>
      _db.doc('users/$_uid/bands/$_bandId/sessions/$_sessionId');
  CollectionReference<Map<String, dynamic>> get _tipsCol =>
      _sessionDoc.collection('tips');

  // Retired for cloud sessions (#71): no device runs a relay channel, so
  // there is no client-side fan feed for a second pill to be honest about.
  // Feed health lives in the MAIN pill — the leader's Stripe poll, and the
  // tips-subcollection listener's flow on followers (see [_onTipsSnapshot]).
  @override
  RelayHealth? get relayHealthSeed => null;

  // The tips subcollection is durable and redelivers the whole session on
  // every attach — the controller must gate celebration on the device-local
  // presented watermark, not on arrival.
  @override
  bool get replaysTips => true;

  @override
  Future<void> start(
    LiveSession session, {
    String? resumeCursor,
    SessionStartMode mode = SessionStartMode.fresh,
  }) async {
    _session = session;
    _sessionId = session.id;
    _lead = _openTab(session.id);
    _sawOwnSession = false;
    _claimed = false;
    // The app was closed during a stop, see [stop].
    final stoppedHere = session.endedAt != null;
    session.endedAt = null;

    // The band's other sets are known by the time a tip of theirs comes along.
    _repo.readSessionHistory(_bandId);

    // What the device kept for "Resume session" until now.
    final kept = _repo.readActiveSession(_bandId);
    final keptCursor = _repo.readActiveCursor(_bandId);

    // The crash snapshot works exactly like the local profile's: this
    // device's in-flight copy of the set, safe across a crash or restart.
    // Before the claim, which can take a while without internet.
    await _repo.saveActiveSession(_bandId, session, resumeCursor);

    if (mode == SessionStartMode.join) {
      // Without waiting for the account. When that names this device as the
      // leader, it leads again as soon as it has heard so ([_maybeTakeOver]).
      _isLeader = false;
      _claimed = true;
    } else {
      final waited = Stopwatch()..start();
      await _settler.run().timeout(_olderSetsPatience, onTimeout: () {});
      if (_disposed) return;
      try {
        final claim =
            await _claim(session, mode, kTransactionPatience - waited.elapsed);
        if (_disposed) return;
        if (claim is _Refused) {
          if (mode == SessionStartMode.resume && claim.newer) {
            await _giveUp(session, claim.startedAtMs, seen: claim.seen);
          } else {
            await _restore(kept, keptCursor);
          }
          throw SessionAlreadyActiveException(claim.bandId);
        }
        if (claim is _Superseded) {
          await _giveUp(session, claim.endedAtMs, seen: claim.seen);
          throw SessionSupersededException(
              elsewhere: claim.elsewhere && !stoppedHere);
        }
        _claimed = true;
      } catch (e) {
        if (_disposed) return;
        if (!isConnectionTrouble(e)) {
          if (e is! SessionAlreadyActiveException &&
              e is! SessionSupersededException) {
            await _restore(kept, keptCursor);
          }
          rethrow;
        }
        debugPrint('cloud session: started without the account: '
            '${e.runtimeType}');
        _markLost();
      }
    }

    // Claim the jar (route install + readerUids) — every device, every
    // mode, fire-and-forget: the session must not wait on the relay, and a
    // claim that never lands only delays an OLD jar's route backfill (its
    // tips keep flowing into pendingTips with today's semantics until a
    // later claim converts it). Already-routed jars flow server-direct
    // regardless of what this call does.
    _claimer?.start();

    _listen();

    if (!_claimed) {
      _timer = Timer.periodic(_every,
          (_) => _claimAgain(session, mode, resumeCursor: resumeCursor));
    } else if (_isLeader) {
      await _startLeading(session,
          resumeCursor: resumeCursor,
          backfill: mode == SessionStartMode.resume);
      unawaited(_settle());
    } else {
      _startFollowing();
    }
  }

  /// Listens to the tips and to the set, as far as nobody does.
  ///
  /// Firestore ends a listener for good when the server refuses it, also when
  /// that lasts only for a moment. So this is called again after each transaction
  /// on the set that went through: the account lets this device in. While it does
  /// not, nobody listens anew.
  void _listen() {
    if (_disposed) return;
    // Every device ingests from the tips listener — the leader's own polls
    // come back through it too (latency-compensated, so not delayed).
    _tipsSub ??= _tipsCol
        .orderBy('createdAt')
        .snapshots()
        .listen(_onTipsSnapshot, onError: (Object e) {
      unawaited(_tipsSub?.cancel());
      _tipsSub = null;
      _refused(e);
    });
    if (_docSub != null) return;
    // The first answer comes from the cache and says nothing.
    _heardServer = false;
    // With the metadata, Firestore also says when it answers from the cache
    // because the connection is gone, and when it is back.
    _docSub = _liveDoc.snapshots(includeMetadataChanges: true).listen((snap) {
      onSource(fromCache: snap.metadata.isFromCache);
      _onLiveDoc(snap);
    }, onError: (Object e) {
      unawaited(_docSub?.cancel());
      _docSub = null;
      _refused(e);
    });
  }

  void _refused(Object error) {
    debugPrint('cloud session: listener ended: ${error.runtimeType}');
    // A device that only joined writes seldom. The leader does with every tick.
    _presentUntilMs = 0;
  }

  Duration get _every => Duration(seconds: _pollIntervalSec.clamp(2, 60));

  /// Out of the five seconds a start may take, what older sets get.
  static const _olderSetsPatience = Duration(seconds: 3);

  static final _noConnection = TimeoutException('no connection to live.tips');

  /// Followers keep an eye on the lease even when the doc goes quiet — a dead
  /// leader stops writing, so staleness needs its own clock.
  void _startFollowing() {
    _timer?.cancel();
    _sayPresent();
    _timer = Timer.periodic(_every, (_) {
      _sayPresent();
      unawaited(_write());
      _maybeTakeOver();
    });
  }

  int _presentUntilMs = 0;

  /// So that discarding the set on another device does not end it here.
  void _sayPresent() {
    if (_presentUntilMs > _nowMs) return;
    _presentUntilMs = _nowMs + leaseMs;
    _send({'$_watchers.$_deviceId': _presentUntilMs});
  }

  Future<void> _restore(LiveSession? kept, String? cursor) async {
    await _repo.clearActiveSession(_bandId);
    if (kept != null) await _repo.saveActiveSession(_bandId, kept, cursor);
  }

  /// The set is over, and not by a stop here: at [endedAtMs], or now. Without a
  /// tip, a set the account has never [seen] leaves nothing behind.
  Future<void> _giveUp(LiveSession session, int? endedAtMs,
      {required bool seen}) async {
    final ended = endSession(
        session,
        endedAtMs == null || endedAtMs <= 0
            ? DateTime.now()
            : DateTime.fromMillisecondsSinceEpoch(endedAtMs));
    final keep =
        seen || ended.tips.isNotEmpty || await _fanPaidDuring(ended);
    // A sign-out may have emptied this device meanwhile.
    if (keep && _settler.signedIn(_uid)) {
      await _settler.add(StoppedSet(
        uid: _uid,
        bandId: _bandId,
        session: ended,
        led: false,
        serverKeepsCards: _handOver != null,
        links: _source.links,
      ));
    }
    await _repo.clearActiveSession(_bandId);
  }

  /// Whether the server keeps a tip that was paid during [set] and is in no set.
  Future<bool> _fanPaidDuring(LiveSession set) async {
    try {
      final found = await _db
          .collection('users/$_uid/bands/$_bandId/relayTips')
          .where(unassignedField,
              isGreaterThanOrEqualTo: set.startedAt.millisecondsSinceEpoch,
              isLessThanOrEqualTo: set.endedAt!.millisecondsSinceEpoch)
          .limit(1)
          .get(const GetOptions(source: Source.server))
          .timeout(kTransactionPatience);
      return found.docs.isNotEmpty;
    } catch (e) {
      debugPrint('cloud session: general list not read: ${e.runtimeType}');
      return false;
    }
  }

  /// The start/resume transaction on `live/current`: exactly one device gets
  /// to install (or reclaim) a session; everyone else learns why not. The
  /// answer is a value: an exception does not come out of a transaction as
  /// itself on the web.
  ///
  /// Installs the set's own doc in the same step, as a skeleton that the stop
  /// fills in. So a set without a doc is one the account never heard of.
  Future<_Claim> _claim(
      LiveSession session, SessionStartMode mode, Duration patience) async {
    final claim = await transact<_Claim>(_db, [_liveDoc, _sessionDoc],
        (tx, docs) {
      final data = docs[0].data();
      final seen = docs[1].exists;
      final now = _nowMs;
      final active = data?['active'] == true;
      final docSessionId = data?['sessionId'] as String?;
      final ours = docSessionId == session.id;
      final discarded = data != null && data[discardedField] == true;
      final leaseUntil = (data?['leaderLeaseUntilMs'] as num?)?.toInt() ?? 0;
      final leaseFresh = leaseAlive(leaseUntil, nowMs: now);
      final startedAtMs = (data?['startedAtMs'] as num?)?.toInt() ?? 0;
      final newer =
          !ours && startedAtMs > session.startedAt.millisecondsSinceEpoch;
      final skeleton = {...session.toJson(), 'updatedAtMs': now};

      if (active && ours) {
        if (!seen) tx.set(_sessionDoc, skeleton);
        // Resuming the account's still-running session. Reclaim leadership
        // when the lease is ours or stale; otherwise re-attach as follower
        // under whoever leads now.
        if (data?['leaderDeviceId'] == _deviceId || !leaseFresh) {
          tx.update(_liveDoc, {
            'leaderDeviceId': _deviceId,
            'leaderLeaseUntilMs': now + leaseMs,
          });
          return const _Won(leads: true);
        }
        return const _Won(leads: false);
      }

      if (active &&
          leaseFresh &&
          !(data?['leaderDeviceId'] == _deviceId &&
              _settler.stoppedHere(_uid, docSessionId ?? '') &&
              !(_settler.discards(_uid, docSessionId ?? '') &&
                  othersIn(data!, _deviceId).isNotEmpty))) {
        // Someone else's session, alive and led — the UI shows the Join
        // banner instead. One that was stopped on this device is not: only
        // the account has not heard of it. The device id cannot tell the two
        // apart, because the tabs of a browser share it.
        return _Refused(
          bandId: data?['bandId'] as String? ?? _bandId,
          sessionId: docSessionId ?? '',
          startedAtMs: startedAtMs,
          newer: newer,
          seen: seen,
        );
      }

      if (mode == SessionStartMode.resume && (seen || ours || newer)) {
        // Our snapshot's session is no longer the account's active one —
        // stopped (and archived) elsewhere while this device was away.
        return _Superseded(
          endedAtMs: ours
              // Nothing is cut off: its tips are listed one by one.
              ? (discarded ? null : (data?['endedAtMs'] as num?)?.toInt())
              : newer
                  ? startedAtMs
                  : null,
          seen: seen,
          elsewhere: data != null,
        );
      }

      // Fresh start, a start the account has not heard of yet, or a takeover
      // of a doc whose lease went stale long ago (an abandoned session; its
      // device reconciles at its next resume and finds itself superseded).
      tx.set(_liveDoc, {
        'active': true,
        'bandId': _bandId,
        'sessionId': session.id,
        'startedAtMs': session.startedAt.millisecondsSinceEpoch,
        'currency': session.currency,
        'goalMinor': session.goalMinor,
        'goalUpdatedAtMs': now,
        'capacityMinor': session.capacityMinor,
        'capacityUpdatedAtMs': now,
        ...session.vesselCount.toDoc(),
        'requests': _requestsField(session, now),
        'leaderDeviceId': _deviceId,
        'leaderLeaseUntilMs': now + leaseMs,
      });
      tx.set(_sessionDoc, skeleton);
      return const _Won(leads: true);
    }, patience: patience, attempts: 5, wanted: () => !_disposed);
    if (claim is _Won) {
      _isLeader = claim.leads;
      _renewedAtMs = _nowMs;
    }
    return claim;
  }

  bool _claiming = false;

  /// The set runs here and the account does not know it yet.
  Future<void> _claimAgain(LiveSession session, SessionStartMode mode,
      {String? resumeCursor}) async {
    if (_claiming || _claimed || _disposed) return;
    _claiming = true;
    try {
      await _settler.run().timeout(kTransactionPatience, onTimeout: () {});
      if (_disposed) return;
      final claim = await _claim(session, mode, kTransactionPatience);
      if (_disposed) return;
      switch (claim) {
        // A set that was stopped or discarded here, and waits for a sign of life
        // from the device that led it. This one goes on until that is known: it
        // is refused when the other one plays on, and otherwise its turn comes.
        case _Refused(:final sessionId)
            when _settler.stoppedHere(_uid, sessionId):
          return;
        case _Refused(:final startedAtMs, :final newer, :final seen):
          _teardown();
          await _giveUp(session, startedAtMs, seen: seen);
          // An older set that still runs did not end one that the account has
          // never seen.
          newer || seen
              ? _events.onRemoteEnded()
              : _events.onRefused(playsOn: true);
        case _Superseded(:final endedAtMs, :final seen, :final elsewhere):
          _teardown();
          await _giveUp(session, endedAtMs, seen: seen);
          elsewhere
              ? _events.onRemoteEnded()
              : _events.onRefused(playsOn: false);
        case _Won(:final leads):
          _claimed = true;
          _listen();
          _markBack();
          if (!leads) return _startFollowing();
          // From the start of the set, or tips paid before a set that began
          // without internet would count in it.
          await _startLeading(session,
              resumeCursor: resumeCursor, backfill: true);
          if (_disposed) return;
          // The fan page has not heard of this set either.
          _events.onLeadershipTaken();
          unawaited(_settle());
      }
    } on TransactionAbandoned {
      return;
    } catch (e) {
      if (_disposed || isConnectionTrouble(e)) return;
      debugPrint('cloud session: claim refused: ${e.runtimeType}');
      _teardown();
      await _repo.clearActiveSession(_bandId);
      _events.onRefused(playsOn: false);
    } finally {
      _claiming = false;
    }
  }

  /// Brings the leader transports up: the Stripe poll and the heartbeat
  /// that rides on it. Fan-page tips are the server's to deliver (#71) —
  /// no relay channel comes up here, for the leader or anyone else.
  Future<void> _startLeading(
    LiveSession session, {
    String? resumeCursor,
    required bool backfill,
  }) async {
    _timer?.cancel();
    _lead?.take();
    try {
      await _source.prime(session.startedAt,
          resumeCursor: resumeCursor, backfill: backfill);
      _pollOk();
    } catch (e) {
      _pollFailed(e);
    }
    if (_disposed) return;
    _timer = Timer.periodic(_every, (_) => _tick());
    unawaited(_tick());
  }

  /// The last word of the Stripe poll. A lost connection to the account goes
  /// before it: with Stripe alone, fan-page tips do not arrive.
  bool _stripeOk = true;

  void _pollOk() {
    _stripeOk = true;
    if (!_disposed && !_lost) _events.onPollOk();
  }

  void _pollFailed(Object error) {
    _stripeOk = false;
    if (!_disposed && !_lost) _events.onPollError(error);
  }

  // --- The connection to the account ---

  bool _heardServer = false;
  bool _fromCache = false;
  int _missedRenewals = 0;

  /// How many lease renewals in a row fail before the connection counts as
  /// lost. Firestore's own word can take longer: on the web a connection that
  /// is cut without the browser noticing was reported after 36 s, one that only
  /// went silent not within a minute.
  static const _missesUntilLost = 2;

  /// Whether the last look at `live/current` came from the server. The first
  /// one after a start comes from the cache and says nothing.
  @visibleForTesting
  void onSource({required bool fromCache}) {
    if (_disposed) return;
    final wasFromCache = _fromCache;
    _fromCache = fromCache && _heardServer;
    if (!fromCache) {
      _heardServer = true;
      // Only a renewal that goes through ends an outage of renewals, so it is
      // tried at once. A redial makes Firestore answer from the cache and then
      // from the server, whether it mended anything or not.
      if (_isLeader && _missedRenewals >= _missesUntilLost) {
        _leaseDue = true;
        if (wasFromCache) unawaited(_write());
        return;
      }
      _markBack();
    } else if (_heardServer) {
      _markLost();
    }
  }

  void _markLost() {
    if (_lost || _disposed) return;
    _lost = true;
    void warn() => _events.onPollError(_noConnection);
    final redialer = _redialer;
    redialer == null ? warn() : redialer.lost(warn);
  }

  /// A write that went through is not enough while Firestore still answers from
  /// the cache: it can listen again half a minute later, and no tip arrives here
  /// until then.
  void _markBack() {
    if (_fromCache || !_lost || !_claimed || _disposed) return;
    _lost = false;
    _redialer?.back();
    _missedRenewals = 0;
    _settleDue = true;
    if (!_isLeader || _stripeOk) _events.onPollOk();
    unawaited(_write());
  }

  // --- Writes to live/current ---

  /// Fields that are not in the doc yet, and those just being written. The size
  /// can be a function of the goal, see [matchCapacity].
  Map<String, dynamic> _unsent = {};
  Map<String, dynamic> _sending = {};
  bool _leaseDue = false;
  bool _writing = false;

  /// These wait until the tips have been read, see [_hearTips]. The goal is
  /// among them because it goes in one step with the size.
  static const _withTips = {'capacityMinor', 'goalMinor', 'goalUpdatedAtMs'};

  /// What is full on this stage since a vessel was picked here, until that is
  /// in the doc. A size can be replaced by the next pick before it is sent, and
  /// then only this still knows what it filled.
  VesselCount? _picked;
  int _renewedAtMs = 0;

  /// Another device had the lead since this one last told the fan page. Kept
  /// until a renewal has its answer: the account can have noted a takeover that
  /// this device never heard of.
  bool _lostLead = false;

  /// Answered when the news comes: one that was away for longer than the lease
  /// of the others would find them all gone in it.
  @override
  bool get othersThere => _othersThere;
  bool _othersThere = false;

  /// The account names another device as the leader, by what was heard last.
  bool _ledElsewhere = false;

  /// The one way to change a running set's doc: a transaction that writes only
  /// while the doc names this set as running. Unlike a plain write it does not
  /// wait in a queue for the connection, where it would later land in whatever
  /// set runs then. What did not go through stays in [_unsent] and goes with
  /// the next beat of the timer.
  Future<void> _write() async {
    if (_writing || !_claimed || _disposed) return;
    _writing = true;
    try {
      // What is changed in one step goes in one transaction.
      await null;
      var unread = false;
      while (!_disposed && (_leaseDue || _unsent.isNotEmpty)) {
        // The full vessels are counted when the size is sent, with all tips.
        // Nothing else waits for that.
        final hold = _unsent.containsKey('capacityMinor')
            ? _withTips
            : const <String>{};
        var fields = {
          for (final MapEntry(:key, :value) in _unsent.entries)
            if (!hold.contains(key)) key: value,
        };
        if (fields.isEmpty && !_leaseDue) {
          if (unread) return;
          // Without the tips that are new to this device: they came in while
          // the set may have had another size.
          if (_picked != null) _picked = _session?.vesselCount;
          if (!await _hearTips()) {
            unread = true;
            continue;
          }
          fields = {..._unsent};
        }
        _sending = fields;
        final picked = fields.containsKey('capacityMinor') ? _picked : null;
        if (picked != null) _picked = null;
        _unsent = {
          for (final MapEntry(:key, :value) in _unsent.entries)
            if (!fields.containsKey(key)) key: value,
        };
        final lease = _leaseDue;
        _leaseDue = false;
        VesselCount? count;
        ({Map<String, dynamic>? changed, Object? now})? requests;
        var took = false;
        try {
          final ours = await transact<bool>(_db, [_liveDoc], (tx, docs) {
            final data = docs.single.data();
            if (data?['active'] != true || data?['sessionId'] != _sessionId) {
              return false;
            }
            final size = _sizeToSend(fields, data!);
            // Another device may have taken the lead while this one was away.
            // Its lease is not renewed from here, or nobody could follow when
            // it goes; once it has run out, this device leads again.
            final leads = data['leaderDeviceId'] == _deviceId;
            if (!leads && _isLeader) _lostLead = true;
            took = lease &&
                (leads
                    ? _lostLead
                    : !leaseAlive(
                        (data['leaderLeaseUntilMs'] as num?)?.toInt() ?? 0,
                        nowMs: _nowMs));
            final asked = requests = _requestsToSend(fields, data['requests']);
            final changes = {
              ...fields,
              'requests': ?asked.changed,
              if (took) 'leaderDeviceId': _deviceId,
              if (lease && (leads || took))
                'leaderLeaseUntilMs': _nowMs + leaseMs,
            }
              ..remove('capacityMinor')
              ..remove(_open)
              ..remove(_statuses);
            count = null;
            if (size != null && _session != null) {
              final total = _session!.totalMinor;
              final (count: was, :recorded) = VesselCount.inDoc(data, total);
              final same = size == was.sizeMinor;
              var now = same ? was : was.resized(size, total);
              // The higher count stays. It is never added to the other: both
              // are filled with the same tips.
              var more = false;
              if (picked != null && picked.bankedMinor <= total) {
                final here = VesselCount(
                    sizeMinor: size,
                    bankedMinor: picked.bankedMinor,
                    bankedJars: picked.bankedJars);
                more = here.jarsWith(total) > now.jarsWith(total);
                if (more) now = here;
              }
              count = now;
              if (!same) {
                changes['capacityMinor'] = size;
                changes['capacityUpdatedAtMs'] = _nowMs;
              }
              if (!same || !recorded || more) changes.addAll(now.toDoc());
            }
            if (changes.isNotEmpty) tx.update(_liveDoc, changes);
            return true;
          }, wanted: () => !_disposed);
          _sending = {};
          _listen();
          // Not ours any more: the listener ends the set here.
          if (!ours) return;
          // [_onLiveDoc] skipped the size while this one was on its way.
          if (count case final count?
              when !_disposed && !_unsent.containsKey('capacityMinor')) {
            _events.onRemoteCapacity(count);
          }
          // And the requests. Another device may have a newer press.
          if (!_disposed &&
              (fields.containsKey(_open) || fields.containsKey(_statuses))) {
            _hearRequests(requests?.now);
          }
          // Nobody held the lease, so the server took the set for over.
          if (took) {
            _lostLead = false;
            _settleDue = true;
          }
          if (lease) _renewed();
          if (took && !_disposed) _events.onLeadershipTaken();
        } catch (e) {
          _unsent = {...fields, ..._unsent};
          _picked ??= picked;
          _sending = {};
          if (_disposed) return;
          if (lease && isConnectionTrouble(e)) {
            if (++_missedRenewals >= _missesUntilLost) _markLost();
          }
          return;
        }
      }
    } finally {
      _writing = false;
    }
  }

  /// Takes in every tip the account has by now. After a lost connection this
  /// device can lack some, and would count too few full vessels for everybody.
  ///
  /// The limit makes it another question than the one this set listens to. That
  /// one Firestore would answer with what the listener heard last, also over a
  /// connection that is dead without anybody knowing.
  Future<bool> _hearTips() async {
    try {
      final snap = await _tipsCol
          .orderBy('createdAt')
          .limit(_moreThanASet)
          .get(const GetOptions(source: Source.server))
          .timeout(kTransactionPatience);
      if (_disposed) return false;
      _events.onTips([for (final doc in snap.docs) ?_decodeTip(doc.data())]);
      return true;
    } catch (e) {
      debugPrint('cloud session: tips not read: ${e.runtimeType}');
      return false;
    }
  }

  /// The highest limit that Firestore accepts. The emulator accepts more.
  static const _moreThanASet = 10000;

  /// The size among [fields], worked out only now: after a lost connection the
  /// goal and the vessel can be other ones than when the size was asked for.
  /// The goal is this device's own if that is still to be sent, too, otherwise
  /// the one in the doc.
  static int? _sizeToSend(
      Map<String, dynamic> fields, Map<String, dynamic> data) {
    final wanted = fields['capacityMinor'];
    if (wanted is! SizeInSet) return wanted as int?;
    final goal =
        ((fields['goalMinor'] ?? data['goalMinor']) as num?)?.toInt() ?? 0;
    final stored = (data['capacityMinor'] as num?)?.toInt();
    final size = goal > 0 ? wanted(goal, stored) : 0;
    return size > 0 ? size : null;
  }

  void _renewed() {
    // Without a lease the server took the set for over, and placed its tips
    // elsewhere. A device that slept does not notice in any other way.
    if (_nowMs - _renewedAtMs > leaseMs) _settleDue = true;
    _renewedAtMs = _nowMs;
    _missedRenewals = 0;
    _markBack();
    if (_settleDue) unawaited(_settle());
  }

  bool _settleDue = false;
  bool _settling = false;
  Timer? _settlePause;

  /// Has the server put into this set what was paid while it did not know that
  /// the set ran. Only the leader asks.
  Future<void> _settle() async {
    if (_settling || !_isLeader || _disposed) return;
    if (_settlePause?.isActive ?? false) {
      _settleDue = true;
      return;
    }
    _settling = true;
    _settleDue = false;
    try {
      if (!await _settler.settle(_uid, _bandId, _sessionId)) {
        _settleDue = true;
        // Then the next renewed lease asks again.
        if (!_disposed) _settlePause = Timer(SetSettler.retryEvery, () {});
      }
    } finally {
      _settling = false;
    }
  }

  @visibleForTesting
  Future<void> pollNow() => _tick();

  Future<void> _tick() async {
    if (_disposed) return;
    // Heartbeat first — a failing Stripe poll must still keep the lease, or
    // an outage would hand leadership around for no one's benefit.
    _leaseDue = true;
    unawaited(_write());
    if (_polling) return;
    if (_skipTicks > 0) {
      _skipTicks--;
      return;
    }
    _polling = true;
    try {
      final fresh = await _source.pollNew();
      if (_disposed) return;
      _pollOk();
      if (_handOver case final handOver?) {
        // On this stage at once. The session knows a tip by its id, so the
        // copy that comes back from the server is not a second one. One from
        // before the set waits for the server, which knows whether another set
        // still ran then ([_deliver]).
        final others = _tipsOfOtherSets(fresh);
        final ours = [
          for (final tip in fresh)
            if (!others.contains(tip.id) && !_paidBeforeSet(tip)) tip,
        ];
        if (ours.isNotEmpty) _events.onTips(ours);
        // Not waited for: a slow server must not keep the next poll, and with
        // it the next tip, from the stage.
        unawaited(_deliver(handOver));
      } else {
        await _keepOurs(fresh);
      }
    } catch (e) {
      if (e is StripeApiException && e.isRateLimited) _skipTicks = 3;
      _pollFailed(e);
    } finally {
      _polling = false;
    }
  }

  // --- Tips of other sets ---
  //
  // A poll reaches back a minute before the set, because the device's clock can
  // be wrong. So it can bring a tip that another set of the band already has.

  /// Which of [tips] another set of the band has, as far as this device knows.
  Set<String> _tipsOfOtherSets(List<Tip> tips) => tips.isEmpty
      ? const {}
      : {
          ...tipsOfOtherSets(_repo.readSessionHistory(_bandId), _sessionId),
          ..._settler.tipsOf(_uid, _bandId, except: _sessionId),
        };

  int _paidAtMs(Tip tip) {
    final report = _source.lastPoll?.reports
        .where((report) => report.tip.id == tip.id)
        .firstOrNull;
    return report?.paidAtMs ?? tip.createdAt.millisecondsSinceEpoch;
  }

  bool _paidBeforeSet(Tip tip) {
    // Stripe's times are whole seconds: the second a set starts in is its own.
    final start =
        (_session?.startedAt.millisecondsSinceEpoch ?? 0) ~/ 1000 * 1000;
    return _paidAtMs(tip) < start;
  }

  /// Polled tips this device has written into the set.
  final Set<String> _published = {};

  /// For a band whose card tips this device writes itself. One from before the
  /// set is only taken when the server has shown that no other set has it: a
  /// device that has just started may not know the band's sets yet. Until then
  /// the poll's position stays, so that the next poll brings it again.
  Future<void> _keepOurs(List<Tip> fresh) async {
    final others = _tipsOfOtherSets(fresh);
    final ours = [
      for (final tip in fresh)
        if (!others.contains(tip.id) && !_published.contains(tip.id)) tip,
    ];
    final early = [for (final tip in ours) if (_paidBeforeSet(tip)) tip];
    // The others do not wait for the answer.
    _publish([for (final tip in ours) if (!early.contains(tip)) tip]);
    // A stopped set of the band still asks Stripe for those paid during it.
    final all = early.length;
    early.removeWhere(
        (tip) => _settler.willAskFor(_uid, _bandId, _paidAtMs(tip)));
    final left = early.length < all;
    if (early.isNotEmpty) {
      final Set<String> placed;
      try {
        placed = {
          ...await _tipsOfRecentSets(),
          ...await _listedAlone(early),
        };
      } catch (e) {
        debugPrint('cloud session: other sets not read: ${e.runtimeType}');
        return;
      }
      if (_disposed) return;
      _publish([for (final tip in early) if (!placed.contains(tip.id)) tip]);
    }
    if (!left) _source.accept();
  }

  /// The tips of the band's last sets, this one included, from the server.
  Future<Set<String>> _tipsOfRecentSets() async {
    const fromServer = GetOptions(source: Source.server);
    final page = await _db
        .collection('users/$_uid/bands/$_bandId/sessions')
        .orderBy('startedAt', descending: true)
        .limit(5)
        .get(fromServer)
        .timeout(kTransactionPatience);
    final ids = <String>{};
    for (final doc in page.docs) {
      final data = doc.data();
      if (data['endedAt'] != null) {
        for (final tip in data['tips'] as List? ?? const []) {
          if (tip is Map && tip['id'] is String) ids.add(tip['id'] as String);
        }
      } else {
        // Without an end its list is empty, and its tips are one level down.
        final tips = await doc.reference
            .collection('tips')
            .get(fromServer)
            .timeout(kTransactionPatience);
        ids.addAll([for (final tip in tips.docs) tip.id]);
      }
    }
    return ids;
  }

  /// Those of [tips] that are in the general list for good, like the tips of a
  /// discarded set.
  Future<Set<String>> _listedAlone(List<Tip> tips) async {
    final found = await Future.wait([
      for (final tip in tips)
        _db
            .doc('users/$_uid/bands/$_bandId/relayTips/${tip.id}')
            .get(const GetOptions(source: Source.server))
            .timeout(kTransactionPatience),
    ]);
    return {
      for (final doc in found)
        if (doc.exists && doc.data()?[unassignedField] == null) doc.id,
    };
  }

  /// Tips the server has been offered, and when it may be offered them again.
  final Set<String> _offered = {};
  int _offerAgainAtMs = 0;
  static const _offerPauseMs = 15 * 1000;
  bool _delivering = false;

  /// The poll's position moves only when the server has the tips for good.
  /// Until then every poll finds them again, and they are offered again: at
  /// once when a new one is among them, otherwise after a pause.
  Future<void> _deliver(
      Future<int> Function(List<StripeTipReport> tips) handOver) async {
    final poll = _source.lastPoll;
    // What this poll found on top of a delivery under way comes with the next.
    if (poll == null || _delivering) return;
    if (poll.reports.isEmpty) return _source.accept(poll);
    // The server puts a tip from before this set into the set that ran then. It
    // cannot while it does not know when that one ended.
    if (_settler.waits(_uid, _bandId) &&
        poll.reports.any((report) => _paidBeforeSet(report.tip))) {
      return;
    }
    final ids = {for (final report in poll.reports) report.tip.id};
    if (_offered.containsAll(ids) && _nowMs < _offerAgainAtMs) return;
    _offered.addAll(ids);
    _offerAgainAtMs = _nowMs + _offerPauseMs;
    final early = [
      for (final report in poll.reports)
        if (_paidBeforeSet(report.tip)) report.tip,
    ];
    _delivering = true;
    try {
      if (await handOver(poll.reports) != 0) return;
      await _takeIn(early);
      _source.accept(poll);
    } catch (e) {
      debugPrint('cloud session: tips not handed over: ${e.runtimeType}');
    } finally {
      _delivering = false;
    }
  }

  /// Puts those of [early], paid shortly before this set, into it that no set
  /// has. The server stores a tip once, and may have done so before it heard of
  /// this set. Then the tip is in the general list, with a mark.
  Future<void> _takeIn(List<Tip> early) async {
    final others = _tipsOfOtherSets(early);
    final marked = <DocumentReference<Map<String, dynamic>>>[];
    for (final tip in early) {
      if (others.contains(tip.id)) continue;
      final ref = _db.doc('users/$_uid/bands/$_bandId/relayTips/${tip.id}');
      final stored = await ref
          .get(const GetOptions(source: Source.server))
          .timeout(kTransactionPatience);
      if (stored.data()?[unassignedField] != null) marked.add(ref);
    }
    if (marked.isEmpty) return;
    final placed = await _tipsOfRecentSets();
    for (final ref in marked) {
      if (placed.contains(ref.id)) continue;
      // As `settleSet` does it: whoever takes the mark away has the tip. With
      // the mark left behind, an older set could take the same tip later.
      final inSet = _tipsCol.doc(ref.id);
      await transact<void>(_db, [ref, inSet], (tx, docs) {
        final tip = docs[0].data();
        if (tip?[unassignedField] == null) return;
        if (!docs[1].exists) {
          tx.set(inSet, {...tip!, 'id': ref.id, 'updatedAtMs': _nowMs}
            ..remove(unassignedField));
        }
        tx.update(ref, {unassignedField: FieldValue.delete()});
      }, attempts: 3, wanted: () => !_disposed && !_stopping);
    }
  }

  /// On a tip in the general list that is in no set: when it was paid.
  static const unassignedField = 'unassignedAtMs';

  /// Writes fresh tips to the tips subcollection — doc id = tip id, so
  /// redeliveries and racing writers overwrite instead of duplicating.
  /// Fire-and-forget: Firestore queues durably, and the local echo delivers
  /// to our own listener immediately.
  void _publish(List<Tip> fresh) {
    if (fresh.isEmpty || _disposed) return;
    _published.addAll([for (final tip in fresh) tip.id]);
    final now = _nowMs;
    final batch = _db.batch();
    for (final tip in fresh) {
      batch.set(_tipsCol.doc(tip.id), {...tip.toJson(), 'updatedAtMs': now});
    }
    unawaited(batch.commit().catchError(_ignore));
  }

  void _onTipsSnapshot(QuerySnapshot<Map<String, dynamic>> snap) {
    if (_disposed) return;
    final fresh = <Tip>[];
    final updated = <Tip>[];
    final unconfirmed = {
      for (final tip in _session?.tips ?? const <Tip>[])
        if (!tip.verified) tip.id,
    };
    for (final change in snap.docChanges) {
      final tip = _decodeTip(change.doc.data());
      if (tip == null) continue;
      switch (change.type) {
        case DocumentChangeType.added:
          fresh.add(tip);
          // Confirmed elsewhere while nobody listened here ([_listen]).
          if (tip.verified && unconfirmed.contains(tip.id)) updated.add(tip);
        case DocumentChangeType.modified:
          // A rewritten doc (onTipVerified here or elsewhere) — the same
          // money the session already holds, so it must NOT re-enter the
          // ingest path: replace-in-place, no confetti, no archive write.
          updated.add(tip);
        case DocumentChangeType.removed:
          break; // tips are never deleted mid-session; ignore defensively
      }
    }
    // The listener flowing IS the follower's feed health; the leader's
    // health belongs to its Stripe poll.
    if (!_isLeader && !_lost) _events.onPollOk();
    if (fresh.isNotEmpty) _events.onTips(fresh);
    if (updated.isNotEmpty) _events.onTipsUpdated(updated);
  }

  void _onLiveDoc(DocumentSnapshot<Map<String, dynamic>> snap) {
    if (_disposed || _stopping || !_claimed) return;
    final data = snap.data();
    if (data == null) return;

    final isOurs = data['sessionId'] == _sessionId;
    if (isOurs && data['active'] == true) _sawOwnSession = true;

    if (data['active'] != true || !isOurs) {
      // INVARIANT: a device that just won the claim must not be told by a
      // PRE-TRANSACTION echo that its own session is over.
      //
      // The doc already has a permanent listener on it (activeSessionProvider
      // feeds the Join banner). When we attach a second one right after the
      // claim, the SDK hands us that target's current data at once — the doc
      // as it was BEFORE our transaction, because the write has not come back
      // down the watch stream yet. It arrives server-synced, so `isFromCache`
      // does not catch it (an earlier fix believed it would, and shipped a
      // still-broken Go live: the session died seconds after starting and the
      // doc this device led came back as a foreign session to "Join").
      //
      // The honest test is not where the snapshot came from but whether it can
      // possibly be about us: until this listener has seen its OWN sessionId
      // once, a doc naming a different session is the old one echoing.
      //
      // Except when it is not: a device that superseded a stale lease writes a
      // session STRICTLY NEWER than ours. That one really does end us, seen or
      // not — otherwise this guard would trade a dead session for a phantom
      // one, where we believe we lead a night that belongs to another device.
      if (!_sawOwnSession && !isOurs) {
        final docStartedAtMs = (data['startedAtMs'] as num?)?.toInt() ?? 0;
        final ourStartedAtMs = _session?.startedAt.millisecondsSinceEpoch ?? 0;
        if (docStartedAtMs <= ourStartedAtMs) return;
      }
      // Stopped on another device (or replaced after a stale takeover) —
      // this device's copy of the set is over. The stopping device owns the
      // archive; here only the snapshot goes.
      _teardown();
      final session = _session;
      final discarded = isOurs && data[discardedField] == true;
      if ((!isOurs || discarded) && _isLeader && session != null) {
        // Replaced, not stopped: nobody else ends it. Or discarded while this
        // device was cut off: nobody else has the tips it read meanwhile. Home
        // looks for a set to resume when the stage closes, so the snapshot goes
        // first.
        unawaited(_giveUp(session,
                discarded ? null : (data['startedAtMs'] as num?)?.toInt(),
                seen: true)
            .catchError(_ignore)
            .whenComplete(_events.onRemoteEnded));
        return;
      }
      unawaited(_repo.clearActiveSession(_bandId));
      _events.onRemoteEnded();
      return;
    }
    _lastLeaseUntilMs = (data['leaderLeaseUntilMs'] as num?)?.toInt() ?? 0;
    _ledElsewhere = data['leaderDeviceId'] != _deviceId;
    _othersThere = othersIn(data, _deviceId).isNotEmpty;

    // Goal edits are last-write-wins through the doc; the controller
    // ignores echoes of its own value.
    final goal = (data['goalMinor'] as num?)?.toInt() ?? 0;
    if (goal > 0 && !_waits('goalMinor')) _events.onRemoteGoal(goal);

    // The size rides the doc the same way, with what was full by then. Full
    // vessels follow from that and the tips on every device.
    final (:count, :recorded) =
        VesselCount.inDoc(data, _session?.totalMinor ?? 0);
    if (count.sizeMinor > 0 && !_waits('capacityMinor')) {
      _events.onRemoteCapacity(count);
      // Whoever is first writes it down for all.
      if (!recorded) matchCapacity((goal, stored) => stored ?? goal);
    }

    _hearRequests(data['requests']);

    // Event-driven staleness check on top of the follower timer: a doc
    // update that reveals a long-dead lease shouldn't wait for the tick.
    _maybeTakeOver();
  }

  /// A field with an edit of ours still on the way is the old value.
  bool _waits(String field) =>
      _unsent.containsKey(field) || _sending.containsKey(field);

  /// Request state rides the doc like the goal, echo-dropped by the
  /// controller. A doc without the field (an old build's session) stays silent
  /// rather than resetting anything.
  void _hearRequests(Object? requests) {
    if (requests is! Map || _waits(_open) || _waits(_statuses)) return;
    final statuses = _decodeStatuses(requests['statuses']);
    _knownStatuses = statuses;
    _events.onRemoteRequests(requests['open'] == true,
        (requests[_openAt] as num?)?.toInt(), statuses);
  }

  /// Follower-side: claims leadership when the lease has been stale for
  /// [staleMs]. ANY follower may bid — the leader is still the fan page's
  /// one VOICE (the request-queue publish) and the account's Stripe poller,
  /// so a takeover refused leaves the queue aggregate frozen and card tips
  /// unpolled for the rest of the set (#70). Money no longer rides on it:
  /// fan-page tips are server-written into the subcollection whoever leads,
  /// or nobody does (#71). This used to demand a Stripe key ("someone's
  /// tablet on the merch table stays a follower forever"), which conflated
  /// *can poll Stripe* with *can serve the session*: a key-less usurper
  /// leads exactly like a key-less starter already does — [NullTipSource]
  /// for the poll, lease heartbeaten.
  ///
  /// A lease of this device's own does not have to run out: the app was
  /// reloaded, and nobody else leads. Except when it is another tab of this
  /// browser ([OneTab]).
  void _maybeTakeOver() {
    if (_disposed || _isLeader || _takingOver) return;
    if (_lastLeaseUntilMs <= 0) return; // doc not seen yet
    final stale = !leaseAlive(_lastLeaseUntilMs, nowMs: _nowMs);
    if (!stale && _ledElsewhere) return; // leader alive
    _takingOver = true;
    unawaited(() async {
      var won = false;
      try {
        final alone = !_ledElsewhere && await _lead!.tryTake();
        if (_disposed || !stale && !alone) return;
        Object? requests;
        won = await transact<bool>(_db, [_liveDoc], (tx, docs) {
          final data = docs.single.data();
          if (data == null ||
              data['active'] != true ||
              data['sessionId'] != _sessionId) {
            return false;
          }
          final leaseUntil =
              (data['leaderLeaseUntilMs'] as num?)?.toInt() ?? 0;
          if (leaseAlive(leaseUntil, nowMs: _nowMs) &&
              !(alone && data['leaderDeviceId'] == _deviceId)) {
            return false; // it's back
          }
          requests = data['requests'];
          tx.update(_liveDoc, {
            'leaderDeviceId': _deviceId,
            'leaderLeaseUntilMs': _nowMs + leaseMs,
          });
          return true;
        }, wanted: () => !_disposed);
        final session = _session;
        if (won && !_disposed && session != null) {
          // What was heard so far can be older, and the fan page is told next.
          _hearRequests(requests);
          _isLeader = true;
          _renewedAtMs = _nowMs;
          // Backfill the whole session window: the old leader may have died
          // with unpublished tips. Duplicates are deduped by id everywhere.
          await _startLeading(session, backfill: true);
          // The fan page's voice moved with the lease: the old leader may
          // also have died with request state unsent, so the controller
          // re-arms/republishes — the same publish a leading start makes.
          if (!_disposed) _events.onLeadershipTaken();
          // Nobody held the lease, so the server took the set for over.
          unawaited(_settle());
        }
      } catch (_) {
        // Offline or contended — the next tick reconsiders.
      } finally {
        if (!won) _lead!.release();
        _takingOver = false;
      }
    }());
  }

  @override
  void onTipsIngested(LiveSession session, List<Tip> fresh) {
    unawaited(_repo.saveActiveSession(
        _bandId, session, _isLeader ? _source.cursor : null));
  }

  void _send(Map<String, dynamic> fields) {
    _unsent.addAll(fields);
    unawaited(_write());
  }

  @override
  void onGoalEdited(LiveSession session) {
    unawaited(_repo.saveActiveSession(
        _bandId, session, _isLeader ? _source.cursor : null));
    // No size here: another device may have picked a vessel that this one has
    // not heard of. Under the Auto vessel the controller asks for a match.
    _send({'goalMinor': session.goalMinor, 'goalUpdatedAtMs': _nowMs});
  }

  @override
  void onCapacityEdited(LiveSession session) {
    unawaited(_repo.saveActiveSession(
        _bandId, session, _isLeader ? _source.cursor : null));
    _picked = session.vesselCount;
    _send({'capacityMinor': session.capacityMinor});
  }

  @override
  void matchCapacity(SizeInSet sizeFor) {
    _send({'capacityMinor': sizeFor});
  }

  /// The `requests` field on `live/current`, whole.
  ///
  /// Statuses go on the wire as a LIST of `songId:status` strings, not a
  /// map, deliberately: Firestore deep-merges map fields under merge writes
  /// (and the test fake does so even under update()), which would
  /// RESURRECT a status this device just cleared (played → back to queued)
  /// from the doc's old map. A list value is replaced atomically under
  /// every write mode, real and fake alike, so a clear really clears.
  static Map<String, dynamic> _requestsField(LiveSession session, int now) => {
        'open': session.requestsOpen,
        _openAt: ?session.requestsOpenAtMs,
        'statuses': _encodeStatuses(session),
        'updatedAtMs': now,
      };

  static List<String> _encodeStatuses(LiveSession session) => [
        for (final e in session.songStatuses.entries) '${e.key}:${e.value}',
      ];

  /// When the artist chose `requests.open`. A press and a status of a song go
  /// their own ways: neither may bring back an old value of the other.
  static const _openAt = 'openAtMs';

  /// Among [_unsent]: the last press on this device, with its time, and the
  /// statuses of the songs.
  static const _open = 'requests.open';
  static const _statuses = 'requests.statuses';

  /// The statuses that this device last sent or heard.
  Map<String, String> _knownStatuses = const {};

  /// What the requests in the account, [there], become with [fields], and what
  /// is to be written for that. The last press counts, by its time. One of an
  /// older app has none, and any press counts after it.
  static ({Map<String, dynamic>? changed, Object? now}) _requestsToSend(
      Map<String, dynamic> fields, Object? there) {
    final before =
        there is Map ? Map<String, dynamic>.from(there) : <String, dynamic>{};
    final next = {...before};
    if (fields[_open] case (final bool open, final int at)
        when at > ((before[_openAt] as num?)?.toInt() ?? 0)) {
      next['open'] = open;
      next[_openAt] = at;
    }
    if (fields[_statuses] case final List<String> statuses) {
      next['statuses'] = statuses;
    }
    if (next['open'] == before['open'] &&
        next[_openAt] == before[_openAt] &&
        mapEquals(_decodeStatuses(next['statuses']),
            _decodeStatuses(before['statuses']))) {
      return (changed: null, now: there);
    }
    next['updatedAtMs'] = _nowMs;
    return (changed: next, now: next);
  }

  /// Decodes [_requestsField]'s statuses list; garbage entries cost only
  /// themselves ([LiveSession.replaceSongStatuses] re-checks the values).
  static Map<String, String> _decodeStatuses(Object? raw) => {
        if (raw is List)
          for (final s in raw)
            if (s is String && s.contains(':'))
              s.substring(0, s.indexOf(':')): s.substring(s.indexOf(':') + 1),
      };

  @override
  void onRequestsEdited(LiveSession session) {
    unawaited(_repo.saveActiveSession(
        _bandId, session, _isLeader ? _source.cursor : null));
    final statuses = !mapEquals(session.songStatuses, _knownStatuses);
    _knownStatuses = {...session.songStatuses};
    _send({
      if (session.requestsOpenAtMs case final at?)
        _open: (session.requestsOpen, at),
      if (statuses) _statuses: _encodeStatuses(session),
    });
  }

  @override
  void onTipVerified(LiveSession session, Tip tip) {
    unawaited(_repo.saveActiveSession(
        _bandId, session, _isLeader ? _source.cursor : null));
    // A PLAIN set, deliberately NOT merge: Tip.toJson omits `verified` when
    // true (old history must stay byte-identical), so a merge would leave
    // the doc's stale `verified: false` in place — and every device reading
    // the "verified" tip back would see it unverified forever. Overwriting
    // the whole doc with the fresh toJson is the only honest write.
    unawaited(_tipsCol
        .doc(tip.id)
        .set({...tip.toJson(), 'updatedAtMs': _nowMs})
        .catchError(_ignore));
  }

  @override
  bool get publishesRequests => _isLeader;

  @override
  bool get passesOnTips => _isLeader && !_ledElsewhere;

  /// Cloud sessions run on a ROUTED jar (the claim installs the route on
  /// every attach, [JarClaimer]) — the server bumps the fan-page totals at
  /// tip-accept time (#71 Phase 3), and takes only the verdicts from this
  /// device's publisher.
  @override
  bool get serverComputesRequestTotals => true;

  @override
  Future<bool> get endReached => _endReached.future;

  @override
  Future<void> stop(LiveSession session, {bool durable = false}) async {
    if (_stopping) {
      if (durable) await _saveStopped(session);
      return;
    }
    _stopping = true;
    final endedAt = session.endedAt ??= DateTime.now();
    final led = _isLeader || !_claimed;
    _teardown();

    StoppedSet record() => StoppedSet(
          uid: _uid,
          bandId: _bandId,
          session: session,
          led: led,
          serverKeepsCards: _handOver != null,
          links: _source.links,
        );
    // First of all, before anything can hang. Not for a caller that is about to
    // empty this device: a record holds fans' names, and stays.
    if (!durable) {
      await _settler.add(record(), hold: true);
      // Now with its end: if the app is closed before the stop is through,
      // "Resume session" still knows that the set was stopped here.
      await _repo.saveActiveSession(
          _bandId, session, _isLeader ? _source.cursor : null);
    }

    var ended = false;
    try {
      await transact<void>(_db, [_liveDoc], (tx, docs) {
        // Flip only OUR session's doc: a stale-lease successor may already
        // have installed a new session, and its night is not ours to end.
        if (docs.single.data()?['sessionId'] != session.id) return;
        tx.update(_liveDoc, {
          'active': false,
          'endedAtMs': endedAt.millisecondsSinceEpoch,
        });
      },
          attempts: 5,
          // Nothing tries again after a durable stop, so it waits as long as a
          // sign-out waits for it.
          patience: durable ? const Duration(seconds: 20) : kTransactionPatience);
      ended = true;
    } catch (e) {
      debugPrint('cloud session: stop transaction failed: ${e.runtimeType}');
    }
    _endReached.complete(ended);
    if (ended) await _collectLastTips(session);
    if (!durable) {
      // The settler writes the final list, which IS the history entry — no
      // repository append, or the night doubles.
      // Unless a sign-out has emptied this device meanwhile.
      if (_settler.holds(_uid, session.id)) {
        await _settler.add(record(), hold: true);
      }
      await _repo.clearActiveSession(_bandId);
      _settler.release(session.id);
      return;
    }
    // The caller is about to destroy the write queue (a venue teardown, a
    // revocation: both delete the account's FirebaseApp, and venue devices
    // run with no on-disk queue in the first place). "Queued" is worth
    // nothing to them — wait for the write to LAND, exactly as CloudMigrator
    // does at its own commit point.
    await _commitArchive(
        _sessionDoc.set({...session.toJson(), 'updatedAtMs': _nowMs}));
    await _repo.clearActiveSession(_bandId);
  }

  /// A sign-out after a normal stop. The settler has the set by now, so it
  /// goes first. The list is written here only while the set has no end in the
  /// account: once it has one, the server may have added tips to its list.
  Future<void> _saveStopped(LiveSession session) async {
    await _settler.run().timeout(commitTimeout, onTimeout: () {});
    await _commitArchive(transact<void>(_db, [_sessionDoc], (tx, docs) {
      if (docs.single.data()?['endedAt'] != null) return;
      tx.set(_sessionDoc, {...session.toJson(), 'updatedAtMs': _nowMs});
    }, attempts: 5));
  }

  /// The server puts a tip into the running set until the set is marked as
  /// ended. One it wrote just before that mark has not reached this device
  /// yet, and the final list would be written without it. So the list is read
  /// once more, and only now: read any earlier, the gap would still be open.
  /// A tip paid after the end is not this set's.
  Future<void> _collectLastTips(LiveSession session) async {
    try {
      final snap = await _tipsCol
          .get(const GetOptions(source: Source.server))
          .timeout(lastTipsTimeout);
      final known = {for (final tip in session.tips) tip.id};
      final late = [
        for (final doc in snap.docs)
          ?_decodeTip(doc.data()),
      ]
        ..removeWhere((tip) =>
            known.contains(tip.id) || tip.createdAt.isAfter(session.endedAt!))
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      if (late.isEmpty) return;
      // The usual way in, which also archives what has to be archived.
      _events.onTips(late);
      late.forEach(session.addTip);
      session.applyRollovers();
    } catch (e) {
      // Offline. The tips are in the subcollection and the history reads them
      // back from there.
      debugPrint('cloud session: last tips not read: ${e.runtimeType}');
    }
  }

  /// The stage waits for this at the end of a set.
  static const lastTipsTimeout = Duration(seconds: 3);

  /// How long a durable stop waits for the archive before it gives up and
  /// says so. Generous enough for a bad bar Wi-Fi round trip, short enough
  /// that a tablet on a dead network still ends its stint — the artist is
  /// leaving the venue either way, and the wipe must not be held hostage.
  static const commitTimeout = Duration(seconds: 8);

  /// The commit point. The [DocumentReference.set] future resolves on the
  /// server's ack, so awaiting it IS the proof the archive landed — and
  /// draining the queue after it covers the tips of this set, which were
  /// published fire-and-forget and may still be in flight.
  ///
  /// A failure is not swallowed: the crash snapshot stays put (an uncommitted
  /// set is not a finished one), and the caller — the only one that knows what
  /// it is about to tear down — decides what to do about it.
  Future<void> _commitArchive(Future<void> archive) async {
    try {
      await archive.timeout(commitTimeout);
      await _awaitPendingWrites().timeout(commitTimeout);
    } catch (e) {
      debugPrint('cloud session: archive commit failed: $e');
      throw ArchiveNotCommittedException(_sessionId, e);
    }
  }

  Future<void> _awaitPendingWrites() async {
    try {
      await _db.waitForPendingWrites();
    } on UnimplementedError {
      // A platform stub without it has no offline queue to drain.
    } on NoSuchMethodError {
      // fake_cloud_firestore: writes commit synchronously, nothing pends.
    }
  }

  // The one push feed is the Firestore listener, which redials itself; the
  // foreground courtesy goes to a claim still stuck in backoff instead.
  @override
  void reconnectNow() => _claimer?.reconnectNow();

  @override
  Future<void> dispose() async => _teardown();

  void _teardown() {
    if (_disposed) return;
    _disposed = true;
    _lead?.release();
    _timer?.cancel();
    _timer = null;
    _settlePause?.cancel();
    _redialer?.dispose();
    _docSub?.cancel();
    _docSub = null;
    _tipsSub?.cancel();
    _tipsSub = null;
    _source.dispose();
    _claimer?.dispose();
    _polling = false;
    _skipTicks = 0;
  }

  /// Lenient like the repository's decoders: a malformed tip doc costs
  /// itself, never the feed.
  static Tip? _decodeTip(Map<String, dynamic>? data) {
    if (data == null) return null;
    try {
      return Tip.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  // A listener/write error (network teardown, revoked rules) must never take
  // the session down; health surfaces through the poll events instead.
  static void _ignore(Object _) {}
}

/// What came of a claim on `live/current`.
sealed class _Claim {
  const _Claim();
}

/// The set runs in the account, led by this device or by another one.
class _Won extends _Claim {
  const _Won({required this.leads});
  final bool leads;
}

/// Another set runs in the account.
class _Refused extends _Claim {
  const _Refused({
    required this.bandId,
    required this.sessionId,
    required this.startedAtMs,
    required this.newer,
    required this.seen,
  });

  final String bandId;

  /// The set that runs.
  final String sessionId;
  final int startedAtMs;

  /// It began after ours.
  final bool newer;

  /// The account has a doc of our set.
  final bool seen;
}

/// Ours is over: stopped on another device, or followed by a newer set.
class _Superseded extends _Claim {
  const _Superseded(
      {required this.endedAtMs, required this.seen, required this.elsewhere});
  final int? endedAtMs;
  final bool seen;

  /// Another device did it. Without `live/current` nobody can say so: it goes
  /// when the account is deleted.
  final bool elsewhere;
}
