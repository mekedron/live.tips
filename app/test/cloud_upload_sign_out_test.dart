import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/features/account/cloud_upload_offer.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/settings/cloud_account_screen.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/profile_move.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/route_depth.dart';

import 'helpers.dart';

/// The account leaves this device while a move into it runs: the app lands on
/// its first screen, nothing on the device is lost, and the artist reads the
/// truth about it.
///
/// Each session has a connection of its own ([_Connection]) that does what
/// fake_cloud_firestore does not: a write waits for its answer, and once the
/// database is stopped the answer never comes.

const _first = kTestAccountId;
const _second = 'acc_second';
const _ana = AuthUser(uid: 'uid_ana', kind: AccountKind.google);
const _ben = AuthUser(uid: 'uid_ben', kind: AccountKind.google);

const _question = 'Move your profiles to this account?';
const _moved = 'Your profiles are in your account now.';
const _revoked = 'This device was signed out of your account';
const _keptOne =
    'Your profile is still on this device. Sign in again to move it.';
const _keptOneRevoked =
    'Your profile is still on this device. You can move it after that.';
const _keptManyRevoked =
    'Your profiles are still on this device. You can move them after that.';

/// Where a move waits for the server.
enum _Step { band, history, secret, confirmation }

/// What the device hears about the write under way when the account leaves.
enum _Answer { none, refused }

class _Connection extends Fake implements FirebaseFirestore {
  _Connection(this.server, this.answer);

  final FakeFirebaseFirestore server;
  final _Answer answer;

  /// The step at which the server lets the move wait.
  _Step? holdAt;
  Completer<void>? held;
  bool stopped = false;

  /// Completes when the internet comes back. Null: it is there.
  Completer<void>? offline;

  /// Every write fails at once, as after a cut-off connection. How many did.
  bool noServer = false;
  int failed = 0;

  Future<void> _reach(_Step step) async {
    if (stopped) {
      // It started again, empty and with nobody signed in.
      if (step == _Step.confirmation) return;
      throw _refused;
    }
    if (noServer) {
      failed++;
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    await offline?.future;
    if (holdAt != step) return;
    await (held = Completer<void>()).future;
  }

  static final _refused = FirebaseException(
      plugin: 'cloud_firestore', code: 'permission-denied');

  void stop() {
    stopped = true;
    final waiting = held;
    if (waiting == null || waiting.isCompleted) return;
    if (holdAt == _Step.confirmation) return waiting.complete();
    if (answer == _Answer.refused) waiting.completeError(_refused);
  }

  @override
  Future<void> waitForPendingWrites() => _reach(_Step.confirmation);

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      _Doc(this, server.doc(path));

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, server.collection(path));

  @override
  WriteBatch batch() => _Batch(this, server.batch());

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) =>
      throw _refused;
}

// Deliberate, like fake_cloud_firestore's own fakes.
// ignore: subtype_of_sealed_class
class _Collection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.db, this.inner);

  final _Connection db;
  final CollectionReference<Map<String, dynamic>> inner;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _Doc(db, inner.doc(path));

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      inner.get(options);

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      inner.snapshots(includeMetadataChanges: includeMetadataChanges);

  @override
  Query<Map<String, dynamic>> orderBy(Object field,
          {bool descending = false}) =>
      inner.orderBy(field, descending: descending);

  @override
  Query<Map<String, dynamic>> limit(int limit) => inner.limit(limit);
}

// ignore: subtype_of_sealed_class
class _Doc extends Fake implements DocumentReference<Map<String, dynamic>> {
  _Doc(this.db, this.inner);

  final _Connection db;
  final DocumentReference<Map<String, dynamic>> inner;

  @override
  String get id => inner.id;

  @override
  String get path => inner.path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(db, inner.collection(path));

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    if (path.contains('/secrets/')) {
      await db._reach(_Step.secret);
    } else if (path.contains('/bands/')) {
      await db._reach(_Step.band);
    }
    await inner.set(data, options);
  }

  @override
  Future<void> update(Map<Object, Object?> data) => inner.update(data);

  @override
  Future<void> delete() => inner.delete();

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    if (db.offline?.isCompleted == false && options?.source == Source.server) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return inner.get(options);
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    final real =
        inner.snapshots(includeMetadataChanges: includeMetadataChanges);
    final offline = db.offline;
    if (offline == null || offline.isCompleted) return real;
    return Stream.multi((out) async {
      StreamSubscription<void>? answers;
      out.onCancel = () => answers?.cancel();
      out.add(_CachedDoc(await inner.get()));
      await offline.future;
      if (out.hasListener) answers = real.listen(out.add);
    });
  }
}

// What the device knows of a document without the server.
// ignore: subtype_of_sealed_class
class _CachedDoc extends Fake
    implements DocumentSnapshot<Map<String, dynamic>> {
  _CachedDoc(this.inner);

  final DocumentSnapshot<Map<String, dynamic>> inner;

  @override
  String get id => inner.id;

  @override
  bool get exists => inner.exists;

  @override
  Map<String, dynamic>? data() => inner.data();

  @override
  SnapshotMetadata get metadata => _FromCache();
}

class _FromCache extends Fake implements SnapshotMetadata {
  @override
  bool get isFromCache => true;

  @override
  bool get hasPendingWrites => false;
}

class _Batch extends Fake implements WriteBatch {
  _Batch(this.db, this.inner);

  final _Connection db;
  final WriteBatch inner;

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      inner.set((document as _Doc).inner, data as Map<String, dynamic>, options);

  @override
  Future<void> commit() async {
    await db._reach(_Step.history);
    await inner.commit();
  }
}

class _Copy implements StoredCopy {
  _Copy(this.db);

  final _Connection db;

  @override
  bool get hasFiles => true;

  @override
  Future<void>? get underWay => null;

  @override
  Future<void> flush() async {}

  @override
  Future<void> stop() async => db.stop();

  @override
  Future<void> clear() async {}
}

class _SlotAuth extends AuthService {
  _SlotAuth(this._mock, this.user) : super(_mock);

  final MockFirebaseAuth _mock;
  final AuthUser user;

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) async {
    await _mock.signInWithCustomToken('t');
    return user;
  }
}

class _Phone {
  _Phone(this.tester, this.answer);

  final WidgetTester tester;
  final _Answer answer;
  final server = FakeFirebaseFirestore();
  final connections = <_Connection>[];
  final secure = FakeSecureStore();
  late final LocalStore local;
  late final ProviderContainer container;

  /// Who signs in next, and where the server lets their move wait.
  AuthUser next = _ana;
  _Step? holdAt;

  /// The next start of the app finds no internet at all.
  bool noServer = false;

  /// What the server says about every account.
  AccountStanding standing = AccountStanding.stands;

  /// The slots of the accounts signed in here.
  var slots = <String, String>{};

  /// The internet of the connections that open next.
  Completer<void>? offline;

  /// Whether a session opens at the start.
  bool opens = true;

  /// With [unfinished] it is a restart: the app was closed during a move of
  /// those into Ana's account.
  Future<void> start({List<String> unfinished = const []}) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    local = await seededStore(bandName: 'Solo Act');
    await local.appendSessionToHistory(
      _first,
      LiveSession(
        id: 'set_1',
        startedAt: DateTime.fromMillisecondsSinceEpoch(1751500000000),
        endedAt: DateTime.fromMillisecondsSinceEpoch(1751500003600),
        currency: 'eur',
        goalMinor: 10000,
        tips: const [],
      ),
    );
    await local.saveRelayJar(
      _first,
      const RelayJar(
        jarId: 'jar_1',
        tipUrl: 'https://live.tips/t/jar_1',
        artistName: 'Solo Act',
        currency: 'eur',
        revolutUsername: 'solo',
        createdAtMs: 1751500000000,
      ),
    );
    await secure.writeRelaySecret(_first, 'jar_secret_1');

    final users = <FirebaseAuth, AuthUser>{};
    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (all) async => slots = Map.of(all),
      openApp: (_) async {
        if (!opens) throw StateError('did not open');
        final auth = MockFirebaseAuth(
            signedIn: unfinished.isNotEmpty && connections.isEmpty && slots.isNotEmpty,
            mockUser: MockUser(uid: next.uid));
        users[auth] = next;
        final db = _Connection(server, answer)
          ..holdAt = holdAt
          ..offline = offline
          ..noServer = noServer;
        connections.add(db);
        return SessionHandles(auth: auth, firestore: db, storedCopy: _Copy(db));
      },
      closeApp: (_) async {},
    );
    if (unfinished.isNotEmpty) {
      if (unfinished.contains(_second)) await addSecond();
      await local.saveCloudUploadPending(_ana.uid, unfinished);
      await local.markCloudUploadOffered(_ana.uid, unfinished);
      if (offline != null) await confirmDetails();
      await sessions.restore();
      await local.saveAccountsDirectory(AccountsDirectory(
        accounts: [
          AppAccount.localProfile(),
          AppAccount(id: _ana.uid, name: 'Ana', kind: _ana.kind),
        ],
        activeAccountId:
            sessions.isAlive(_ana.uid) ? _ana.uid : kLocalAccountId,
      ));
    }
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(secure),
      initialApiKeyProvider.overrideWithValue(null),
      accountSessionsProvider.overrideWithValue(sessions),
      accountStandingProvider
          .overrideWithValue((_) async => standing),
      ownDeviceRevokedProvider.overrideWith((_) => Stream.value(false)),
      ownEntryMissingProvider.overrideWith((_) => Stream.value(false)),
      slotAuthServiceFactoryProvider.overrideWith((_) =>
          (auth) => _SlotAuth(auth as MockFirebaseAuth, users[auth]!)),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        navigatorObservers: [container.read(routeDepthObserverProvider)],
        home: CloudUploadOfferGate(
          child: DeviceSessionGuard(
            child: StripeLeftoversHost(
              child: Scaffold(
                body: Column(children: [
                  Consumer(
                    builder: (context, ref, _) => TextButton(
                      onPressed: () => ref
                          .read(authControllerProvider.notifier)
                          .signInWithGoogle(),
                      child: const Text('sign in'),
                    ),
                  ),
                  Builder(
                    builder: (context) => TextButton(
                      onPressed: () => Navigator.of(context).push(
                          RootBoundRoute<void>(
                              builder: (_) => const CloudAccountScreen())),
                      child: const Text('settings'),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    ));
    await settle();
  }

  /// The window has a spinner, so nothing here waits for the last frame.
  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(String text) async {
    await tester.tap(find.text(text));
    await settle();
  }

  Future<void> signIn([AuthUser user = _ana]) async {
    next = user;
    await tap('sign in');
  }

  /// Ana's account has the details of the first profile from an older move.
  Future<void> confirmDetails() async {
    await server.doc('users/${_ana.uid}/bands/$_first').set({
      'name': 'Solo Act',
      'createdAtMs': 1,
      'relayJar': local.readRelayJar(_first)!.toJson(),
    });
    await local.noteSentDetails(_ana.uid, _first,
        details: local.detailsMark(_first), secret: true);
  }

  Future<void> addSecond() => local.saveAccountsRegistry(AccountsRegistry(
        accounts: [
          ...local.readAccountsRegistry()!.accounts,
          const BandAccount(id: _second, name: 'The Other Band', createdAtMs: 1),
        ],
        activeId: _first,
      ));

  /// "Revoke" on another device.
  void revoke([AuthUser user = _ana]) => unawaited(
      container.read(deletedAccountsProvider).signedOut(user.uid));

  List<String> get here =>
      [for (final band in local.readAccountsRegistry()!.accounts) band.id];

  Future<List<String>> bandsOf(AuthUser user) async => [
        for (final doc
            in (await server.collection('users/${user.uid}/bands').get()).docs)
          doc.id,
      ];

  void expectWhole(String id) {
    expect(here, contains(id));
    expect(local.readRelayJar(id), isNotNull);
    expect(local.readSessionHistory(id), hasLength(1));
    expect(secure.values.values, contains('jar_secret_1'));
  }

  /// The first screen of the app, with nothing on it.
  void expectFirstScreen() {
    expect(find.text('sign in'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(CloudAccountScreen), findsNothing);
    expect(tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
        isFalse);
    expect(container.read(routeDepthProvider), 0);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<_Phone> phone(WidgetTester tester,
      {_Answer answer = _Answer.none, _Step? holdAt}) async {
    final phone = _Phone(tester, answer)..holdAt = holdAt;
    await phone.start();
    return phone;
  }

  /// The two ways into a move.
  final doors = <String, Future<void> Function(_Phone)>{
    'the question': (phone) async {
      await phone.signIn();
      await phone.tap('Move profiles');
    },
    'Settings': (phone) async {
      await phone.signIn();
      await phone.tap('Not now');
      await phone.tap('settings');
      await phone.tap('Move profiles into this account');
      await phone.tap('Move profiles');
    },
  };

  for (final MapEntry(key: door, value: move) in doors.entries) {
    for (final step in _Step.values) {
      for (final answer in _Answer.values) {
        testWidgets(
            '"Revoke" during a move from $door, at the ${step.name}, '
            'answer: ${answer.name}', (tester) async {
          final p = await phone(tester, answer: answer, holdAt: step);
          await move(p);
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          expect(p.connections.last.held, isNotNull);

          p.revoke();
          await p.settle();

          p.expectFirstScreen();
          p.expectWhole(_first);
          expect(find.textContaining(_revoked), findsOneWidget);
          expect(find.textContaining(_keptOneRevoked), findsOneWidget);
          expect(find.textContaining('move your profiles'), findsNothing);
          expect(p.local.readCloudUploadPending(), isNull);
          expect(p.local.accountHasToo(_first), isTrue);
          expect(p.local.accountCopy(_first).spares('jar_1'), isTrue,
              reason: 'the account has the tip page, or may have it');
        });
      }
    }

    testWidgets('the session ends by a sign-out during a move from $door',
        (tester) async {
      final p = await phone(tester, holdAt: _Step.history);
      await move(p);
      unawaited(p.container.read(signOutProvider)());
      await p.settle();
      p.expectFirstScreen();
      p.expectWhole(_first);
      expect(find.text(_keptOne), findsOneWidget);
      expect(find.textContaining(_revoked), findsNothing);
      expect(p.local.readCloudUploadPending(), isNull);
      expect(p.local.accountHasToo(_first), isTrue,
          reason: 'the account may have it, and a deletion here must not '
              'switch off a Stripe payment link that the account uses');
    });

    testWidgets('a normal move from $door', (tester) async {
      final p = await phone(tester);
      await move(p);
      expect(find.text(_moved), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(p.here, isEmpty);
      expect(await p.bandsOf(_ana), contains(_first));
      p.expectFirstScreen();
    });
  }

  testWidgets('a move from Settings into an account with a profile',
      (tester) async {
    final p = await phone(tester);
    await p.server
        .doc('users/${_ana.uid}/bands/acc_cloud')
        .set({'name': 'Cloud', 'createdAtMs': 1});
    await doors['Settings']!(p);
    expect(find.text(_moved), findsOneWidget);
    expect(p.container.read(appStateProvider).accountId, _first);
    p.expectFirstScreen();
  });

  testWidgets(
      'a move from Settings into an account without a profile keeps its window '
      'when the first profile arrives, and opens the profile', (tester) async {
    final p = await phone(tester, holdAt: _Step.history);
    await doors['Settings']!(p);
    expect(p.container.read(appStateProvider).accountId, _first,
        reason: 'the account has its first profile already');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(CloudAccountScreen), findsOneWidget);

    p.connections.last.held!.complete();
    p.connections.last.holdAt = null;
    await p.settle();
    expect(find.text(_moved), findsOneWidget);
    expect(p.here, isEmpty);
    expect(p.container.read(appStateProvider).accountId, _first);
    p.expectFirstScreen();
  });

  group('the app was closed during a move', () {
    Future<_Phone> restart(WidgetTester tester,
        {bool slot = true,
        bool opens = true,
        bool noServer = false,
        _Step? holdAt,
        Completer<void>? offline,
        List<String> bands = const [_first]}) async {
      final p = _Phone(tester, _Answer.none)
        ..offline = offline
        ..noServer = noServer
        ..holdAt = holdAt
        ..slots = {if (slot) _ana.uid: 'acct_slot_0'}
        ..opens = opens;
      await p.start(unfinished: bands);
      return p;
    }

    testWidgets('it goes on', (tester) async {
      final p = await restart(tester);
      expect(p.here, isEmpty);
      expect(await p.bandsOf(_ana), [_first]);
      expect(p.local.readCloudUploadPending(), isNull);
    });

    testWidgets('without internet it waits, and goes on when that is back',
        (tester) async {
      final offline = Completer<void>();
      final p = await restart(tester, offline: offline);
      await tester.pump(const Duration(minutes: 2));
      await p.settle();
      expect(p.local.readCloudUploadPending(), isNotNull);
      p.expectWhole(_first);

      offline.complete();
      await p.settle();
      expect(p.here, isEmpty);
      expect(p.local.readCloudUploadPending(), isNull);
      final sets = await p.server
          .collection('users/${_ana.uid}/bands/$_first/sessions')
          .get();
      expect(sets.docs, hasLength(1));
    });

    testWidgets('it failed, too, and then the account leaves: the next sign-in '
        'asks again', (tester) async {
      final p = await restart(tester, noServer: true);
      expect(p.connections.single.failed, 1);
      expect(p.local.readCloudUploadPending(), isNotNull);
      p.revoke();
      await p.settle();
      expect(p.local.readCloudUploadPending(), isNull);
      p.expectWhole(_first);
      p.noServer = false;
      await p.signIn();
      expect(find.text(_question), findsOneWidget);
      p.expectWhole(_first);
    });

    testWidgets('the account leaves while it waits for the internet',
        (tester) async {
      final offline = Completer<void>();
      final p = await restart(tester, offline: offline);
      expect(p.local.readCloudUploadPending(), isNotNull);
      p.revoke();
      await p.settle();
      p.expectFirstScreen();
      expect(find.textContaining(_keptOneRevoked), findsOneWidget);
      expect(p.local.readCloudUploadPending(), isNull);

      // Nothing goes on when the internet is back.
      offline.complete();
      await p.settle();
      p.expectFirstScreen();
      p.expectWhole(_first);
      final sets = await p.server
          .collection('users/${_ana.uid}/bands/$_first/sessions')
          .get();
      expect(sets.docs, isEmpty);
    });

    /// The artist is on the profiles of this device while the move goes on.
    Future<_Phone> onThisDevice(WidgetTester tester) async {
      final p = await restart(tester, holdAt: _Step.confirmation);
      await p.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
      await p.settle();
      expect(p.container.read(appStateProvider).accountId, _first);
      return p;
    }

    Future<void> moveEnds(_Phone p, {bool listed = true}) async {
      p.connections.last.held!.complete();
      p.connections.last.holdAt = null;
      await p.settle();
      expect(p.local.readCloudUploadPending(), isNull);
      if (!listed) return;
      // What the open app has is what is stored.
      expect([
        for (final band in p.container.read(appStateProvider).accounts) band.id,
      ], p.here);
    }

    testWidgets('a profile created meanwhile stays, and the open one moves',
        (tester) async {
      final p = await onThisDevice(tester);
      final made = await p.container
          .read(appStateProvider.notifier)
          .createFirstBand(name: 'Brand New');
      await moveEnds(p);
      expect(p.here, [made!.id]);
      expect(p.local.readAccountsRegistry()!.activeId, made.id);
      expect(p.container.read(appStateProvider).accountId, made.id);
      expect(find.byType(SnackBar), findsNothing);

      // Nothing the open app writes later brings the other one back.
      final app = p.container.read(appStateProvider.notifier);
      await app.renameBand(p.container.read(accountDataRepositoryProvider),
          made.id, 'Newer');
      expect(p.here, [made.id]);
      expect(p.local.readAccountsRegistry()!.accounts.single.name, 'Newer');
    });

    testWidgets('the open profile moves: it closes, and the artist reads it',
        (tester) async {
      final p = await onThisDevice(tester);
      await moveEnds(p);
      expect(p.here, isEmpty);
      expect(p.container.read(appStateProvider).accountId, isEmpty);
      expect(find.text(_moved), findsOneWidget);
    });

    final set2 = LiveSession(
      id: 'set_2',
      startedAt: DateTime.fromMillisecondsSinceEpoch(1751600000000),
      endedAt: DateTime.fromMillisecondsSinceEpoch(1751600003600),
      currency: 'eur',
      goalMinor: 10000,
      tips: const [],
    );
    final changes = <String, Future<void> Function(_Phone)>{
      'a set was played': (p) => p.local.appendSessionToHistory(_first, set2),
      'a set runs': (p) => p.local.saveActiveSession(_first, set2, null),
      'the name changed': (p) => p.container
          .read(appStateProvider.notifier)
          .renameBand(p.container.read(accountDataRepositoryProvider), _first,
              'New Name'),
      'a setting changed': (p) => p.container
          .read(appStateProvider.notifier)
          .updateBand(p.container
              .read(appStateProvider)
              .band
              .copyWith(lastGoalMinor: 4200)),
      'a payment method changed': (p) => p.local.saveRelayJar(
          _first,
          p.local.readRelayJar(_first)!.copyWith(revolutUsername: 'other')),
    };
    for (final MapEntry(key: what, value: change) in changes.entries) {
      testWidgets('$what meanwhile: the profile stays, and moves the next time',
          (tester) async {
        final p = await onThisDevice(tester);
        await change(p);
        final before = p.local.uploadMark(_first);
        await moveEnds(p);
        expect(p.here, [_first]);
        expect(p.local.uploadMark(_first), before);
        expect(p.local.hasActiveSession(_first), what == 'a set runs');
        expect(p.container.read(appStateProvider).accountId, _first);
        expect(find.text(_moved), findsNothing);
        expect(find.textContaining('Still on this device: '), findsOneWidget);

        // The set ends.
        if (what == 'a set runs') {
          await p.local.appendSessionToHistory(_first, set2);
          await p.local.clearActiveSession(_first);
        }
        final name = p.local.readAccountsRegistry()!.accounts.single.name;
        final settings = p.local.readBandSettings(_first);
        final jar = p.local.readRelayJar(_first)!;
        await p.container
            .read(accountsDirectoryProvider.notifier)
            .setActive(_ana.uid);
        await p.settle();
        expect(find.text(_question), findsOneWidget);
        await p.tap('Move profiles');
        expect(find.text(_moved), findsOneWidget);
        expect(p.here, isEmpty);
        expect(await p.bandsOf(_ana), [_first]);
        final doc = 'users/${_ana.uid}/bands/$_first';
        final band = (await p.server.doc(doc).get()).data()!;
        expect(band['name'], name);
        expect((band['bandSettings'] as Map?)?['lastGoalMinor'],
            settings.lastGoalMinor);
        expect((band['relayJar'] as Map)['revolutUsername'],
            jar.revolutUsername);
        final sets = await p.server.collection('$doc/sessions').get();
        expect(sets.docs.map((d) => d.id),
            what.startsWith('a set ') ? ['set_1', 'set_2'] : ['set_1']);
      });
    }

    for (final account in [false, true]) {
      testWidgets(
          'one of two stays: the app says that, and not that they have moved'
          '${account ? ', with the account open' : ''}', (tester) async {
        final p = await restart(tester,
            holdAt: _Step.confirmation, bands: [_first, _second]);
        await p.local.saveAccountsRegistry(p.local
            .readAccountsRegistry()!
            .withRenamed(_second, 'Late Band'));
        if (!account) {
          await p.container
              .read(accountsDirectoryProvider.notifier)
              .setActive(kLocalAccountId);
          await p.settle();
        }
        await moveEnds(p, listed: !account);
        expect(p.here, [_second]);
        expect(find.text(_moved), findsNothing);
        expect(find.textContaining('Still on this device: Late Band.'),
            findsOneWidget);
      });
    }

    for (final leaves in [false, true]) {
      testWidgets(
          'during a set the message waits until the stage is empty'
          '${leaves ? ', and stays away when the account has left' : ''}',
          (tester) async {
        final p = await restart(tester, holdAt: _Step.confirmation);
        await p.local.saveActiveSession(_first, set2, null);
        final live = p.container.read(liveSessionProvider.notifier);
        // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
        live.state = LiveState(session: set2);
        await moveEnds(p, listed: false);
        expect(find.byType(SnackBar), findsNothing);
        if (leaves) {
          await p.container
              .read(accountsDirectoryProvider.notifier)
              .setActive(kLocalAccountId);
          await p.settle();
        }
        // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
        live.state = null;
        await p.settle();
        expect(find.textContaining('Still on this device: Solo Act.'),
            leaves ? findsNothing : findsOneWidget);
      });
    }

    testWidgets('a new move waits for it, and then moves what is ticked now',
        (tester) async {
      final p = await onThisDevice(tester);
      await p.addSecond();
      await p.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(_ana.uid);
      await p.settle();
      expect(find.text(_question), findsOneWidget);
      await p.tap('Move profiles');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(await p.bandsOf(_ana), [_first], reason: 'it waits');

      p.connections.last.holdAt = null;
      p.connections.last.held!.complete();
      await p.settle();
      expect(find.text(_moved), findsOneWidget);
      expect(await p.bandsOf(_ana), unorderedEquals([_first, _second]));
      expect(p.here, isEmpty);
      expect(p.container.read(appStateProvider).accountId, _second);
      p.expectFirstScreen();
    });

    testWidgets('a new move into another account waits for it: the message '
        'names what went into the first one', (tester) async {
      final p = await onThisDevice(tester);
      await p.addSecond();
      final first = p.connections.last;
      p.holdAt = null;
      await p.signIn(_ben);
      await p.tap('Move 2 profiles');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      first.holdAt = null;
      first.held!.complete();
      await p.settle();
      expect(await p.bandsOf(_ana), [_first]);
      expect(await p.bandsOf(_ben), [_second]);
      expect(p.here, isEmpty);
      expect(find.text(_moved), findsNothing);
      expect(
          find.text('In your other account: Solo Act. An earlier move there '
              'finished first.'),
          findsOneWidget);
    });

    testWidgets('without a session it ends, and the next sign-in asks again',
        (tester) async {
      final p = await restart(tester, slot: false);
      expect(p.local.readCloudUploadPending(), isNull);
      expect(p.local.accountHasToo(_first), isFalse,
          reason: 'nothing was sent');
      p.expectWhole(_first);
      expect(find.byType(SnackBar), findsNothing);

      await p.signIn();
      expect(find.text(_question), findsOneWidget);
    });

    testWidgets('a session that only failed to open: it waits',
        (tester) async {
      final p = await restart(tester, opens: false);
      expect(p.local.readCloudUploadPending()?.uid, _ana.uid);
      p.expectWhole(_first);
    });

    for (final step in _Step.values) {
      testWidgets(
          '"Revoke" cuts it off at the ${step.name}: the artist reads it, and '
          'the next sign-in asks again', (tester) async {
        final p = await restart(tester, holdAt: step);
        expect(p.connections.single.held, isNotNull);
        p.revoke();
        await p.settle();
        p.expectFirstScreen();
        p.expectWhole(_first);
        expect(find.textContaining(_revoked), findsOneWidget);
        expect(find.textContaining(_keptOneRevoked), findsOneWidget);
        expect(p.local.readCloudUploadPending(), isNull);
        expect(p.local.accountHasToo(_first), isTrue);

        p.holdAt = null;
        await p.signIn();
        expect(find.text(_question), findsOneWidget);
      });
    }

    testWidgets('a sign-out cuts it off', (tester) async {
      final p = await restart(tester, holdAt: _Step.history);
      unawaited(p.container.read(signOutProvider)());
      await p.settle();
      p.expectFirstScreen();
      p.expectWhole(_first);
      expect(find.text(_keptOne), findsOneWidget);
    });

    testWidgets('"Revoke" with the device\'s own profiles open says nothing, '
        'also not later', (tester) async {
      final p = await restart(tester, holdAt: _Step.history);
      await p.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
      await p.settle();
      p.revoke();
      await p.settle();
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(MaterialBanner), findsNothing);
      p.expectWhole(_first);
      expect(p.local.accountHasToo(_first), isTrue);
      expect(p.container.read(profileMoveProvider.notifier).takeKept(), isNull);
    });
  });

  // The beats between the server's answer and the end of the move.
  for (var beats = 0; beats < 12; beats++) {
    testWidgets('"Revoke" $beats beats after the server has everything',
        (tester) async {
      final p = await phone(tester, holdAt: _Step.confirmation);
      await doors['the question']!(p);
      p.connections.last.held!.complete();
      for (var i = 0; i < beats; i++) {
        await tester.idle();
      }
      p.revoke();
      await p.settle();
      p.expectFirstScreen();
      final kept = find.textContaining(_keptOneRevoked).evaluate().isNotEmpty;
      if (find.text(_moved).evaluate().isNotEmpty) {
        // The two messages come one after the other.
        await tester.pump(const Duration(seconds: 4));
        await p.settle();
      }
      expect(find.textContaining(_revoked), findsOneWidget);
      expect(await p.bandsOf(_ana), [_first]);
      expect(kept, p.here.contains(_first));
      if (kept) p.expectWhole(_first);
    });
  }

  testWidgets('a write that is never answered does not come back later',
      (tester) async {
    final p = await phone(tester, holdAt: _Step.band);
    await doors['the question']!(p);
    p.revoke();
    await p.settle();
    expect(find.textContaining(_revoked), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Close'));
    await tester.pump(const Duration(minutes: 2));
    await p.settle();
    p.expectFirstScreen();
    p.expectWhole(_first);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(MaterialBanner), findsNothing);
  });

  testWidgets('the account is deleted during the move', (tester) async {
    final p = await phone(tester, holdAt: _Step.history);
    await doors['the question']!(p);
    p.standing = AccountStanding.gone;
    unawaited(
        p.container.read(deletedAccountsProvider).look(suspect: _ana.uid));
    await p.settle();
    p.expectFirstScreen();
    expect(p.here, [_first]);
    expect(p.local.readSessionHistory(_first), hasLength(1));
    expect(p.local.readRelayJar(_first), isNull,
        reason: 'the tip page went with the account');
    expect(find.textContaining('Your account and everything in it are gone'),
        findsOneWidget);
    expect(find.textContaining(_keptOne), findsOneWidget);
    expect(p.local.accountHasToo(_first), isFalse,
        reason: 'there is no account any more');
  });

  testWidgets('several profiles: the message says so', (tester) async {
    final p = await phone(tester, holdAt: _Step.history);
    await p.addSecond();
    await p.signIn();
    await p.tap('Move 2 profiles');
    p.revoke();
    await p.settle();
    p.expectFirstScreen();
    expect(p.here, [_first, _second]);
    expect(find.textContaining(_revoked), findsOneWidget);
    expect(find.textContaining(_keptManyRevoked), findsOneWidget);
  });

  testWidgets('a sign-out without a move says nothing about profiles',
      (tester) async {
    final p = await phone(tester);
    await p.signIn();
    await p.tap('Not now');
    p.revoke();
    await p.settle();
    expect(find.textContaining(_revoked), findsOneWidget);
    expect(find.textContaining('still on this device'), findsNothing);
  });

  group('moving again', () {
    for (final leaves in [false, true]) {
      testWidgets(
          'without internet it waits, '
          '${leaves ? 'and its window goes with the account' : 'and goes on '
              'when that is back'}', (tester) async {
        final p = await phone(tester);
        await p.confirmDetails();
        await p.signIn();
        final offline = p.connections.last.offline = Completer<void>();
        await p.tap('Move profiles');
        await tester.pump(const Duration(minutes: 2));
        await p.settle();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        leaves ? p.revoke() : offline.complete();
        await p.settle();
        p.expectFirstScreen();
        if (leaves) {
          p.expectWhole(_first);
          expect(find.textContaining(_keptOneRevoked), findsOneWidget);
        } else {
          expect(find.text(_moved), findsOneWidget);
          expect(p.here, isEmpty);
        }
      });
    }

    /// A move of both profiles, cut off after the first one's history.
    Future<_Phone> cutOff(WidgetTester tester, {bool signOut = false}) async {
      final p = await phone(tester, holdAt: _Step.secret);
      await p.addSecond();
      await p.signIn();
      await p.tap('Move 2 profiles');
      if (signOut) {
        unawaited(p.container.read(signOutProvider)());
      } else {
        p.revoke();
      }
      await p.settle();
      expect(await p.bandsOf(_ana), [_first],
          reason: 'a copy is in the account already');
      p.holdAt = null;
      return p;
    }

    for (final signOut in [false, true]) {
      testWidgets(
          'after a ${signOut ? 'sign-out' : '"Revoke"'}: the profiles ticked '
          'now move, and the account has each once', (tester) async {
        final p = await cutOff(tester, signOut: signOut);
        await p.signIn();
        expect(find.byType(SnackBar), findsNothing,
            reason: 'what it said is done');
        expect(find.text(_question), findsOneWidget);
        await p.tap('The Other Band');
        await p.tap('Move 1 profile');

        expect(find.text(_moved), findsOneWidget);
        expect(await p.bandsOf(_ana), [_first]);
        final sets = await p.server
            .collection('users/${_ana.uid}/bands/$_first/sessions')
            .get();
        expect(sets.docs.map((d) => d.id), ['set_1']);
        final secret = await p.server
            .doc('users/${_ana.uid}/bands/$_first/secrets/v1')
            .get();
        expect(secret.data()!['relaySecret'], 'jar_secret_1');
        expect(p.here, [_second]);
      });
    }

    testWidgets('only the other profile: the first one stays here',
        (tester) async {
      final p = await cutOff(tester);
      await p.signIn();
      await p.tap('Solo Act');
      await p.tap('Move 1 profile');
      expect(find.text(_moved), findsOneWidget);
      expect(p.here, [_first]);
      p.expectWhole(_first);
    });

    testWidgets('into another account', (tester) async {
      final p = await cutOff(tester);
      await p.signIn(_ben);
      await p.tap('The Other Band');
      await p.tap('Move 1 profile');
      expect(find.text(_moved), findsOneWidget);
      expect(await p.bandsOf(_ben), [_first]);
      expect(p.here, [_second]);
    });
  });

  testWidgets('a profile with an unfinished set stays, and the artist reads it',
      (tester) async {
    final p = await phone(tester);
    await p.addSecond();
    final open = p.local.readSessionHistory(_first).single;
    await p.local.saveActiveSession(_first, open, null);
    await p.signIn();
    await p.tap('Move 2 profiles');
    expect(find.text(_moved), findsNothing);
    expect(find.textContaining('Still on this device: Solo Act.'),
        findsOneWidget);
    expect(p.here, [_first]);
    expect(p.local.hasActiveSession(_first), isTrue);
    expect(p.container.read(appStateProvider).accountId, _second);
    p.expectFirstScreen();
  });

  testWidgets('a server that refuses the secret of the tip page ends the move',
      (tester) async {
    final p = await phone(tester, holdAt: _Step.secret);
    await doors['the question']!(p);
    p.connections.last.held!.completeError(_Connection._refused);
    await p.settle();
    expect(find.textContaining("They are still on this device"), findsOneWidget);
    p.expectWhole(_first);
  });
}
