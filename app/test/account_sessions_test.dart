import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuthException;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';

/// The slot registry itself: N accounts in N apps, each signed out alone,
/// the cap enforced, and dead slots scrubbed at restore.
void main() {
  late Map<String, String> slots;
  late Map<String, SessionHandles> apps;
  late List<String> closed;

  AccountSessions build({int max = 5}) => AccountSessions(
        readSlots: () => slots,
        saveSlots: (next) async => slots = Map.of(next),
        maxAccounts: max,
        openApp: (name) async => apps.putIfAbsent(
          name,
          () => SessionHandles(
            auth: MockFirebaseAuth(),
            firestore: FakeFirebaseFirestore(),
          ),
        ),
        closeApp: (name) async => closed.add(name),
      );

  setUp(() {
    slots = {};
    apps = {};
    closed = [];
  });

  Future<AccountSession> signIn(AccountSessions sessions, String uid) async {
    final pending = await sessions.begin();
    // Stand in for the provider flow: sign a user into the slot's auth.
    await ((pending.auth as MockFirebaseAuth)..mockUser = MockUser(uid: uid))
        .signInWithCustomToken('t');
    return sessions.commit(pending, uid);
  }

  test('two accounts live in two apps; removing one leaves the other', () async {
    final sessions = build();
    final a = await signIn(sessions, 'uid_a');
    final b = await signIn(sessions, 'uid_b');

    expect(a.appName, isNot(b.appName),
        reason: 'each account gets its own FirebaseApp');
    expect(sessions.isAlive('uid_a'), isTrue);
    expect(sessions.isAlive('uid_b'), isTrue);
    expect(slots, {'uid_a': a.appName, 'uid_b': b.appName});

    await sessions.remove('uid_a');
    expect(sessions.isAlive('uid_a'), isFalse);
    expect(sessions.isAlive('uid_b'), isTrue,
        reason: 'signing one account out must not touch the rest');
    expect(a.auth.currentUser, isNull,
        reason: 'the removed slot was actually signed out');
    expect(b.auth.currentUser, isNotNull);
    expect(slots.keys, ['uid_b']);
    expect(closed, [a.appName]);
  });

  test('the cap refuses a sixth account with a typed exception', () async {
    final sessions = build(max: 2);
    await signIn(sessions, 'uid_a');
    await signIn(sessions, 'uid_b');
    expect(sessions.begin, throwsA(isA<AccountLimitException>()));
  });

  test('signing into an account that already has a slot keeps the slot',
      () async {
    final sessions = build();
    final first = await signIn(sessions, 'uid_a');
    final again = await signIn(sessions, 'uid_a');
    expect(again, same(first));
    expect(sessions.sessionFor('uid_a'), same(first));
    expect(sessions.liveUids, ['uid_a']);
    expect(first.auth.currentUser?.uid, 'uid_a');
    expect(closed, ['acct_slot_1']);
  });

  test('a session that ended by itself makes way for the new sign-in',
      () async {
    final sessions = build();
    final b = await signIn(sessions, 'uid_b');
    final first = await signIn(sessions, 'uid_a');
    expect(sessions.isSignedIn('uid_a'), isTrue);
    await first.auth.signOut();
    expect(sessions.isSignedIn('uid_a'), isFalse);

    var told = 0;
    sessions.changes.listen((_) => told++);
    final again = await signIn(sessions, 'uid_a');
    await pumpEventQueue();
    expect(again.appName, isNot(first.appName));
    expect(sessions.sessionFor('uid_a'), same(again));
    expect(sessions.isSignedIn('uid_a'), isTrue);
    expect(told, 1);
    expect(closed, [first.appName]);
    expect(slots, {'uid_a': again.appName, 'uid_b': b.appName});
    expect(b.auth.currentUser, isNotNull);
  });

  group('a session that the app takes for a working one', () {
    late AccountSessions sessions;
    late AccountSession first;
    late _User user;

    Future<void> start() async {
      sessions = build();
      final pending = await sessions.begin();
      user = _User('uid_a');
      await ((pending.auth as MockFirebaseAuth)..mockUser = user)
          .signInWithCustomToken('t');
      first = await sessions.commit(pending, 'uid_a');
    }

    for (final code in [
      'user-token-expired',
      'user-disabled',
      'user-not-found',
      'invalid-user-token',
    ]) {
      test('makes way when the server says $code', () async {
        await start();
        user.renew = () => throw FirebaseAuthException(code: code);
        final again = await signIn(sessions, 'uid_a');
        expect(user.asked, [true]);
        expect(again, isNot(same(first)));
        expect(sessions.sessionFor('uid_a'), same(again));
        expect(again.auth.currentUser?.uid, 'uid_a');
        expect(first.auth.currentUser, isNull);
        expect(slots, {'uid_a': again.appName});
        expect(closed, [first.appName]);
      });
    }

    for (final (name, error) in [
      ('there is no internet',
          FirebaseAuthException(code: 'network-request-failed')),
      ('the server is busy', FirebaseAuthException(code: 'too-many-requests')),
      ('something else fails', StateError('for a moment')),
    ]) {
      test('stays when $name', () async {
        await start();
        user.renew = () => throw error;
        expect(await signIn(sessions, 'uid_a'), same(first));
        expect(user.asked, [true]);
        expect(first.auth.currentUser?.uid, 'uid_a');
        expect(slots, {'uid_a': first.appName});
        expect(closed, isNot(contains(first.appName)));
      });
    }

    test('stays when the server does not answer within 5 seconds', () {
      fakeAsync((async) {
        unawaited(start());
        async.elapse(const Duration(seconds: 1));
        user.renew = () => Completer<String>().future;
        AccountSession? again;
        unawaited(signIn(sessions, 'uid_a').then((s) => again = s));
        async.elapse(const Duration(seconds: 4));
        expect(again, isNull);
        async.elapse(const Duration(seconds: 2));
        expect(again, same(first));
        expect(first.auth.currentUser?.uid, 'uid_a');
      });
    });

    // Android: the plugin loses the code, and the library signs the user out.
    test('makes way when the sign-out comes after an unknown error', () async {
      await start();
      user.renew = () {
        Timer(const Duration(milliseconds: 20), first.auth.signOut);
        throw FirebaseAuthException(code: 'unknown');
      };
      final again = await signIn(sessions, 'uid_a');
      expect(again, isNot(same(first)));
      expect(sessions.isSignedIn('uid_a'), isTrue);
      expect(slots, {'uid_a': again.appName});
      expect(closed, [first.appName]);
    });

    test('stays when no sign-out follows an unknown error in 2 seconds', () {
      fakeAsync((async) {
        unawaited(start());
        async.elapse(const Duration(seconds: 1));
        user.renew = () => throw FirebaseAuthException(code: 'unknown');
        AccountSession? again;
        unawaited(signIn(sessions, 'uid_a').then((s) => again = s));
        async.elapse(const Duration(milliseconds: 1900));
        expect(again, isNull);
        async.elapse(const Duration(milliseconds: 200));
        expect(again, same(first));
        expect(first.auth.currentUser?.uid, 'uid_a');
        expect(slots, {'uid_a': first.appName});
      });
    });

    test('does not come back when it was signed out meanwhile', () async {
      await start();
      final answer = Completer<String>();
      user.renew = () => answer.future;
      final signingIn = signIn(sessions, 'uid_a');
      await pumpEventQueue();
      expect(user.asked, [true]);
      await sessions.remove('uid_a');
      answer.complete('token');
      final again = await signingIn;
      expect(again, isNot(same(first)));
      expect(sessions.isSignedIn('uid_a'), isTrue);
      expect(slots, {'uid_a': again.appName});
    });
  });

  test('a sign-in leaves the app alone that another one comes back to',
      () async {
    // Another tab of the browser is on Google's page.
    String? reserved = 'acct_slot_0';
    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      readReserved: () => reserved,
      openApp: (_) async => SessionHandles(auth: MockFirebaseAuth()),
      closeApp: (name) async => closed.add(name),
    );
    expect((await signIn(sessions, 'uid_a')).appName, 'acct_slot_1');
    reserved = null;
    expect((await signIn(sessions, 'uid_b')).appName, 'acct_slot_0');
  });

  test('an ended session leaves room at the cap, and only one', () async {
    final sessions = build(max: 2);
    final a = await signIn(sessions, 'uid_a');
    await signIn(sessions, 'uid_b');
    await a.auth.signOut();
    await signIn(sessions, 'uid_a');
    expect(sessions.isSignedIn('uid_a'), isTrue);
    expect(sessions.begin, throwsA(isA<AccountLimitException>()));
  });

  test('a closed slot is never re-opened in the same run — a deleted app is '
      'not a free one', () async {
    final sessions = build();
    final pending = await sessions.begin();
    await sessions.abandon(pending);
    expect(closed, [pending.appName]);

    // This test used to assert the opposite — that the next sign-in reuses the
    // freed slot name — and the fake is why it could: `openApp` hands back a
    // brand-new handle for a name that Firebase itself would hand back DEAD.
    // Deleting a FirebaseApp does not remove it from the SDK's registry:
    // `Firebase.app('acct_slot_0')` returns the corpse, and the first query on
    // its Firestore throws `[core/app-deleted]`. Signing out and signing back in
    // — one tap of "Not this account" (#41) — red-screened the whole app.
    final next = await sessions.begin();
    expect(next.appName, isNot(pending.appName));
  });

  test('restore revives live slots and scrubs dead ones', () async {
    // A previous run left two slots; only uid_a's auth still has its user.
    slots = {'uid_a': 'acct_slot_0', 'uid_b': 'acct_slot_1'};
    apps['acct_slot_0'] = SessionHandles(
      auth: MockFirebaseAuth(
          signedIn: true, mockUser: MockUser(uid: 'uid_a')),
      firestore: FakeFirebaseFirestore(),
    );
    apps['acct_slot_1'] = SessionHandles(
      auth: MockFirebaseAuth(), // token revoked / storage cleared
      firestore: FakeFirebaseFirestore(),
    );

    final sessions = build();
    await sessions.restore();

    expect(sessions.isAlive('uid_a'), isTrue);
    expect(sessions.isAlive('uid_b'), isFalse,
        reason: 'a slot that restored no user has no session to serve');
    expect(slots.keys, ['uid_a'],
        reason: 'the dead mapping is forgotten so it is not retried forever');
  });

  test('the unavailable degenerate refuses politely', () {
    final sessions = AccountSessions.unavailable();
    expect(sessions.available, isFalse);
    expect(sessions.isAlive('anyone'), isFalse);
    expect(sessions.begin, throwsA(isA<Object>()));
  });

  group('the stored copy', () {
    late List<String>? uncleared;
    late Map<String, _FakeCopy> copies;
    late List<String> log;
    late Set<String> failing;
    late bool noteFails;

    _FakeCopy copyOf(String name) =>
        copies.putIfAbsent(name, () => _FakeCopy(name, log));

    AccountSessions device({bool hasFiles = true}) => AccountSessions(
          readSlots: () => slots,
          saveSlots: (next) async => slots = Map.of(next),
          readUncleared: () => uncleared,
          saveUncleared: (next) async => noteFails
              ? throw StateError('storage is full')
              : uncleared = List.of(next),
          defaultHandles: SessionHandles(
            auth: apps
                .putIfAbsent(AccountSessions.defaultSlot,
                    () => SessionHandles(auth: MockFirebaseAuth()))
                .auth,
            storedCopy: copyOf(AccountSessions.defaultSlot)
              ..hasFiles = hasFiles,
          ),
          openApp: (name) async => failing.contains(name)
              ? throw StateError('for a moment')
              : SessionHandles(
                  auth: apps
                      .putIfAbsent(
                          name, () => SessionHandles(auth: MockFirebaseAuth()))
                      .auth,
                  storedCopy: copyOf(name)..hasFiles = hasFiles,
                ),
          closeApp: (name) async => log.add('close $name'),
        );

    setUp(() {
      uncleared = [];
      copies = {};
      log = [];
      failing = {};
      noteFails = false;
    });

    /// A device where uid_a is signed in, after a start that could not open its
    /// session.
    Future<AccountSessions> notOpened({List<String>? noted = const []}) async {
      uncleared = noted;
      slots = {'uid_a': 'acct_slot_0'};
      apps['acct_slot_0'] = SessionHandles(
          auth: MockFirebaseAuth(
              signedIn: true, mockUser: MockUser(uid: 'uid_a')));
      copyOf('acct_slot_0');
      failing = {'acct_slot_0'};
      final sessions = device();
      await sessions.restore();
      await sessions.clearLeftCopies();
      await sessions.leftCopiesCleared;
      expect(sessions.isAlive('uid_a'), isFalse);
      expect(sessions.hasSlot('uid_a'), isTrue);
      return sessions;
    }

    for (final (name, noted) in [
      ('any', const <String>[]),
      ('the first', null),
    ]) {
      test('of a session that did not open at $name start stays for the next',
          () async {
        final sessions = await notOpened(noted: noted);
        expect(copies['acct_slot_0']!.files, isTrue);
        expect(slots, {'uid_a': 'acct_slot_0'});
        final b = await signIn(sessions, 'uid_b');
        expect(b.appName, isNot('acct_slot_0'));

        failing = {};
        final next = device();
        await next.restore();
        await next.clearLeftCopies();
        await next.leftCopiesCleared;
        expect(next.appNameFor('uid_a'), 'acct_slot_0');
        expect(copies['acct_slot_0']!.files, isTrue);
      });
    }

    test('of a session that did not open goes once its account has another',
        () async {
      final sessions = await notOpened();
      failing = {};
      final again = await signIn(sessions, 'uid_a');
      expect(again.appName, isNot('acct_slot_0'));
      expect(slots, {'uid_a': again.appName});
      expect(uncleared, ['acct_slot_0']);

      apps[again.appName] = SessionHandles(
          auth: MockFirebaseAuth(
              signedIn: true, mockUser: MockUser(uid: 'uid_a')));
      final next = device();
      await next.restore();
      await next.clearLeftCopies();
      await next.leftCopiesCleared;
      expect(next.isAlive('uid_a'), isTrue);
      expect(copies['acct_slot_0']!.files, isFalse);
      expect(copies[again.appName]!.files, isTrue);
      expect(uncleared, isEmpty);
    });

    test('of a session that did not open goes when its account does', () async {
      final sessions = await notOpened();
      failing = {};
      await sessions.remove('uid_a');
      expect(copies['acct_slot_0']!.files, isFalse);
      expect(apps['acct_slot_0']!.auth.currentUser, isNull);
      expect(slots, isEmpty);
      expect(uncleared, isEmpty);
    });

    test('and at the next start when it still does not open', () async {
      final sessions = await notOpened();
      await sessions.remove('uid_a');
      expect(slots, isEmpty);
      expect(uncleared, ['acct_slot_0']);

      failing = {};
      final next = device();
      await next.restore();
      await next.clearLeftCopies();
      await next.leftCopiesCleared;
      expect(copies['acct_slot_0']!.files, isFalse);
    });

    test('an app opened only for the clearing does not run on', () async {
      uncleared = ['acct_slot_0'];
      final sessions = device();
      await sessions.clearLeftCopies();
      await sessions.leftCopiesCleared;
      expect(log, ['clear acct_slot_0', 'stop acct_slot_0']);
    });

    test('the end of a session is told before its app is closed', () async {
      final sessions = device();
      final a = (await signIn(sessions, 'uid_a')).appName;
      await pumpEventQueue();
      sessions.changes.listen((_) => log.add('told'));
      await sessions.remove('uid_a');
      expect(log.indexOf('told'), greaterThan(log.indexOf('clear $a')));
      expect(log.indexOf('told'), lessThan(log.indexOf('close $a')));
    });

    test('goes with the sign-out, stopped first and before the app', () async {
      final sessions = device();
      final a = (await signIn(sessions, 'uid_a')).appName;
      final b = (await signIn(sessions, 'uid_b')).appName;
      copies[a]!.running = copies[b]!.running = true;

      await sessions.remove('uid_a');

      expect(log, ['stop $a', 'clear $a', 'stop $a', 'close $a'],
          reason: 'the clearing opens it, and the app may not go before it');
      expect(copies[a]!.files, isFalse);
      expect(copies[b]!.files, isTrue, reason: 'the other account keeps its own');
      expect(copies[b]!.running, isTrue);
      expect(uncleared, isEmpty);
    });

    test('is noted before the clearing, so a killed app finishes it', () async {
      final sessions = device();
      final a = (await signIn(sessions, 'uid_a')).appName;
      final noted = <List<String>>[];
      copies[a]!.onStop = () => noted.add(List.of(uncleared!));
      await sessions.remove('uid_a');
      expect(noted.first, [a]);
      expect(uncleared, isEmpty);
    });

    test('a screen that starts it again does not save it', () async {
      final sessions = device();
      final a = (await signIn(sessions, 'uid_a')).appName;
      copies[a]!
        ..running = true
        ..restarts = 1;
      await sessions.remove('uid_a');
      expect(copies[a]!.files, isFalse);
      expect(uncleared, isEmpty);
    });

    test('a failed clearing ends the session, and the next start tries again',
        () async {
      final sessions = device();
      final a = (await signIn(sessions, 'uid_a')).appName;
      copies[a]!.broken = true;
      await sessions.remove('uid_a');
      expect(sessions.isAlive('uid_a'), isFalse);
      expect(slots, isEmpty);
      expect(uncleared, [a]);

      final stillBroken = device();
      await stillBroken.clearLeftCopies();
      final next = await signIn(stillBroken, 'uid_b');
      expect(next.appName, isNot(a),
          reason: 'nobody may get the copy of somebody else');

      copies[a]!.broken = false;
      final later = device();
      await later.restore();
      await later.clearLeftCopies();
      await later.leftCopiesCleared;
      expect(copies[a]!.files, isFalse);
      expect(uncleared, isEmpty);
    });

    test('from before the clearing goes at the first start, once', () async {
      uncleared = null;
      slots = {'uid_a': 'acct_slot_1'};
      void signedIn() => apps['acct_slot_1'] = SessionHandles(
          auth: MockFirebaseAuth(
              signedIn: true, mockUser: MockUser(uid: 'uid_a')));
      signedIn();
      final sessions = device();
      await sessions.restore();
      await sessions.clearLeftCopies(pendingRedirectApp: 'acct_slot_2');
      await sessions.leftCopiesCleared;

      expect(copies[AccountSessions.defaultSlot]!.files, isFalse);
      expect(copies['acct_slot_0']!.files, isFalse);
      expect(copies['acct_slot_1']!.files, isTrue, reason: 'signed in');
      expect(copies.containsKey('acct_slot_2'), isFalse,
          reason: 'a sign-in waits for its return there');
      expect(uncleared, isEmpty);
      expect(log.where((l) => l.startsWith('close')), isEmpty);
      final fresh = await signIn(sessions, 'uid_b');
      expect(copies[fresh.appName]!.files, isTrue,
          reason: 'not an app that was opened only to be cleared');
      await sessions.remove('uid_b');

      log.clear();
      signedIn();
      final next = device();
      await next.restore();
      await next.clearLeftCopies();
      await next.leftCopiesCleared;
      expect(log, isEmpty);
    });

    test('of an account on the default app stays while it is signed in, and '
        'its end is told', () async {
      uncleared = null;
      final sessions = device();
      await sessions.adoptDefault('uid_old');
      await sessions.clearLeftCopies();
      final copy = copies[AccountSessions.defaultSlot]!;
      expect(copy.files, isTrue);

      var told = 0;
      sessions.defaultCleared.listen((_) => told++);
      await sessions.remove('uid_old');
      await pumpEventQueue();
      expect(copy.files, isFalse);
      expect(log.where((l) => l.startsWith('close ${AccountSessions.defaultSlot}')),
          isEmpty);
      expect(told, 1);
    });

    test('of a session that ended by itself goes with the next sign-in, and '
        'the new one stays', () async {
      final sessions = device();
      final first = await signIn(sessions, 'uid_a');
      final a = first.appName;
      copies[a]!.running = true;
      final noted = <List<String>>[];
      copies[a]!.onStop = () => noted.add(List.of(uncleared!));
      await first.auth.signOut();
      final again = await signIn(sessions, 'uid_a');

      expect(log, ['stop $a', 'clear $a', 'stop $a', 'close $a']);
      expect(noted.first, [a], reason: 'a killed app finishes it');
      expect(copies[a]!.files, isFalse);
      expect(copies[again.appName]!.files, isTrue);
      expect(uncleared, isEmpty);
    });

    /// uid_old is signed in on the default app.
    Future<(AccountSessions, MockFirebaseAuth, _User)> onDefault() async {
      final sessions = device();
      final user = _User('uid_old');
      final auth = apps[AccountSessions.defaultSlot]!.auth as MockFirebaseAuth
        ..mockUser = user;
      await auth.signInWithCustomToken('t');
      await sessions.adoptDefault('uid_old');
      expect(sessions.isSignedIn('uid_old'), isTrue);
      return (sessions, auth, user);
    }

    /// The session of uid_old ended, and the one who reads the guest tips is
    /// signed in there now.
    Future<(AccountSessions, MockFirebaseAuth)> guestOnDefault() async {
      final (sessions, auth, _) = await onDefault();
      await auth.signOut();
      auth.mockUser = MockUser(uid: 'uid_guest', isAnonymous: true);
      await auth.signInAnonymously();
      expect(sessions.isSignedIn('uid_old'), isFalse);
      return (sessions, auth);
    }

    test('of a session on the default app that only the server knows to be over '
        'goes, and guest tips go on', () async {
      final (sessions, auth, user) = await onDefault();
      user.renew = () => throw FirebaseAuthException(code: 'user-disabled');
      var told = 0;
      sessions.defaultCleared.listen((_) => told++);
      final again = await signIn(sessions, 'uid_old');
      await pumpEventQueue();
      expect(again.appName, isNot(AccountSessions.defaultSlot));
      expect(slots, {'uid_old': again.appName});
      expect(auth.currentUser, isNull,
          reason: 'the app stays open, and the next start would find it there');
      expect(copies[AccountSessions.defaultSlot]!.files, isFalse);
      expect(log.where((l) => l.startsWith('close')), isEmpty);
      expect(told, 1, reason: 'an open tip feed has to listen again');
    });

    test('of an ended account goes with it, and guest tips go on', () async {
      final (sessions, auth) = await guestOnDefault();
      await sessions.remove('uid_old');
      expect(auth.currentUser?.uid, 'uid_guest');
      expect(copies[AccountSessions.defaultSlot]!.files, isFalse);
      expect(slots, isEmpty);
    });

    test('goes, and the new sign-in stays, when the note of it fails',
        () async {
      final sessions = device();
      final first = await signIn(sessions, 'uid_a');
      await first.auth.signOut();
      noteFails = true;
      final again = await signIn(sessions, 'uid_a');
      expect(sessions.sessionFor('uid_a'), same(again));
      expect(sessions.isSignedIn('uid_a'), isTrue);
      expect(slots, {'uid_a': again.appName});
      expect(copies[first.appName]!.files, isFalse);
      expect(log.last, 'close ${first.appName}');
    });

    test('of an ended session on the default app goes, and guest tips go on',
        () async {
      final (sessions, auth) = await guestOnDefault();

      var told = 0;
      sessions.defaultCleared.listen((_) => told++);
      final again = await signIn(sessions, 'uid_old');
      await pumpEventQueue();
      expect(again.appName, isNot(AccountSessions.defaultSlot));
      expect(slots, {'uid_old': again.appName});
      expect(copies[AccountSessions.defaultSlot]!.files, isFalse);
      expect(copies[again.appName]!.files, isTrue);
      expect(log.where((l) => l.startsWith('close')), isEmpty);
      expect(auth.currentUser?.uid, 'uid_guest');
      expect(told, 1, reason: 'an open tip feed has to listen again');
    });

    test('a slot that was closed in this run is left to the next start',
        () async {
      uncleared = null;
      slots = {'uid_a': 'acct_slot_0'};
      final sessions = device();
      await sessions.restore();
      expect(
          log, ['clear acct_slot_0', 'stop acct_slot_0', 'close acct_slot_0']);

      await sessions.clearLeftCopies();
      await sessions.leftCopiesCleared;
      expect(log.where((l) => l.endsWith(' acct_slot_0')),
          ['clear acct_slot_0', 'stop acct_slot_0', 'close acct_slot_0'],
          reason: 'a deleted app must not be opened again');
      expect(uncleared, ['acct_slot_0']);
    });

    test('of a session that died goes at the start', () async {
      slots = {'uid_a': 'acct_slot_0'};
      final sessions = device();
      await sessions.restore();
      expect(copies['acct_slot_0']!.files, isFalse);
      expect(slots, isEmpty);
    });

    test('does not exist on the web, where nothing is opened for it', () async {
      uncleared = null;
      final sessions = device(hasFiles: false);
      await sessions.clearLeftCopies();
      await sessions.leftCopiesCleared;
      final a = (await signIn(sessions, 'uid_a')).appName;
      await sessions.remove('uid_a');
      expect(copies.keys, {AccountSessions.defaultSlot, a});
      expect(log.where((l) => l.startsWith('clear')), isEmpty);
    });

    test('the app is deleted only when nothing of it runs any more', () async {
      final sessions = device();
      await signIn(sessions, 'uid_a');
      final copy = copies.values.last;
      final running = Completer<void>();
      copy.underWay = running.future;

      await sessions.remove('uid_a');
      expect(copy.files, isFalse, reason: 'the sign-out does not wait');
      expect(log.where((l) => l.startsWith('close')), isEmpty);
      // Its name stays taken meanwhile.
      await signIn(sessions, 'uid_b');
      expect(copies.values.last, isNot(same(copy)));

      running.complete();
      await pumpEventQueue();
      expect(log.where((l) => l.startsWith('close')), ['close ${copy.name}']);
    });

    test('unsent changes get a few seconds, not more', () {
      fakeAsync((async) {
        final sessions = device();
        unawaited(signIn(sessions, 'uid_a'));
        async.flushMicrotasks();
        copies.values.last.offline = true;
        var done = false;
        unawaited(sessions.flush('uid_a').then((_) => done = true));
        async.elapse(const Duration(seconds: 4));
        expect(done, isFalse);
        async.elapse(const Duration(seconds: 2));
        expect(done, isTrue);
      });
    });
  });
}

// ignore: must_be_immutable
class _User extends MockUser {
  _User(String uid) : super(uid: uid);

  /// What the server answers when the sign-in is renewed.
  Future<String> Function() renew = () async => 'token';

  /// Each question, and whether it went to the server.
  final asked = <bool>[];

  @override
  Future<String> getIdToken([bool forceRefresh = false]) async {
    asked.add(forceRefresh);
    return renew();
  }
}

/// Like the real one: only a stopped instance can be cleared, and any use
/// starts it again.
class _FakeCopy implements StoredCopy {
  _FakeCopy(this.name, this.log);

  final String name;
  final List<String> log;
  bool files = true;
  bool running = false;
  bool broken = false;
  bool offline = false;

  /// How often somebody starts it again right after a stop.
  int restarts = 0;
  void Function()? onStop;

  @override
  Future<void>? underWay;

  @override
  bool hasFiles = true;

  @override
  Future<void> flush() => offline ? Completer<void>().future : Future.value();

  @override
  Future<void> stop() async {
    onStop?.call();
    log.add('stop $name');
    running = restarts-- > 0;
  }

  @override
  Future<void> clear() async {
    log.add('clear $name');
    if (running || broken) throw StateError('failed-precondition');
    files = false;
  }
}
