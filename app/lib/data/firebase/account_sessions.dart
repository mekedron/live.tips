import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'auth_domain.dart';
import 'auth_service.dart' show AuthUnavailableException;
import 'emulators.dart';
import 'firestore_settings.dart';
import 'stored_copy.dart';

/// Thrown by [AccountSessions.begin] at the simultaneous-account cap.
class AccountLimitException extends AuthUnavailableException {
  AccountLimitException(this.max)
      : super('This device already has $max accounts signed in. '
            'Sign out of one to add another.');

  final int max;
}

/// The Firebase handles of one app instance — a seam so tests can hand in
/// mocks where a real [FirebaseApp] cannot exist.
class SessionHandles {
  const SessionHandles({
    required this.auth,
    this.firestore,
    this.functionsFor,
    this.storedCopy,
  });

  final FirebaseAuth auth;
  final FirebaseFirestore? firestore;

  /// What [firestore] keeps in the app's files.
  final StoredCopy? storedCopy;
  final FirebaseFunctions Function(String region)? functionsFor;
}

/// One signed-in cloud account's own Firebase stack, alive and persisted
/// independently of every other account on this device.
class AccountSession {
  const AccountSession({
    required this.uid,
    required this.appName,
    required this.handles,
  });

  final String uid;

  /// The [FirebaseApp] name this session lives in — a slot name, not the
  /// uid: the app must exist before a sign-in reveals whose it is.
  final String appName;

  final SessionHandles handles;

  FirebaseAuth get auth => handles.auth;

  /// Whether the app knows that the session ended by itself, for example after
  /// "Sign out everywhere else" on another device. It hears of that only when it
  /// renews the sign-in. Without internet nothing ends.
  bool get hasEnded => auth.currentUser?.uid != uid;

  FirebaseFirestore? get firestore => handles.firestore;
  FirebaseFunctions? functions(String region) =>
      handles.functionsFor?.call(region);
}

/// A slot mid-sign-in: an app exists, nobody is signed into it yet.
class PendingSession {
  const PendingSession({required this.appName, required this.handles});

  final String appName;
  final SessionHandles handles;

  FirebaseAuth get auth => handles.auth;
}

/// N cloud accounts signed in at once, each in its own [FirebaseApp].
///
/// Firebase persists one auth session per app instance — so "switching
/// accounts" used to mean signing out and back in, and a shared tablet meant
/// a Google popup every time. Instead every account gets its own app
/// (`acct_slot_<n>`), its own persisted session, its own Firestore; switching
/// is a directory flip and every session stays alive.
///
/// Two things are deliberately OUTSIDE this registry:
///  - the DEFAULT app, which stays the relay's transport home (its anonymous
///    uid is a credential, not an account — see RelayAuth) and, on installs
///    that signed in before slots existed, hosts that one legacy session
///    ([adoptDefault]);
///  - platforms without Firebase, where [available] is false and every
///    mutator throws [AuthUnavailableException] — the app runs local mode
///    exactly as before.
class AccountSessions {
  AccountSessions({
    FirebaseOptions? options,
    SessionHandles? defaultHandles,
    required Map<String, String> Function() readSlots,
    required Future<void> Function(Map<String, String>) saveSlots,
    List<String>? Function()? readUncleared,
    Future<void> Function(List<String>)? saveUncleared,
    String? Function()? readReserved,
    this.maxAccounts = 5,
    Future<SessionHandles> Function(String appName)? openApp,
    Future<void> Function(String appName)? closeApp,
  })  : _options = options,
        _defaultHandles = defaultHandles,
        _readSlots = readSlots,
        _saveSlots = saveSlots,
        _readUncleared = readUncleared ?? (() => const []),
        _saveUncleared = saveUncleared ?? ((_) async {}),
        _readReserved = readReserved ?? (() => null),
        _openApp = openApp,
        _closeApp = closeApp;

  /// The no-Firebase degenerate: nothing restores, everything refuses.
  AccountSessions.unavailable()
      : this(readSlots: () => const {}, saveSlots: (_) async {});

  final FirebaseOptions? _options;
  final SessionHandles? _defaultHandles;
  final Map<String, String> Function() _readSlots;
  final Future<void> Function(Map<String, String>) _saveSlots;

  /// The apps whose stored copy still has to go. Written down before the
  /// clearing starts, so that a crash or a failure leaves it to the next start.
  /// Null on a device that never cleared one.
  final List<String>? Function() _readUncleared;
  final Future<void> Function(List<String>) _saveUncleared;

  /// The app that a sign-in on another page comes back to ([reopen]). Another
  /// tab of this browser may have left for it.
  final String? Function() _readReserved;
  final Future<SessionHandles> Function(String appName)? _openApp;
  final Future<void> Function(String appName)? _closeApp;

  /// The simultaneous-account ceiling. Five is generous for a shared tablet
  /// and small enough that a forgotten session is still a short list to read.
  final int maxAccounts;

  /// Set on venue devices: a shared tablet must not accumulate an offline
  /// Firestore cache of every artist who ever signed in — the in-memory
  /// cache serves the running session, and nothing lands on disk.
  bool disableFirestorePersistence = false;

  final Map<String, AccountSession> _sessions = {};

  /// The slots as this copy of the app left them. [_readSlots] also has what
  /// another tab of this browser did since.
  final Map<String, String> _known = {};

  /// App names closed during THIS run. A deleted FirebaseApp is not gone from
  /// the SDK's registry: `Firebase.app(name)` hands the dead instance straight
  /// back, and the first query on its Firestore throws
  /// `[core/app-deleted] Firebase App named 'acct_slot_0' already deleted`.
  /// So a slot is never re-used within a run — signing out and signing back in
  /// (which is exactly what "Not this account" does) opened `acct_slot_0` on a
  /// corpse and red-screened the app. A fresh process starts with an empty
  /// registry and an empty set, so slot names do not creep across launches.
  final Set<String> _retired = {};
  final _changes = StreamController<void>.broadcast();
  final _defaultCleared = StreamController<void>.broadcast();
  Future<void> _clearingLeftCopies = Future.value();
  final Map<String, Future<void>> _removing = {};

  /// Fires on every add/remove — the providers deriving the active account's
  /// handles listen so the UI re-resolves.
  Stream<void> get changes => _changes.stream;

  /// Fires when the stored copy of the DEFAULT app was cleared. That ends its
  /// listeners without a word, and guest tips come through one of them.
  Stream<void> get defaultCleared => _defaultCleared.stream;

  bool get available => _defaultHandles != null || _openApp != null;

  FirebaseAuth? get defaultAuth => _defaultHandles?.auth;
  FirebaseFirestore? get defaultFirestore => _defaultHandles?.firestore;
  FirebaseFunctions? defaultFunctions(String region) =>
      _defaultHandles?.functionsFor?.call(region);

  AccountSession? sessionFor(String uid) => _sessions[uid];

  /// Whether [uid] has a session here, also one that ended by itself in this
  /// run: see [isSignedIn].
  bool isAlive(String uid) => _sessions.containsKey(uid);

  /// Whether [uid] can be opened without signing in again.
  bool isSignedIn(String uid) => _sessions[uid]?.hasEnded == false;

  /// Whether [uid] was signed in here at the last start: [isAlive], or its
  /// session failed to open this time.
  bool hasSlot(String uid) => isAlive(uid) || _readSlots().containsKey(uid);

  /// Whether another tab of this browser has ended the session [uid] had here,
  /// or put another one in its place.
  bool endedElsewhere(String uid) =>
      _known.containsKey(uid) && _readSlots()[uid] != _known[uid];

  /// Whether another tab of this browser has signed in to [uid], also in place of
  /// the session this one knows.
  bool begunElsewhere(String uid) {
    final slot = _readSlots()[uid];
    return slot != null &&
        slot != _known[uid] &&
        // Its own sign-in, before the slot is written down.
        slot != _sessions[uid]?.appName;
  }

  /// Whether somebody has signed in to [uid] since its session here was ended
  /// ([remove]), in this tab or in another one.
  bool isBack(String uid) => isAlive(uid) || begunElsewhere(uid);

  /// Whether another tab has ended any session of this one.
  bool get anyEndedElsewhere => _known.keys.any(endedElsewhere);

  /// Whether another tab has signed in to an account that this one does not
  /// have.
  bool get anyBegunElsewhere =>
      _readSlots().keys.any((uid) => !_known.containsKey(uid));

  List<String> get liveUids => List.unmodifiable(_sessions.keys);

  /// Which [FirebaseApp] holds [uid]'s session, if any — what a redirect
  /// sign-in records so the return leg can find its way back to the same one.
  String? appNameFor(String uid) => _sessions[uid]?.appName;

  static const _slotPrefix = 'acct_slot_';
  static const defaultSlot = '[DEFAULT]';
  static const _defaultSlot = defaultSlot;

  Future<SessionHandles> _open(String appName) async {
    final custom = _openApp;
    if (custom != null) return custom(appName);
    final options = _options;
    if (options == null) {
      throw const AuthUnavailableException(
          'Cloud accounts are not available on this platform.');
    }
    if (appName == _defaultSlot) {
      final handles = _defaultHandles;
      if (handles != null) return handles;
    }
    final app = await _app(appName, options);
    final auth = FirebaseAuth.instanceFor(app: app);
    applyCustomAuthDomain(auth);
    final db = FirebaseFirestore.instanceFor(app: app);
    configureFirestore(db, noStoredCopy: disableFirestorePersistence);
    await useEmulators(auth, db);
    return SessionHandles(
      auth: auth,
      firestore: db,
      functionsFor: (region) =>
          FirebaseFunctions.instanceFor(app: app, region: region),
      storedCopy: StoredCopy.of(db),
    );
  }

  static Future<FirebaseApp> _app(String name, FirebaseOptions options) async {
    try {
      return Firebase.app(name);
    } catch (_) {
      return Firebase.initializeApp(name: name, options: options);
    }
  }

  /// The stored copy of a slot that nobody is signed in to, without waking up
  /// its sign-in.
  Future<StoredCopy?> _copyOf(String appName) async {
    final custom = _openApp;
    if (custom != null) return (await custom(appName)).storedCopy;
    final options = _options;
    if (options == null) return null;
    return StoredCopy.of(
        FirebaseFirestore.instanceFor(app: await _app(appName, options)));
  }

  /// How long a sign-out waits for the server.
  static const patience = Duration(seconds: 5);

  /// Waits until the server has every change of [uid], but not for long: the
  /// changes that are still here when the session ends are lost.
  Future<void> flush(String uid) async {
    try {
      await _sessions[uid]?.handles.storedCopy?.flush().timeout(patience);
    } catch (e) {
      debugPrint('changes not sent: $e');
    }
  }

  Future<void> _stop(StoredCopy? copy) async {
    try {
      await copy?.stop().timeout(patience);
    } catch (e) {
      debugPrint('firestore stop failed: $e');
    }
  }

  /// Never throws: a note that could not be written stops neither the clearing
  /// nor the sign-in that comes with it.
  Future<void> _noteUncleared(String appName) async {
    try {
      final names = _readUncleared();
      // Null stands for every app there may be.
      if (names == null || names.contains(appName)) return;
      await _saveUncleared([...names, appName]);
    } catch (e) {
      debugPrint('stored copy of $appName not noted: $e');
    }
  }

  /// Deletes the files of [copy], and never throws: what fails stays noted for
  /// the next start.
  Future<void> _clear(String appName, StoredCopy? copy) async {
    if (copy == null || !copy.hasFiles) return;
    await _noteUncleared(appName);
    // Only a stopped instance can be cleared, and a screen that still asks for
    // something starts it again.
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        await copy.clear().timeout(patience);
        final names = _readUncleared();
        if (names != null) {
          await _saveUncleared([...names]..remove(appName));
        }
        return;
      } catch (e) {
        debugPrint('stored copy of $appName not cleared: $e');
        await _stop(copy);
      }
    }
  }

  /// Slots that a device may have used before the clearing existed. A name is
  /// used once per run, so only many sign-ins in one run get beyond.
  static const _slotsBefore = 20;

  /// Clears the copies of accounts that are not signed in here any more: a
  /// clearing that failed, a session that died, and everything from before
  /// sign-outs cleared at all. An account whose session only failed to open
  /// keeps its copy, with the changes the server does not have. To be called at
  /// the start, once every session is back and before the DEFAULT app is used.
  /// Waits for that one only.
  Future<void> clearLeftCopies({String? pendingRedirectApp}) async {
    if (_defaultHandles?.storedCopy?.hasFiles != true) return;
    final names = _readUncleared() ??
        [
          _defaultSlot,
          for (var k = 0; k < _slotsBefore; k++) '$_slotPrefix$k',
        ];
    final kept = {
      ..._sessions.values.map((s) => s.appName),
      ..._readSlots().values,
      ?pendingRedirectApp,
    };
    final left = [
      for (final name in names)
        if (!kept.contains(name)) name,
    ];
    await _saveUncleared(left);
    if (left.contains(_defaultSlot)) {
      await _clear(_defaultSlot, _defaultHandles?.storedCopy);
    }
    _clearingLeftCopies = () async {
      for (final name in left) {
        // An app that was closed in this run cannot be opened again: asking a
        // deleted one for its Firestore ends an iPhone app. The next start can.
        // [_retired] also keeps a sign-in of this run off the app opened here,
        // which stays open: it has none of the settings a session needs.
        if (name == _defaultSlot || !_retired.add(name)) continue;
        try {
          final copy = await _copyOf(name);
          await _clear(name, copy);
          // The clearing opened it again, and without the settings that keep a
          // venue tablet from storing anything.
          await _stop(copy);
        } catch (e) {
          debugPrint('left copy of $name not cleared: $e');
        }
      }
    }();
  }

  /// The slots of [clearLeftCopies].
  @visibleForTesting
  Future<void> get leftCopiesCleared => _clearingLeftCopies;

  Future<void> _close(String appName, StoredCopy? copy) async {
    // The default app hosts the relay transport and must outlive any one
    // account; a legacy session there is dropped by sign-out alone.
    if (appName == _defaultSlot) return;
    _retired.add(appName);
    // The clearing opened it again. Android looks through every open Firestore
    // for each call, and one of a deleted app fails the calls of all accounts.
    await _stop(copy);
    final underWay = copy?.underWay;
    if (underWay == null) return _delete(appName);
    // Without a connection that takes up to 30 s, too long for a sign-out. The
    // app is empty by now, and [_retired] keeps every sign-in off it.
    unawaited(underWay.then((_) async {
      await _stop(copy);
      await _delete(appName);
    }));
  }

  Future<void> _delete(String appName) async {
    final custom = _closeApp;
    if (custom != null) return custom(appName);
    try {
      await Firebase.app(appName).delete();
    } catch (e) {
      debugPrint('app close failed: $e');
    }
  }

  /// Revives every persisted slot. A slot whose auth restored a different
  /// user (or none — token revoked, storage cleared) is scrubbed and dropped:
  /// the directory entry survives so the switcher can say "session gone",
  /// but there is no session to serve. A slot that fails to open says nothing
  /// about its session: it stays, and the next start tries again.
  Future<void> restore() async {
    if (!available) return;
    _known.addAll(_readSlots());
    for (final entry in _known.entries.toList()) {
      try {
        final handles = await _open(entry.value);
        final user = await handles.auth.authStateChanges().first;
        if (user?.uid == entry.key) {
          _sessions[entry.key] = AccountSession(
              uid: entry.key, appName: entry.value, handles: handles);
        } else {
          if (user != null) await handles.auth.signOut();
          await _clear(entry.value, handles.storedCopy);
          await _close(entry.value, handles.storedCopy);
          await _forgetSlot(entry.key, entry.value);
        }
      } catch (e) {
        debugPrint('session restore failed for ${entry.key}: $e');
      }
    }
  }

  /// Adopts the DEFAULT app's already-signed-in user as a session — the
  /// migration path for installs from before per-account apps. Their session
  /// cannot move to a slot without re-authenticating, so the default app IS
  /// its slot until that account signs out.
  Future<void> adoptDefault(String uid) async {
    final handles = _defaultHandles;
    if (handles == null || _sessions.containsKey(uid)) return;
    _sessions[uid] =
        AccountSession(uid: uid, appName: _defaultSlot, handles: handles);
    await _saveSlot(uid, _defaultSlot, handles.storedCopy);
    _changes.add(null);
  }

  /// Writes down where [uid] is signed in now. A slot it had before failed to
  /// open at the start, and nobody will ask for it again: the next start
  /// deletes its copy.
  Future<void> _saveSlot(String uid, String appName, StoredCopy? copy) async {
    final slots = Map<String, String>.from(_readSlots());
    final before = slots[uid];
    if (before == appName) {
      _known[uid] = appName;
      return;
    }
    if (before != null && (copy?.hasFiles ?? false)) {
      await _noteUncleared(before);
    }
    slots[uid] = appName;
    await _saveSlots(slots);
    _known[uid] = appName;
  }

  /// Opens a fresh slot for a sign-in. Throws [AccountLimitException] at the
  /// cap and [AuthUnavailableException] where Firebase isn't. A session that
  /// has ended does not count: this may be the sign-in that replaces it.
  Future<PendingSession> begin() async {
    if (!available) {
      throw const AuthUnavailableException(
          'Cloud accounts are not available on this platform.');
    }
    if (_sessions.values.where((s) => !s.hasEnded).length >= maxAccounts) {
      throw AccountLimitException(maxAccounts);
    }
    await _clearingLeftCopies;
    // Never a name this run has already closed: the SDK keeps deleted apps in
    // its registry and hands them back, dead ([_retired]). Nor one that still
    // holds the copy of another account, or a session that failed to open. Nor
    // the one a sign-in on another page comes back to.
    final used = {
      ..._sessions.values.map((s) => s.appName),
      ..._readSlots().values,
      ..._retired,
      ...?_readUncleared(),
      ?_readReserved(),
    };
    var k = 0;
    while (used.contains('$_slotPrefix$k')) {
      k++;
    }
    final appName = '$_slotPrefix$k';
    final handles = await _open(appName);
    // A slot restored from a previous run may still hold the session of an
    // account that was restored dead (or a crashed half sign-in) — scrub
    // before use.
    if (handles.auth.currentUser != null) {
      await handles.auth.signOut();
    }
    return PendingSession(appName: appName, handles: handles);
  }

  /// Re-opens the slot a WEB redirect sign-in was started on, so its result
  /// can be claimed after the page reload destroyed the running app (see
  /// PendingRedirect). The slot was never committed — no uid was known yet —
  /// so [restore] does not revive it; only the app name, written before the
  /// redirect, can find it again. The web SDK keys its pending-redirect state
  /// by app, which is why it has to be THIS app and not a fresh one.
  Future<PendingSession?> reopen(String appName) async {
    if (!available) return null;
    final handles = await _open(appName);
    return PendingSession(appName: appName, handles: handles);
  }

  /// The server's word that a session is over. Every other error says nothing
  /// about the session.
  static const _endedCodes = {
    'user-token-expired',
    'user-disabled',
    'user-not-found',
    'invalid-user-token',
  };

  /// Whether the session of [uid] here is over, by the server's word. False
  /// when there is none, and without an answer.
  Future<bool> isOver(String uid) async {
    final session = _sessions[uid];
    return session != null && await _isOver(session);
  }

  /// Whether [session] is over, by the server's word: the app itself may hear
  /// of it an hour later. Without an answer the session goes on.
  Future<bool> _isOver(AccountSession session) async {
    try {
      if (session.hasEnded) return true;
      await session.auth.currentUser?.getIdToken(true).timeout(patience);
    } on FirebaseAuthException catch (e) {
      if (_endedCodes.contains(e.code)) return true;
      // On Android the plugin loses the code of an ended session. The library
      // signs the user out by itself, and that news may come after the error.
      if (e.code == 'unknown') await _signedOut(session);
    } catch (e) {
      debugPrint('session of ${session.uid} not checked: $e');
    }
    return session.hasEnded;
  }

  /// Waits for the library to sign the user of [session] out, 2 seconds at most.
  Future<void> _signedOut(AccountSession session) async {
    try {
      await session.auth
          .authStateChanges()
          .firstWhere((_) => session.hasEnded)
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  /// Records a successful sign-in on [pending] as [uid]'s session. Signing
  /// into an account that already HAS a live slot keeps the existing one:
  /// two apps holding the same uid would fight over which is "the" session.
  /// A session that has ended makes way, and its stored copy goes with it.
  Future<AccountSession> commit(PendingSession pending, String uid) async {
    final existing = _sessions[uid];
    if (existing != null &&
        !await _isOver(existing) &&
        // Nobody signed it out meanwhile.
        identical(_sessions[uid], existing)) {
      await abandon(pending);
      return existing;
    }
    final over = _sessions[uid];
    final session = AccountSession(
        uid: uid, appName: pending.appName, handles: pending.handles);
    _sessions[uid] = session;
    await _saveSlot(uid, pending.appName, pending.handles.storedCopy);
    if (over == null) {
      _changes.add(null);
    } else {
      await _end(over);
    }
    return session;
  }

  /// A cancelled or failed sign-in: the slot goes back to the shelf.
  Future<void> abandon(PendingSession pending) async {
    try {
      if (pending.auth.currentUser != null) await pending.auth.signOut();
    } catch (_) {}
    await _clear(pending.appName, pending.handles.storedCopy);
    await _close(pending.appName, pending.handles.storedCopy);
  }

  /// Signs [uid] out of ITS instance, deletes what that stored on this device
  /// and forgets the slot. Every other account's session is untouched — that is
  /// the whole point of the slots. Changes the server does not have yet are
  /// lost, see [flush]. Does nothing for an account that has no slot here.
  Future<void> remove(String uid) =>
      _removing[uid] ??= _remove(uid).whenComplete(() {
        // Not returned: it is this very future, which would wait for itself.
        _removing.remove(uid);
      });

  Future<void> _remove(String uid) async {
    final session = _sessions.remove(uid) ?? await _openToRemove(uid);
    if (session == null) return;
    await _end(session);
    await _forgetSlot(uid, session.appName);
  }

  /// Deletes what [session] stored here and closes its app. It must not be in
  /// [_sessions] any more.
  Future<void> _end(AccountSession session) async {
    final copy = session.handles.storedCopy;
    final hasFiles = copy?.hasFiles ?? false;
    if (hasFiles) await _noteUncleared(session.appName);
    // Before the sign-out: listeners that are still there would be refused, and
    // the one for guest tips takes a refusal for the end of the tip page.
    await _stop(copy);
    // On the default app somebody else may be signed in by now: the one who
    // reads the guest tips, and those go on.
    final user = session.auth.currentUser;
    if (session.appName != _defaultSlot ||
        user == null ||
        user.uid == session.uid) {
      try {
        await session.auth.signOut();
      } catch (e) {
        debugPrint('slot sign-out failed: $e');
      }
    }
    await _clear(session.appName, copy);
    // Before the app is closed, so that no screen asks a deleted one.
    _changes.add(null);
    await _close(session.appName, copy);
    if (hasFiles && session.appName == _defaultSlot) _defaultCleared.add(null);
  }

  /// Not when [uid] has signed in again meanwhile, in another slot.
  Future<void> _forgetSlot(String uid, String appName) async {
    if (_known[uid] == appName) _known.remove(uid);
    final slots = Map<String, String>.from(_readSlots());
    if (slots[uid] != appName) return;
    slots.remove(uid);
    await _saveSlots(slots);
  }

  /// The session of [uid] that failed to open at the start, opened after all
  /// to be ended. When that fails again, the next start deletes its copy.
  Future<AccountSession?> _openToRemove(String uid) async {
    final appName = _readSlots()[uid];
    if (appName == null) return null;
    try {
      return AccountSession(
          uid: uid,
          appName: appName,
          handles: await _open(appName).timeout(patience));
    } catch (e) {
      debugPrint('session of $uid not opened to end it: $e');
      if (_defaultHandles?.storedCopy?.hasFiles ?? false) {
        await _noteUncleared(appName);
      }
      await _forgetSlot(uid, appName);
      return null;
    }
  }

  /// The device-wipe path (changing the device kind): every account out. As
  /// with [remove], changes that were not sent before ([flush]) are lost.
  Future<void> removeAll() async {
    for (final uid in {...liveUids, ..._readSlots().keys}) {
      await remove(uid);
    }
  }
}
