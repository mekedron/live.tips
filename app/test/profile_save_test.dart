import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/firestore_redialer.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/domain/profile_save.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/widgets/profile_switcher.dart';
import 'package:live_tips/widgets/sign_in_sheet.dart';
import 'package:live_tips/features/first_start/open_profile_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/save/home_screen_step.dart';
import 'package:live_tips/features/save/saved_profiles_screen.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/add_device_screen.dart';
import 'package:live_tips/features/stripe/stripe_move_card.dart';
import 'package:live_tips/features/save/save_cards.dart';
import 'package:live_tips/state/add_phone_next.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/profile_save.dart';
import 'package:live_tips/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// "Save your profile": what the artist sees, and that no failure loses
/// anything. The whole app runs. Only the account's database can break.

const _uid = 'uid_test';
const _luna = 'acc_luna';
const _casey = AuthUser(
  uid: _uid,
  kind: AccountKind.google,
  displayName: 'Casey',
  email: 'casey@example.com',
  providers: [AccountKind.google],
);
const _question = 'Move your profiles to this account?';

FirebaseException _error(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

/// The account's database, which can be out of reach.
class _Cloud extends Fake implements FirebaseFirestore {
  final inner = FakeFirebaseFirestore();

  /// Thrown by whatever asks for the account's profiles.
  Object? broken;

  /// Thrown once the profiles have arrived, before the app hears of it.
  Object? brokenAfter;

  /// A transaction does not reach the server, or its answer gets lost.
  Object? lostRequest;
  Object? lostAnswer;

  /// Writes are not confirmed until this completes. Firestore throws nothing
  /// then.
  Completer<void>? silence;

  /// How often the app asked for the account's profiles.
  int asked = 0;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    if (path == 'users') {
      asked++;
      if (broken case final error?) throw error;
    }
    return inner.collection(path);
  }

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) {
    if (path.contains('/bands/')) {
      if (broken case final error?) throw error;
    }
    return inner.doc(path);
  }

  @override
  WriteBatch batch() => inner.batch();

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) async {
    if (lostRequest case final error?) throw error;
    final result = await inner
        .runTransaction((tx) => transactionHandler(_Transaction(tx)));
    if (lostAnswer case final error?) throw error;
    return result;
  }

  @override
  Future<void> waitForPendingWrites() async {
    if (brokenAfter case final error?) throw error;
    await silence?.future;
  }

  Future<Map<String, dynamic>> band([String id = _luna]) async =>
      (await inner.doc('users/$_uid/bands/$id').get()).data()!;

  /// Another phone changes profile [id], [at] or now.
  Future<void> elsewhere(Map<String, Object> data,
          {String id = _luna, int? at}) =>
      inner.doc('users/$_uid/bands/$id').update({
        ...data,
        'updatedAtMs': at ?? DateTime.now().millisecondsSinceEpoch + 60000,
      });

  Future<List<String>> bands() async => [
        for (final doc in (await inner.collection('users/$_uid/bands').get()).docs)
          doc.id,
      ];
}

/// A phone whose app is closed at the moment the note about a sent profile goes.
class _ClosedStore extends LocalStore {
  _ClosedStore(super.prefs);
  @override
  Future<void> clearSentProfile(String bandId) async {
    await super.clearSentProfile(bandId);
    await Completer<void>().future;
  }
}

/// The fake merges a map into the one that is there. Firestore's `update` puts
/// it in its place, and its `set` listens to [SetOptions].
class _Transaction extends Fake implements Transaction {
  _Transaction(this.inner);
  final Transaction inner;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
          DocumentReference<T> documentReference) =>
      inner.get(documentReference);

  @override
  Transaction update(
      DocumentReference documentReference, Map<Object, Object?> data) {
    for (final MapEntry(:key, :value) in data.entries) {
      if (value is Map) {
        inner.update(documentReference, {key: FieldValue.delete()});
      }
    }
    inner.update(documentReference, data);
    return this;
  }

  @override
  Transaction set<T>(DocumentReference<T> documentReference, T data,
      [SetOptions? options]) {
    unawaited(documentReference.set(data, options));
    return this;
  }
}

class _NoRedial extends Fake implements FirestoreRedialer {
  @override
  VoidCallback? onRedialed;
  @override
  void lost([VoidCallback? warn]) {}
  @override
  void back() {}
  @override
  void dispose() {}
}

/// An account that says no to a sign-in which another one has.
class _TakenAuth extends FakeAuthService {
  _TakenAuth({super.user, required this.code});
  final String code;
  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) async =>
      throw FirebaseException(plugin: 'firebase_auth', code: code);
}

RelayJar _page(String id, String name,
        {String? revolut = 'lunaray', String? box}) =>
    RelayJar(
      jarId: 'jar_$id',
      tipUrl: 'https://tip.live.tips/t/jar_$id',
      artistName: name,
      currency: 'eur',
      revolutUsername: revolut,
      mobilepayBoxId: box,
      createdAtMs: 1,
    );

Future<LocalStore> _phone({bool ready = true}) async {
  final local = await seededStore(accountId: _luna, bandName: 'Luna Ray');
  if (ready) await local.saveRelayJar(_luna, _page(_luna, 'Luna Ray'));
  return local;
}

Future<void> _saved(_Cloud cloud, String id, String name,
        {Map<String, dynamic> more = const {}}) =>
    cloud.inner.doc('users/$_uid/bands/$id').set({
      'name': name,
      'createdAtMs': 5,
      'relayJar': _page(id, name).toJson(),
      'hadPaymentMethod': true,
      ...more,
    });

/// Nobody has used the app on this phone yet.
Future<LocalStore> _newPhone() async {
  SharedPreferences.setMockInitialValues({});
  final local = LocalStore(await SharedPreferences.getInstance());
  await acceptCurrentTerms(local);
  await readAllNews(local);
  return local;
}

typedef _App = ({
  ProviderContainer container,
  LocalStore local,
  FakeAuthService auth,
  _Cloud cloud,
});

Future<_App> _start(
  WidgetTester tester, {
  LocalStore? local,
  _Cloud? cloud,
  FakeAuthService? auth,
  NewFlow release = NewFlow.everyone,
  Size size = const Size(390, 844),
  bool phoneBrowser = false,
  bool apple = true,
  FakeCallables? calls,
  FakeSecureStore? secure,
  double textScale = 1,
  BridgeResponse? bridge,
  String? stripeKey,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  local ??= await _phone();
  cloud ??= _Cloud();
  auth ??= FakeAuthService(nextUser: _casey);
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(local),
    secureStoreProvider.overrideWithValue(secure ?? FakeSecureStore()),
    initialApiKeyProvider.overrideWithValue(stripeKey),
    newFlowReleaseProvider.overrideWithValue(release),
    authServiceProvider.overrideWithValue(auth),
    firestoreProvider.overrideWithValue(cloud),
    firestoreRedialerFactoryProvider.overrideWithValue((_) => _NoRedial()),
    relayClientProvider.overrideWithValue(fakeRelayClient(
        calls ?? FakeCallables({'updateJarProfile': (_) => const {}}))),
    stageCapabilityProvider.overrideWithValue(false),
    suggestsHomeScreenProvider.overrideWithValue(phoneBrowser),
    homeScreenIsAppleProvider.overrideWithValue(apple),
    webRedirectSignInProvider.overrideWithValue(bridge != null),
    bridgeResponseProvider.overrideWithValue(bridge),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: const LiveTipsApp(),
  ));
  await _wait(tester);
  return (container: container, local: local, auth: auth, cloud: cloud);
}

/// A spinner never settles.
Future<void> _wait(WidgetTester tester, [int seconds = 2]) async {
  for (var i = 0; i < seconds * 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tap(WidgetTester tester, String text) async {
  if (find.text(text).evaluate().isEmpty) {
    await tester.scrollUntilVisible(find.text(text), 200,
        scrollable: find.byType(Scrollable).hitTestable().first);
  }
  final target = find.text(text).last;
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await _wait(tester);
}

Future<void> _save(WidgetTester tester) async {
  await _tap(tester, 'Save it');
  await _tap(tester, 'Sign in with Google');
}

/// The app is closed, and opened again on the same phone.
Future<_App> _restart(WidgetTester tester, _App app,
    {NewFlow release = NewFlow.everyone}) async {
  await tester.pumpWidget(const SizedBox());
  app.container.dispose();
  return _start(tester,
      local: app.local, cloud: app.cloud, auth: app.auth, release: release);
}

/// Ends the app in the middle of a move, which goes on trying.
Future<void> _close(WidgetTester tester, _App app) async {
  await tester.pumpWidget(const SizedBox());
  app.container.dispose();
  await tester.pump(const Duration(seconds: 15));
}

/// The profile goes only after the artist has typed the word.
void _expectToType(WidgetTester tester) => expect(
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Delete'))
        .onPressed,
    isNull);

void _expectOnPhone(_App app) {
  expect(app.container.read(accountsDirectoryProvider).active.isLocal, isTrue);
  expect(app.container.read(appStateProvider).accountId, _luna);
  expect(app.local.readRelayJar(_luna)?.jarId, 'jar_$_luna');
  expect(app.local.bandsWorthKeeping().map((b) => b.id), contains(_luna));
}

void _expectNoAccount(_App app) =>
    expect(app.container.read(accountsDirectoryProvider).active.isLocal, isTrue);

Future<void> _expectSaved(_App app) async {
  expect(await app.cloud.bands(), contains(_luna));
  expect(app.container.read(accountsDirectoryProvider).activeAccountId, _uid);
  expect(app.container.read(appStateProvider).accountId, _luna);
  expect(app.container.read(appStateProvider).relayJar?.jarId, 'jar_$_luna');
  expect(app.local.readAccountsRegistry()!.accounts, isEmpty);
  expect(app.local.readProfileSave(), isNull);
}

Tip _tip(String id, int amountMinor) => Tip.relayTip(
    amountMinor: amountMinor,
    currency: 'eur',
    method: TipMethod.revolut,
    ts: DateTime.now().millisecondsSinceEpoch,
    serial: 0,
    relayId: id);

LiveSession _set(String id) => LiveSession(
    id: id, startedAt: DateTime(2026, 12, 29), goalMinor: 100, currency: 'eur')
  ..endedAt = DateTime(2026, 12, 29, 1);

void main() {
  // Rows of Home and Settings overflow in the test font.
  setUpAll(() async {
    for (final (family, file) in [
      ('Outfit', 'Outfit-700'),
      ('Noto Sans', 'NotoSans-Regular'),
    ]) {
      await (FontLoader(family)
            ..addFont(rootBundle.load('assets/fonts/$file.ttf')))
          .load();
    }
  });

  testWidgets('one sign-in saves the profile, and nothing is asked',
      (tester) async {
    final app = await _start(tester);
    expect(
        find.text('It is only on this phone now. Save it, and you also see '
            'tips that come when you are not live.'),
        findsOneWidget);
    await _save(tester);

    await _expectSaved(app);
    expect(find.text('Your profile is saved'), findsOneWidget);
    expect(find.text(_question), findsNothing);
    expect(find.textContaining('Luna Ray'), findsWidgets);
    expect(find.text('Save your profile'), findsNothing);

    await tester.tap(find.byTooltip('Close'));
    await _wait(tester);
    expect(find.text('Your profile is saved'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (how, leave) in <(String, Future<void> Function(_App))>[
    (
      'the account was deleted',
      (app) => app.container.read(leaveAccountProvider)(_uid)
    ),
    (
      'the artist went to "On this device"',
      (app) => app.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId)
    ),
  ]) {
    testWidgets('$how: a new profile is not said to be saved', (tester) async {
      final app = await _start(tester);
      await _save(tester);
      expect(find.text('Your profile is saved'), findsOneWidget);

      await leave(app);
      await _wait(tester);
      final state = app.container.read(appStateProvider.notifier);
      final next = (await state.createFirstBand(name: 'Second Act'))!;
      await state.setRelayJar(
          app.container.read(accountDataRepositoryProvider),
          next.id,
          _page(next.id, 'Second Act'),
          'secret');
      await _wait(tester);
      expect(app.container.read(appStateProvider).accountId, next.id);
      expect(app.container.read(appStateProvider).connected, isTrue);
      expect(find.text('Your profile is saved'), findsNothing);
      expect(find.text('Save your profile'), findsOneWidget);
      expect(await app.cloud.bands(), isNot(contains(next.id)));
    });
  }

  group('the connection is cut between the sign-in and the move', () {
    testWidgets('the profile stays usable, and the internet brings it on',
        (tester) async {
      final cloud = _Cloud()..broken = _error('unavailable');
      final app = await _start(tester, cloud: cloud);
      await _save(tester);

      expect(find.text('Waiting for the internet'), findsOneWidget);
      await _tap(tester, 'Do this later');
      expect(find.text('Your profile is not saved yet'), findsOneWidget);
      _expectOnPhone(app);
      // Everything works as before: the set starts.
      await app.container
          .read(liveSessionProvider.notifier)
          .start(goalMinor: 1000);
      await _wait(tester);
      expect(app.container.read(liveSessionProvider), isNotNull);

      cloud.broken = null;
      unawaited(app.container.read(profileSaveProvider.notifier).goOn());
      await _wait(tester);
      // The profile does not leave in the middle of a set.
      _expectOnPhone(app);

      await app.container.read(liveSessionProvider.notifier).stop();
      await _wait(tester);
      await _expectSaved(app);
      final sets =
          await cloud.inner.collection('users/$_uid/bands/$_luna/sessions').get();
      expect(sets.docs, hasLength(1));
    });

    testWidgets('it goes on by itself while the app is open', (tester) async {
      final cloud = _Cloud()..broken = _error('unavailable');
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      cloud.broken = null;
      await _wait(tester, 12);
      await _expectSaved(app);
      expect(find.byType(SavedProfilesScreen), findsNothing);
      expect(find.text('Your profile is saved'), findsOneWidget);
    });

    testWidgets('a restart in that state goes on, too', (tester) async {
      final cloud = _Cloud()..broken = _error('unavailable');
      var app = await _start(tester, cloud: cloud);
      await _save(tester);

      app = await _restart(tester, app);
      _expectOnPhone(app);
      expect(find.text('Your profile is not saved yet'), findsOneWidget);
      expect(find.text('Save your profile'), findsNothing);

      cloud.broken = null;
      app = await _restart(tester, app);
      await _expectSaved(app);
    });

    testWidgets('Firestore says nothing at all', (tester) async {
      final cloud = _Cloud()..silence = Completer();
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      expect(find.text('Saving your profile…'), findsOneWidget);
      await _wait(tester, 13);
      expect(find.text('Your profile is not saved yet'), findsOneWidget);
      _expectOnPhone(app);
      cloud.silence!.complete();
      await _wait(tester);
      await _expectSaved(app);
    });

    testWidgets('with the switch off meanwhile the profile stays on the phone',
        (tester) async {
      final cloud = _Cloud()..broken = _error('unavailable');
      var app = await _start(tester, cloud: cloud);
      await _save(tester);
      cloud.broken = null;
      app = await _restart(tester, app, release: NewFlow.off);
      _expectOnPhone(app);
      expect(await cloud.bands(), isEmpty);
      expect(find.text(_question), findsNothing);
    });
  });

  testWidgets('three failures that are not the connection', (tester) async {
    final cloud = _Cloud();
    final app = await _start(tester, cloud: cloud);
    cloud.brokenAfter = _error('permission-denied');
    await _save(tester);
    expect(find.text('Saving your profile…'), findsOneWidget,
        reason: 'one failure is no news');
    await _wait(tester, 22);
    expect(find.text('We could not save your profile'), findsOneWidget);
    _expectOnPhone(app);

    // "Not now" takes the card away until the next try.
    await _tap(tester, 'Not now');
    expect(find.text('We could not save your profile'), findsNothing);
    expect(find.text('Save your profile'), findsNothing);
    unawaited(app.container.read(profileSaveProvider.notifier).goOn());
    await _wait(tester, 22);
    await tester.pump();

    cloud.brokenAfter = null;
    unawaited(app.container.read(profileSaveProvider.notifier).goOn());
    await _wait(tester);
    await _expectSaved(app);
  });

  testWidgets('"Try again" after three failures saves it', (tester) async {
    final cloud = _Cloud();
    final app = await _start(tester, cloud: cloud);
    cloud.brokenAfter = _error('permission-denied');
    await _save(tester);
    await _wait(tester, 22);
    cloud.brokenAfter = null;
    await _tap(tester, 'Try again');
    await _expectSaved(app);
  });

  group('the move was cut off after the profile had reached the account', () {
    testWidgets('it is not taken for another profile', (tester) async {
      final cloud = _Cloud()..brokenAfter = _error('unavailable');
      var app = await _start(tester, cloud: cloud);
      await _save(tester);
      expect(await cloud.bands(), [_luna], reason: 'it has arrived');
      _expectOnPhone(app);

      // The phone has lost the note about the move, and the artist signs in
      // once more.
      await app.local.clearProfileSave();
      cloud.brokenAfter = null;
      app = await _restart(tester, app);
      await _save(tester);
      expect(find.textContaining('You already have'), findsNothing);
      await _expectSaved(app);
      expect(await cloud.bands(), [_luna]);
    });

    testWidgets('after the account was opened, only the phone is cleared',
        (tester) async {
      final cloud = _Cloud();
      final local = await _phone();
      await _saved(cloud, _luna, 'Luna Ray (new name)');
      await local.saveProfileSave(const ProfileSaveRecord(
          uid: _uid, step: SaveStep.clear, sent: [_luna]));
      final auth = FakeAuthService(nextUser: _casey);
      auth.user = auth.nextUser;
      final app = await _start(tester, local: local, cloud: cloud, auth: auth);
      await _expectSaved(app);
      expect(app.container.read(appStateProvider).displayName,
          'Luna Ray (new name)',
          reason: 'the old copy must not overwrite the account');
    });

    testWidgets('a profile deleted meanwhile does not come back',
        (tester) async {
      final cloud = _Cloud()..brokenAfter = _error('unavailable');
      final local = await _phone();
      await local.saveAccountsRegistry(const AccountsRegistry(accounts: [
        BandAccount(id: _luna, name: 'Luna Ray', createdAtMs: 0),
        BandAccount(id: 'acc_trio', name: 'Luna Trio', createdAtMs: 1),
      ], activeId: _luna));
      final app = await _start(tester, local: local, cloud: cloud);
      await _save(tester);
      expect(await cloud.bands(), containsAll([_luna, 'acc_trio']));
      await local.saveAccountsRegistry(const AccountsRegistry(accounts: [
        BandAccount(id: _luna, name: 'Luna Ray', createdAtMs: 0),
      ], activeId: _luna));
      cloud.brokenAfter = null;
      await _wait(tester, 12);
      await _expectSaved(app);
      expect(await cloud.bands(), [_luna]);
    });
  });

  group('"My own tip page" without an account', () {
    Future<_App> open(WidgetTester tester, {FakeCallables? calls}) async {
      final local = await _phone(ready: false);
      await local.saveTipJar(_luna, tipLink('https://buy.stripe.com/luna'));
      final app = await _start(tester,
          local: local, calls: calls, stripeKey: fakeKey('abcd'));
      await _tap(tester, 'Edit');
      return app;
    }

    testWidgets('saves the profile first, and then it is a switch',
        (tester) async {
      final calls = FakeCallables({
        'createJar': (_) => const {
              'jarId': 'jar_own',
              'secret': 's',
              'tipUrl': 'https://tip.live.tips/t/jar_own',
            },
      });
      final app = await open(tester, calls: calls);
      expect(find.byType(Switch), findsNothing);
      await _tap(tester, 'My own tip page');
      expect(find.text('Sign in with Google'), findsOneWidget);
      // The artist changes their mind.
      await tester.tapAt(const Offset(10, 10));
      await _wait(tester);
      expect(find.text('Sign in with Google'), findsNothing);
      expect(calls.names, isNot(contains('createJar')));
      expect(app.container.read(appStateProvider).relayJar, isNull);
      _expectNoAccount(app);

      await _tap(tester, 'My own tip page');
      await _tap(tester, 'Sign in with Google');
      expect(await app.cloud.bands(), contains(_luna));
      expect(calls.names, isNot(contains('createJar')));
      Navigator.of(tester.element(find.byType(Scaffold).last))
          .popUntil((route) => route.isFirst);
      await _wait(tester);
      await _tap(tester, 'Edit');
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

      await tester.tap(find.byType(Switch));
      await _wait(tester);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      final band = await app.cloud.band();
      expect((band['relayJar'] as Map)['jarId'], 'jar_own');
      expect(app.container.read(appStateProvider).activeQrUrl,
          'https://tip.live.tips/t/jar_own');
      await _close(tester, app);
    });

    testWidgets('goes on with a saving that is under way', (tester) async {
      final app = await open(tester);
      app.cloud.broken = _error('unavailable');
      await _tap(tester, 'My own tip page');
      await _tap(tester, 'Sign in with Google');
      Navigator.of(tester.element(find.byType(Scaffold).last))
          .popUntil((route) => route.isFirst);
      await _wait(tester);
      expect(app.local.readProfileSave(), isNotNull);
      await _tap(tester, 'Edit');
      final before = app.cloud.asked;
      await _tap(tester, 'My own tip page');
      expect(find.text('Sign in with Google'), findsNothing);
      expect(app.cloud.asked, greaterThan(before));
      await _close(tester, app);
    });
  });

  testWidgets('what changes during the move is not lost', (tester) async {
    final cloud = _Cloud()..silence = Completer();
    final app = await _start(tester, cloud: cloud);
    await _save(tester);
    await app.local.saveRelayJar(
        _luna,
        RelayJar.fromJson({
          ..._page(_luna, 'Luna Ray').toJson(),
          'revolutUsername': 'changed',
        }));
    await app.local.appendSessionToHistory(_luna, _set('late'));
    cloud.silence!.complete();
    await _wait(tester);
    await _expectSaved(app);
    final band = await cloud.inner.doc('users/$_uid/bands/$_luna').get();
    expect((band['relayJar'] as Map)['revolutUsername'], 'changed');
    expect(
        (await cloud.inner.doc('users/$_uid/bands/$_luna/sessions/late').get())
            .exists,
        isTrue);
  });

  group('a set that was cut off', () {
    LiveSession cutOff() => LiveSession(
          id: 'cut_off',
          startedAt: DateTime.now().subtract(const Duration(hours: 1)),
          goalMinor: 10000,
          currency: 'eur',
        )
          ..addTip(_tip('one', 500))
          ..addTip(_tip('two', 700));

    Future<_App> saved(WidgetTester tester) async {
      final local = await _phone();
      await local.saveActiveSession(_luna, cutOff(), null);
      // Its tips came through the live.tips page.
      await local.appendRelayHistory(_luna, cutOff().tips);
      final app = await _start(tester, local: local);
      await _save(tester);
      await _expectSaved(app);
      expect(find.text('Your profile is saved'), findsOneWidget);
      return app;
    }

    Future<List<LiveSession>> past(_App app) async => [
          for (final set in (await app.cloud.inner
                  .collection('users/$_uid/bands/$_luna/sessions')
                  .get())
              .docs)
            LiveSession.fromJson(set.data()),
        ];

    testWidgets('is there after the move, and goes on with its tips',
        (tester) async {
      final app = await saved(tester);
      expect(app.container.read(storedSessionProvider)?.id, 'cut_off');
      await tester.tap(find.byTooltip('Close'));
      await _wait(tester);
      expect(find.text('Resume set'), findsOneWidget);

      final live = app.container.read(liveSessionProvider.notifier);
      await live.resumeStored();
      await _wait(tester);
      final running = app.container.read(liveSessionProvider)!.session;
      expect([for (final tip in running.tips) tip.amountMinor], [500, 700]);
      await live.stop();
      await _wait(tester);
      final set = (await past(app)).single;
      expect(set.id, 'cut_off');
      expect([for (final tip in set.tips) tip.amountMinor], [500, 700]);
      expect(app.container.read(storedSessionProvider), isNull);
      await _close(tester, app);
    });

    testWidgets('is there after the move and a restart', (tester) async {
      final app = await _restart(tester, await saved(tester));
      final set = app.container.read(storedSessionProvider);
      expect(set?.id, 'cut_off');
      expect(set?.totalMinor, 1200);
      expect(find.text('Resume set'), findsOneWidget);
    });

    testWidgets('comes along with "Add it"', (tester) async {
      final app = await _start(tester);
      await _save(tester);
      final local = app.local;
      await local.saveAccountsRegistry(const AccountsRegistry(accounts: [
        BandAccount(id: 'acc_other', name: 'Second Act', createdAtMs: 2),
      ], activeId: 'acc_other'));
      await local.saveRelayJar('acc_other', _page('acc_other', 'Second Act'));
      await local.saveActiveSession('acc_other', cutOff(), null);
      await app.container.read(profileSaveProvider.notifier).add('acc_other');
      await _wait(tester);
      expect(await app.cloud.bands(), contains('acc_other'));
      expect(local.hasBand('acc_other'), isFalse);

      await app.container
          .read(appStateProvider.notifier)
          .switchAccount('acc_other');
      await _wait(tester);
      final set = app.container.read(storedSessionProvider);
      expect(set?.id, 'cut_off');
      expect(set?.totalMinor, 1200);
    });
  });

  group('what the artist removes during the move stays removed', () {
    /// The profile has arrived, and the app has not heard of it.
    Future<_App> cutOff(WidgetTester tester, {LocalStore? local}) async {
      final cloud = _Cloud()..brokenAfter = _error('unavailable');
      final app = await _start(tester, local: local, cloud: cloud);
      await _save(tester);
      expect(await cloud.bands(), [_luna]);
      return app;
    }

    Future<LocalStore> withBox() async {
      final local = await _phone();
      await local.saveRelayJar(
          _luna, _page(_luna, 'Luna Ray', box: '1234567'));
      return local;
    }

    for (final restarts in [false, true]) {
      testWidgets(
          'one payment method of two${restarts ? ', with a restart' : ''}',
          (tester) async {
        final app = await cutOff(tester, local: await withBox());
        expect((await app.cloud.band())['relayJar'],
            containsPair('mobilepayBoxId', '1234567'));
        await app.local.saveRelayJar(_luna, _page(_luna, 'Luna Ray'));
        app.cloud.brokenAfter = null;
        final now = restarts ? await _restart(tester, app) : app;
        await _wait(tester, 12);
        await _expectSaved(now);
        final page = (await app.cloud.band())['relayJar'] as Map;
        expect(page['revolutUsername'], 'lunaray');
        expect(page['mobilepayBoxId'], isNull);
      });

      testWidgets('the tip page${restarts ? ', with a restart' : ''}',
          (tester) async {
        final secure = FakeSecureStore();
        await secure.writeRelaySecret(_luna, 'sec_luna');
        final cloud = _Cloud()..brokenAfter = _error('unavailable');
        final app = await _start(tester, cloud: cloud, secure: secure);
        await _save(tester);
        final secrets =
            cloud.inner.doc('users/$_uid/bands/$_luna/secrets/v1');
        expect((await secrets.get())['relaySecret'], 'sec_luna');
        await app.local.clearRelayJar(_luna);
        await secure.deleteRelaySecret(_luna);
        cloud.brokenAfter = null;
        if (restarts) await _restart(tester, app);
        await _wait(tester, 12);
        expect(app.local.readProfileSave(), isNull);
        final band = await cloud.band();
        expect(band['name'], 'Luna Ray');
        expect(band, isNot(contains('relayJar')));
        expect((await secrets.get()).data(), isNot(contains('relaySecret')));
      });
    }

    testWidgets('the Stripe connection', (tester) async {
      final local = await _phone();
      await local.saveTipJar(_luna, StripeWorld().jar('plink_1'));
      final app = await cutOff(tester, local: local);
      expect(await app.cloud.band(), contains('tipJar'));
      await app.local.clearTipJar(_luna);
      app.cloud.brokenAfter = null;
      await _wait(tester, 12);
      await _expectSaved(app);
      expect(await app.cloud.band(), isNot(contains('tipJar')));
    });

    testWidgets('but a phone that is empty already never empties the account',
        (tester) async {
      final app = await cutOff(tester);
      app.cloud.brokenAfter = null;
      // Cut off while the copies were going, and the note about the move is
      // lost, too.
      await app.local.wipeAccount(_luna, moved: true);
      await app.local.clearProfileSave();
      final again = await _restart(tester, app);
      expect(again.local.readRelayJar(_luna), isNull);
      await again.local.saveProfileSave(const ProfileSaveRecord(
          uid: _uid, step: SaveStep.move, sent: [_luna]));
      unawaited(
          again.container.read(profileSaveProvider.notifier).goOn());
      await _wait(tester);
      await _expectSaved(again);
      expect((await app.cloud.band())['relayJar'],
          containsPair('revolutUsername', 'lunaray'));
    });
  });

  group('another phone goes on with a profile that is not moved yet', () {
    Future<_App> cutOff(WidgetTester tester) async {
      final cloud = _Cloud()..brokenAfter = _error('unavailable');
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      return app;
    }

    Map<String, Object> renamed(String user) =>
        {'relayJar': _page(_luna, 'Luna Ray', revolut: user).toJson()};

    testWidgets('its newer change stays', (tester) async {
      final app = await cutOff(tester);
      await app.cloud.elsewhere(renamed('tablet'));
      app.cloud.brokenAfter = null;
      final again = await _restart(tester, app);
      await _wait(tester);
      await _expectSaved(again);
      expect((await app.cloud.band())['relayJar'],
          containsPair('revolutUsername', 'tablet'));
    });

    testWidgets('also when it goes back to a value this phone had sent',
        (tester) async {
      final app = await cutOff(tester);
      await app.local
          .saveRelayJar(_luna, _page(_luna, 'Luna Ray', revolut: 'two'));
      await _wait(tester, 12);
      expect((await app.cloud.band())['relayJar'],
          containsPair('revolutUsername', 'two'));
      await app.cloud.elsewhere(renamed('lunaray'));
      app.cloud.brokenAfter = null;
      await _wait(tester, 12);
      await _expectSaved(app);
      expect((await app.cloud.band())['relayJar'],
          containsPair('revolutUsername', 'lunaray'));
    });

    testWidgets('also when the app is closed right before the phone is cleared',
        (tester) async {
      final cloud = _Cloud();
      await _phone();
      final auth = FakeAuthService(nextUser: _casey);
      final prefs = await SharedPreferences.getInstance();
      final app = await _start(tester,
          cloud: cloud, auth: auth, local: _ClosedStore(prefs));
      await _save(tester);
      _expectOnPhone(app);
      await cloud.elsewhere(renamed('tablet'));
      await _close(tester, app);
      final again = await _start(tester,
          cloud: cloud, auth: auth, local: LocalStore(prefs));
      await _expectSaved(again);
      expect((await cloud.band())['relayJar'],
          containsPair('revolutUsername', 'tablet'));
    });

    testWidgets('it stays also when this phone changed something else',
        (tester) async {
      final app = await cutOff(tester);
      await app.cloud.elsewhere(renamed('tablet'));
      await app.local.saveTipJar(_luna, StripeWorld().jar('plink_1'));
      app.cloud.brokenAfter = null;
      await _wait(tester, 12);
      await _expectSaved(app);
      final band = await app.cloud.band();
      expect(band['relayJar'], containsPair('revolutUsername', 'tablet'));
      expect(band, contains('tipJar'));
    });

    for (final later in ['the phone', 'the tablet']) {
      testWidgets('both changed the same: $later was later', (tester) async {
        final app = await cutOff(tester);
        final now = DateTime.now().millisecondsSinceEpoch;
        await app.cloud.elsewhere(renamed('tablet'),
            at: later == 'the phone' ? now - 60000 : now + 60000);
        await app.local
            .saveRelayJar(_luna, _page(_luna, 'Luna Ray', revolut: 'phone'));
        app.cloud.brokenAfter = null;
        await _wait(tester, 12);
        await _expectSaved(app);
        expect((await app.cloud.band())['relayJar'],
            containsPair('revolutUsername', later.split(' ').last));
      });
    }

    testWidgets('a profile deleted there stays on this phone, and only here',
        (tester) async {
      final app = await cutOff(tester);
      // From an earlier "Move profiles" that was cut off.
      await app.local.noteInAccount(_uid, _luna,
          history: app.local.historyMark(_luna));
      await app.cloud.inner.doc('users/$_uid/bands/$_luna').delete();
      app.cloud.brokenAfter = null;
      await _wait(tester, 12);
      _expectOnPhone(app);
      expect(app.local.accountsThatTookAll(_luna), isEmpty);
      expect(await app.cloud.bands(), isEmpty);
      expect(app.local.readProfileSave(), isNull);

      // The artist can still save it.
      await _save(tester);
      await _expectSaved(app);
    });
  });

  group('the account has an old copy, and this phone knows nothing about it',
      () {
    for (final failure in ['nothing', 'the way there', 'the way back']) {
      testWidgets('the corrected name goes to the account: $failure fails',
          (tester) async {
        final cloud = _Cloud();
        await _saved(cloud, _luna, 'Luna Ray', more: {
          'relayJar': _page(_luna, 'Luna Ray', revolut: 'old').toJson(),
          'thankYouMessage': 'Thanks',
          'updatedAtMs': DateTime.now().millisecondsSinceEpoch + 60000,
        });
        final app = await _start(tester, cloud: cloud);
        if (failure == 'the way there') {
          cloud.lostRequest = _error('unavailable');
        } else if (failure == 'the way back') {
          cloud.lostAnswer = _error('unavailable');
        }
        await _save(tester);
        if (failure != 'nothing') {
          _expectOnPhone(app);
          expect(app.local.readSentProfile(_luna)?.arrived, isFalse);
          cloud
            ..lostRequest = null
            ..lostAnswer = null;
          await _wait(tester, 12);
        }
        await _expectSaved(app);
        final band = await cloud.band();
        expect(band['relayJar'], containsPair('revolutUsername', 'lunaray'));
        expect(band['thankYouMessage'], 'Thanks',
            reason: 'what the phone never had is not removed');
      });
    }
  });

  group('a profile that is in the account already is deleted on the phone', () {
    Future<_App> details(WidgetTester tester,
        {bool signedIn = true,
        Object? broken,
        bool answered = true,
        bool deletedThere = false}) async {
      final cloud = _Cloud()..brokenAfter = _error('unavailable');
      if (!answered) cloud.lostAnswer = _error('unavailable');
      final app = await _start(tester,
          cloud: cloud, size: const Size(800, 2400), textScale: 0.6);
      await _save(tester);
      await cloud.inner
          .doc('users/$_uid/bands/$_luna/sessions/s1')
          .set({'id': 's1'});
      if (deletedThere) {
        // From an earlier "Move profiles" that was cut off.
        await app.local.noteInAccount(_uid, _luna,
            history: app.local.historyMark(_luna));
        await cloud.inner.doc('users/$_uid/bands/$_luna').delete();
      }
      if (!signedIn) app.auth.user = null;
      cloud.broken = broken;
      unawaited(tester.state<NavigatorState>(find.byType(Navigator).first).push(
          MaterialPageRoute<void>(
              builder: (_) => const AccountDetailsScreen())));
      await _wait(tester);
      await _tap(tester, 'Delete this profile');
      return app;
    }

    testWidgets('the question is the one for a saved profile', (tester) async {
      final app = await details(tester);
      expect(find.textContaining('from your account (casey@example.com)'),
          findsOneWidget);
      final delete = find.widgetWithText(FilledButton, 'Delete');
      expect(tester.widget<FilledButton>(delete).onPressed, isNull);
      expect(await app.cloud.bands(), [_luna], reason: 'nothing yet');
      await tester.enterText(find.byType(TextField).last, 'DELETE');
      await tester.pump();
      await tester.tap(delete);
      await _wait(tester);
      app.cloud.brokenAfter = null;
      await _wait(tester, 12);
      expect(await app.cloud.bands(), isEmpty);
      final sets = await app.cloud.inner
          .collection('users/$_uid/bands/$_luna/sessions')
          .get();
      expect(sets.docs, isEmpty);
      expect(app.local.bandsWorthKeeping(), isEmpty);
    });

    testWidgets('a copy that is gone from the account is not promised',
        (tester) async {
      final app = await details(tester, deletedThere: true);
      expect(app.local.readSentProfile(_luna), isNotNull);
      expect(app.local.accountsThatTookAll(_luna), isNotEmpty,
          reason: 'the artist can still tap "Cancel"');
      _expectToType(tester);
      expect(find.textContaining('is in your account, too'), findsNothing);
      expect(find.textContaining('there is no other copy'), findsOneWidget);
      await _close(tester, app);
    });

    testWidgets('nor after the profile is no longer on its way there',
        (tester) async {
      final app = await _start(tester);
      await app.local.saveSentProfile(_luna, SentProfile(uid: _uid));
      await app.local.noteInAccount(_uid, _luna,
          history: app.local.historyMark(_luna));
      await _saved(app.cloud, 'band_other', 'Other');
      await _save(tester);
      expect(app.local.readSentProfile(_luna), isNull);
      expect(app.local.accountsThatTookAll(_luna), isEmpty);
      await _close(tester, app);
    });

    // Only the note of an earlier "Move profiles" that was cut off.
    for (final (what, exists, signedIn, broken, says, types) in [
      ('has it', true, true, false, 'is in your account, too', false),
      ('has lost it', false, true, false, 'there is no other copy', true),
      ('does not answer', true, true, true, 'We cannot check', true),
      ('is signed out', true, false, false, 'We cannot check', true),
    ]) {
      testWidgets('an old note, and the account $what', (tester) async {
        final cloud = _Cloud();
        if (exists) await _saved(cloud, _luna, 'Luna Ray');
        final local = await _phone();
        await local.noteInAccount(_uid, _luna,
            history: local.historyMark(_luna));
        final auth = FakeAuthService(nextUser: _casey);
        if (signedIn) auth.user = auth.nextUser;
        final app = await _start(tester,
            local: local,
            cloud: cloud,
            auth: auth,
            size: const Size(800, 2400),
            textScale: 0.6);
        if (broken) cloud.broken = _error('unavailable');
        unawaited(tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(MaterialPageRoute<void>(
                builder: (_) => const AccountDetailsScreen())));
        await _wait(tester);
        expect(find.textContaining('on this device only'), findsNothing);
        await _tap(tester, 'Delete this profile');
        for (final text in [
          'is in your account, too, and stays there',
          'there is no other copy',
          'We cannot check',
        ]) {
          expect(find.textContaining(text),
              text.startsWith(says) ? findsOneWidget : findsNothing);
        }
        if (types) {
          _expectToType(tester);
        } else {
          expect(find.byType(TextField).hitTestable(), findsNothing);
        }
        await _close(tester, app);
      });
    }

    testWidgets('without the internet nothing is deleted', (tester) async {
      final app = await details(tester, broken: _error('unavailable'));
      expect(find.widgetWithText(FilledButton, 'Delete'), findsNothing);
      expect(find.textContaining('Nothing was deleted. Check your internet'),
          findsOneWidget);
      _expectOnPhone(app);
      expect(await app.cloud.bands(), [_luna]);
      await _close(tester, app);
    });

    for (final answered in [true, false]) {
      testWidgets(
          'after the sign-in has ended nothing is deleted'
          '${answered ? '' : ', also when the answer got lost'}',
          (tester) async {
        final app =
            await details(tester, signedIn: false, answered: answered);
        expect(find.widgetWithText(FilledButton, 'Delete'), findsNothing);
        expect(find.textContaining('Sign in to that account again'),
            findsOneWidget);
        _expectOnPhone(app);
        expect(await app.cloud.bands(), [_luna]);
        await _close(tester, app);
      });
    }
  });

  testWidgets('the sign-in ends before the phone is cleared', (tester) async {
    final cloud = _Cloud()..silence = Completer();
    final app = await _start(tester, cloud: cloud);
    await _save(tester);
    await app.container
        .read(liveSessionProvider.notifier)
        .start(goalMinor: 1000);
    await _wait(tester);
    cloud.silence!.complete();
    await _wait(tester);
    app.auth.user = null;
    await app.container.read(liveSessionProvider.notifier).stop();
    await _wait(tester);
    _expectOnPhone(app);
    expect(app.local.readProfileSave(), isNull);
    expect(find.text('Save it'), findsOneWidget);
  });

  testWidgets('the move waits for an open page to close', (tester) async {
    final cloud = _Cloud()..silence = Completer();
    final app = await _start(tester, cloud: cloud);
    await _save(tester);
    final navigator =
        tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(navigator.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('half typed')))));
    await _wait(tester);
    cloud.silence!.complete();
    await _wait(tester);
    _expectOnPhone(app);
    navigator.pop();
    await _wait(tester);
    await _expectSaved(app);
  });

  testWidgets('the terms are not asked about again after a restart',
      (tester) async {
    final cloud = _Cloud();
    await _saved(cloud, 'foxes', 'The Midnight Foxes');
    var app = await _start(tester, cloud: cloud);
    await _save(tester);
    app = await _restart(tester, app);
    // What the phone knows of the account can be older than the sign-in.
    await app.local.clearPendingTermsAcceptance(_uid);
    await cloud.inner.doc('users/$_uid').set({
      'termsAcceptance': {'version': 'old', 'language': 'en'},
    });
    await _tap(tester, 'Open it');
    expect(app.container.read(appStateProvider).accountId, 'foxes');
    expect(find.text("We've updated our terms"), findsNothing);
  });

  testWidgets('"Add it to your saved profiles" always takes a tap',
      (tester) async {
    final cloud = _Cloud();
    await _saved(cloud, 'foxes', 'The Midnight Foxes');
    final app = await _start(tester, cloud: cloud);
    await _save(tester);
    await _tap(tester, 'Open it');
    cloud.brokenAfter = _error('permission-denied');
    await _tap(tester, 'Add it');
    await _wait(tester, 22);
    await _tap(tester, 'Not now');
    await _tap(tester, 'Settings');
    final button = find.widgetWithText(SoftButton, 'Add it to your saved profiles');
    await tester.scrollUntilVisible(button, 200,
        scrollable: find.byType(Scrollable).hitTestable().first);
    expect(tester.widget<SoftButton>(button).onPressed, isNotNull);
    cloud.brokenAfter = null;
    await tester.tap(button);
    await _wait(tester);
    expect(app.local.readRelayJar(_luna), isNull);
    expect(await cloud.bands(), unorderedEquals(['foxes', _luna]));
  });

  testWidgets('three profiles and large text: the whole page scrolls',
      (tester) async {
    for (final (own, scale, pinned) in [
      (1, 1.0, true),
      (3, 1.0, false),
      (1, 2.0, false),
    ]) {
      final cloud = _Cloud();
      await _saved(cloud, 'a', 'Alpha');
      await _saved(cloud, 'b', 'Beta');
      final local = await _phone();
      await local.saveAccountsRegistry(AccountsRegistry(accounts: [
        const BandAccount(id: _luna, name: 'Luna Ray', createdAtMs: 0),
        for (var i = 1; i < own; i++)
          BandAccount(id: 'own$i', name: 'Own $i', createdAtMs: i),
      ], activeId: _luna));
      await _start(tester, local: local, cloud: cloud, textScale: scale);
      await _save(tester);
      expect(find.text('You already have 2 profiles'), findsOneWidget);
      final add = find.text(own > 1 ? 'Add these too' : 'Add this one too',
          skipOffstage: false);
      expect(
          find.ancestor(of: add, matching: find.byType(Scrollable)).evaluate().isEmpty,
          pinned,
          reason: '$own profiles, text $scale');
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('the account has a profile already', () {
    testWidgets('"Open it" opens it, and the phone keeps its own',
        (tester) async {
      final cloud = _Cloud();
      await _saved(cloud, 'foxes', 'The Midnight Foxes');
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      expect(find.text('You already have The Midnight Foxes'), findsOneWidget);
      expect(find.text('Luna Ray'), findsOneWidget);
      expect(find.text('Revolut'), findsOneWidget);

      await _tap(tester, 'Open it');
      expect(find.byType(SavedProfilesScreen), findsNothing);
      expect(app.container.read(appStateProvider).accountId, 'foxes');
      expect(app.local.readRelayJar(_luna), isNotNull);
      expect(await cloud.bands(), ['foxes']);
      expect(find.text(_question), findsNothing);
      expect(find.text('Luna Ray is only on this phone'), findsOneWidget);

      // In Settings, too.
      await _tap(tester, 'Settings');
      expect(find.text('ONLY ON THIS PHONE'), findsOneWidget);
      expect(find.text('Add it to your saved profiles'), findsOneWidget);
      await _tap(tester, 'Home');

      await _tap(tester, 'Add it');
      expect(find.text('Luna Ray is saved too'), findsOneWidget);
      expect(app.container.read(appStateProvider).accountId, 'foxes',
          reason: 'the open profile stays open');
      expect(await cloud.bands(), unorderedEquals(['foxes', _luna]));
      expect(app.local.readRelayJar(_luna), isNull);
      expect(app.container.read(appStateProvider).accounts, hasLength(2));
    });

    testWidgets('"Add this one too" keeps the artist in the own profile',
        (tester) async {
      final cloud = _Cloud();
      await _saved(cloud, 'foxes', 'The Midnight Foxes');
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      await tester.tap(find.text('Add this one too'));
      // The question stays while its page closes.
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        expect(find.text('Looking for your profiles…'), findsNothing);
      }
      await _wait(tester);
      await _expectSaved(app);
      expect(await cloud.bands(), unorderedEquals(['foxes', _luna]));
      expect(find.text(_question), findsNothing);
      expect(find.text('Your profile is saved'), findsOneWidget);
    });

    testWidgets('Back undoes the sign-in', (tester) async {
      final cloud = _Cloud();
      await _saved(cloud, 'foxes', 'The Midnight Foxes');
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      await tester.tap(find.byType(BackButton));
      await _wait(tester);
      expect(find.byType(SavedProfilesScreen), findsNothing);
      _expectOnPhone(app);
      expect(app.auth.user, isNull);
      expect(app.local.readProfileSave(), isNull);
      expect(app.container.read(accountsDirectoryProvider).contains(_uid),
          isFalse);
      expect(await cloud.bands(), ['foxes']);
      expect(find.text('Save it'), findsOneWidget);
    });

    testWidgets('Back leaves an account signed in that was before',
        (tester) async {
      final cloud = _Cloud();
      await _saved(cloud, 'foxes', 'The Midnight Foxes');
      final local = await _phone();
      await local.saveAccountsDirectory(const AccountsDirectory(accounts: [
        AppAccount(id: _uid, name: 'Casey', kind: AccountKind.google),
      ], activeAccountId: kLocalAccountId));
      final app = await _start(tester, cloud: cloud, local: local);
      await _save(tester);
      await tester.tap(find.byType(BackButton));
      await _wait(tester);
      _expectOnPhone(app);
      expect(app.auth.user?.uid, _uid);
    });

    testWidgets('it does not open: the page says so, and nothing has changed',
        (tester) async {
      final cloud = _Cloud();
      await _saved(cloud, 'foxes', 'The Midnight Foxes');
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      await cloud.inner.doc('users/$_uid/bands/foxes').delete();
      await _tap(tester, 'Open it');
      expect(
          find.text('We could not open it. Something went wrong on our side. '
              'Please try again.'),
          findsOneWidget);
      _expectOnPhone(app);
      expect(find.text('Add this one too'), findsOneWidget);
    });

    testWidgets('several: a tap opens one, in the order they were made',
        (tester) async {
      final cloud = _Cloud();
      await _saved(cloud, 'foxes', 'The Midnight Foxes',
          more: {'createdAtMs': 1});
      await _saved(cloud, 'duo', 'Foxes Duo',
          more: {'createdAtMs': 2, 'tipJar': {'url': 'x'}});
      await cloud.inner
          .doc('users/$_uid/bands/mika')
          .set({'name': 'Mika', 'createdAtMs': 3});
      // Nobody made this one.
      await cloud.inner
          .doc('users/$_uid/bands/empty')
          .set({'name': '', 'createdAtMs': 4});
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      expect(find.text('You already have 3 profiles'), findsOneWidget);
      expect(find.text('Revolut · Cards'), findsOneWidget);
      expect(find.text('Not set up yet'), findsOneWidget);
      expect(find.text('Open it'), findsNothing);
      expect(tester.getTopLeft(find.text('The Midnight Foxes')).dy,
          lessThan(tester.getTopLeft(find.text('Foxes Duo')).dy));
      await _tap(tester, 'Mika');
      expect(app.container.read(appStateProvider).accountId, 'mika');
    });

    testWidgets('the question waits for the end of a set', (tester) async {
      final cloud = _Cloud()..broken = _error('unavailable');
      await _saved(cloud, 'foxes', 'The Midnight Foxes');
      final app = await _start(tester, cloud: cloud);
      await _save(tester);
      await _tap(tester, 'Do this later');
      await app.container
          .read(liveSessionProvider.notifier)
          .start(goalMinor: 1000);
      cloud.broken = null;
      unawaited(app.container.read(profileSaveProvider.notifier).goOn());
      await _wait(tester);
      expect(find.textContaining('You already have'), findsNothing);
      await app.container.read(liveSessionProvider.notifier).stop();
      await _wait(tester);
      expect(find.text('You already have The Midnight Foxes'), findsOneWidget);
    });

    testWidgets('the profile that was not opened keeps its QR code',
        (tester) async {
      final cloud = _Cloud();
      await _saved(cloud, 'foxes', 'The Midnight Foxes');
      final pinged = <Object?>[];
      final secure = FakeSecureStore();
      await secure.writeRelaySecret(_luna, 'sec_luna');
      final calls = FakeCallables({
        'updateJarProfile': (args) {
          pinged.add(args['jarId']);
          return const {};
        },
      });
      final app =
          await _start(tester, cloud: cloud, calls: calls, secure: secure);
      await _save(tester);
      await _tap(tester, 'Open it');
      await app.local.writeRelaySeenAt(_luna, 0);
      pinged.clear();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _wait(tester);
      expect(pinged, ['jar_$_luna']);

      // Also when the new flow is taken back.
      await tester.pumpWidget(const SizedBox());
      app.container.dispose();
      await app.local.writeRelaySeenAt(_luna, 0);
      pinged.clear();
      await _start(tester,
          local: app.local,
          cloud: cloud,
          auth: app.auth,
          calls: calls,
          secure: secure,
          release: NewFlow.off);
      expect(pinged, ['jar_$_luna']);
    });
  });

  group('a guest of today', () {
    const guest = AuthUser(uid: _uid, kind: AccountKind.anonymous);
    Future<(LocalStore, _Cloud)> world() async {
      SharedPreferences.setMockInitialValues({});
      final local = LocalStore(await SharedPreferences.getInstance());
      await acceptCurrentTerms(local);
      await readAllNews(local);
      await local.saveAccountsDirectory(const AccountsDirectory(accounts: [
        AppAccount(id: _uid, name: '', kind: AccountKind.anonymous),
      ], activeAccountId: _uid));
      final cloud = _Cloud();
      await _saved(cloud, _luna, 'Luna Ray');
      await cloud.inner.doc('users/$_uid').set({
        'termsAcceptance': {'version': kTermsVersion, 'language': 'en'},
      });
      return (local, cloud);
    }

    testWidgets('gets the sign-in in place', (tester) async {
      final (local, cloud) = await world();
      final app = await _start(tester,
          local: local, cloud: cloud, auth: FakeAuthService(user: guest));
      await _save(tester);
      expect(find.text('Your profile is saved'), findsOneWidget);
      expect(app.auth.user?.uid, _uid);
      expect(app.auth.user?.isGuest, isFalse);
      expect(app.container.read(appStateProvider).accountId, _luna);
      expect(await cloud.bands(), [_luna]);
    });

    testWidgets('hears what to do when the sign-in is in use', (tester) async {
      final (local, cloud) = await world();
      final app = await _start(tester,
          local: local,
          cloud: cloud,
          auth: _TakenAuth(user: guest, code: 'credential-already-in-use'));
      await _save(tester);
      expect(
          find.textContaining('You already have a profile with this account.',
              findRichText: true),
          findsOneWidget);
      expect(app.auth.user?.uid, _uid);
      expect(app.container.read(appStateProvider).accountId, _luna);
      await _tap(tester, 'Not now');
      expect(find.text('Save it'), findsOneWidget);
      expect(app.container.read(authControllerProvider).error, isNull,
          reason: '"Switch account" shows what is there');
    });
  });

  group('"Not now"', () {
    Future<void> set(WidgetTester tester, _App app) async {
      final live = app.container.read(liveSessionProvider.notifier);
      await live.start(goalMinor: 1000);
      await _wait(tester);
      await live.stop();
      await _wait(tester);
    }

    testWidgets('is good until the next set has ended, three times',
        (tester) async {
      final app = await _start(tester);
      for (var i = 0; i < 3; i++) {
        expect(find.text('Save it'), findsOneWidget, reason: 'time $i');
        await _tap(tester, 'Not now');
        expect(find.text('Save it'), findsNothing);
        await set(tester, app);
      }
      expect(find.text('Save it'), findsNothing);
      await _tap(tester, 'Settings');
      expect(find.text('Save your profile'), findsOneWidget);
    });

    testWidgets('never ends it in a browser that forgets', (tester) async {
      final app = await _start(tester, phoneBrowser: true);
      expect(find.textContaining('Safari may forget it'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await _tap(tester, 'Not now');
        await set(tester, app);
        expect(find.text('Save it'), findsOneWidget, reason: 'time $i');
      }
    });
  });

  for (final on in [true, false]) {
    testWidgets(
        'a key that cannot tell live.tips about tips, flow ${on ? 'on' : 'off'}',
        (tester) async {
      final key = fakeKey('abcd');
      late StripeDevice phone;
      await tester.runAsync(() async {
        final w = StripeWorld()
          ..stripe.allow(key, denied: {'webhook_endpoints'});
        await w.addBand(link: w.stripe.addLink());
        phone = await w.device(also: [
          newFlowReleaseProvider
              .overrideWithValue(on ? NewFlow.everyone : NewFlow.off),
        ]);
        await phone.secure.writeDeviceKey(StripeWorld.band, key);
        await phone.container.read(appStateProvider.notifier).refreshStripe();
        await phone.stripe.check();
      });
      await tester.pumpWidget(UncontrolledProviderScope(
        container: phone.container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          theme: buildLightTheme(),
          home: const Scaffold(
              body: SingleChildScrollView(
                  child: StripeHomeCard(otherwise: Text('the next card')))),
        ),
      ));
      await _wait(tester);
      final step = find.text('One more step for card tips');
      expect(step, on ? findsOneWidget : findsNothing);
      expect(find.text('Connect Stripe again'),
          on ? findsNothing : findsOneWidget);
      expect(find.text('the next card'), findsNothing);
      if (!on) return;
      await tester.tap(find.text('Not now'));
      await _wait(tester);
      expect(step, findsNothing);
      expect(find.text('the next card'), findsOneWidget);
      await phone.container.read(laterCardsProvider.notifier).setEnded();
      await _wait(tester);
      expect(step, findsOneWidget);
    });
  }

  group('the Home Screen step', () {
    testWidgets('comes once, and only after the profile is saved',
        (tester) async {
      final cloud = _Cloud()..silence = Completer();
      var app = await _start(tester, cloud: cloud, phoneBrowser: true);
      expect(find.byType(HomeScreenStep), findsNothing);
      await _save(tester);
      expect(find.byType(HomeScreenStep), findsNothing);
      cloud.silence!.complete();
      await _wait(tester);
      await _expectSaved(app);
      expect(find.byType(HomeScreenStep), findsOneWidget);
      expect(find.textContaining('in Safari', findRichText: true),
          findsOneWidget);
      await _tap(tester, 'Not now');
      expect(find.byType(HomeScreenStep), findsNothing);
      app = await _restart(tester, app);
      expect(find.byType(HomeScreenStep), findsNothing);
    });

    testWidgets('is in Settings, which asks to save first', (tester) async {
      await _start(tester, phoneBrowser: true, apple: false);
      await _tap(tester, 'Settings');
      await _tap(tester, 'Save your profile first');
      expect(find.byType(HomeScreenStep), findsNothing);
      await _tap(tester, 'Sign in with Apple');
      expect(find.byType(HomeScreenStep), findsOneWidget);
      expect(find.textContaining('menu of your browser', findRichText: true),
          findsOneWidget);
    });

    testWidgets('does not come outside of a phone browser', (tester) async {
      await _start(tester);
      await _save(tester);
      expect(find.byType(HomeScreenStep), findsNothing);
    });
  });

  group('the web comes back from the sign-in', () {
    Future<LocalStore> away({bool link = false}) async {
      final local = await _phone();
      await local.savePendingRedirect(PendingRedirect(
        appName: 'acct_slot_0',
        provider: 'google',
        link: link,
        origin: RedirectOrigin.save,
        nonce: 'n1',
      ));
      return local;
    }

    testWidgets('and saves the profile', (tester) async {
      final app = await _start(tester,
          local: await away(),
          bridge: const BridgeResponse(nonce: 'n1', token: 't'));
      await _wait(tester);
      await _expectSaved(app);
      expect(find.text(_question), findsNothing);
    });

    testWidgets('with an error: the sheet says what to do', (tester) async {
      final app = await _start(tester,
          local: await away(),
          bridge: const BridgeResponse(
              nonce: 'n1', error: 'auth/network-request-failed'));
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(
          find.textContaining('Check your internet, then try again.',
              findRichText: true),
          findsOneWidget);
      _expectOnPhone(app);
    });

    for (final (code, says) in [
      ('auth/internal-error', 'That did not work.'),
      ('auth/network-request-failed', 'Check your internet, then try again.'),
      (
        'auth/account-exists-with-different-credential',
        'Try Apple instead of Google'
      ),
    ]) {
      testWidgets('"I already use live.tips" opens again after $code',
          (tester) async {
        final local = await _newPhone();
        await local.savePendingRedirect(const PendingRedirect(
          appName: 'acct_slot_0',
          provider: 'google',
          link: false,
          origin: RedirectOrigin.onboarding,
          nonce: 'n1',
        ));
        await _start(tester,
            local: local, bridge: BridgeResponse(nonce: 'n1', error: code));
        expect(find.byType(OpenProfileScreen), findsOneWidget);
        expect(find.textContaining(says, findRichText: true), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.textContaining('auth/', findRichText: true), findsNothing);
      });
    }

    testWidgets('to Settings with an error in plain words', (tester) async {
      final local = await _phone();
      await local.savePendingRedirect(const PendingRedirect(
        appName: 'acct_slot_0',
        provider: 'google',
        link: false,
        origin: RedirectOrigin.settings,
        nonce: 'n1',
      ));
      await _start(tester,
          local: local,
          bridge:
              const BridgeResponse(nonce: 'n1', error: 'auth/internal-error'));
      expect(
          find.descendant(
              of: find.byType(SnackBar),
              matching: find.textContaining('That did not work.',
                  findRichText: true)),
          findsOneWidget);
      expect(find.textContaining('auth/', findRichText: true), findsNothing);
    });
  });

  testWidgets('a failed sign-in in the sheets says what to do', (tester) async {
    final app = await _start(tester,
        auth: _TakenAuth(code: 'internal-error-of-theirs'));
    final auth = app.container.read(authControllerProvider.notifier);
    final home = tester.element(find.byType(HomeScreen));
    final plain = find.textContaining('That did not work.',
        findRichText: true);
    for (final open in [
      () => showSignInSheet(home),
      () => showAccountSheet(home, home as WidgetRef),
    ]) {
      auth.forgetError();
      unawaited(open());
      await _wait(tester);
      expect(plain, findsNothing);
      unawaited(auth.signInWithGoogle());
      await _wait(tester);
      expect(plain, findsOneWidget);
      expect(find.textContaining('theirs', findRichText: true), findsNothing);
      Navigator.of(home).pop();
      await _wait(tester);
    }
  });

  testWidgets('an account without a profile says so before it asks for a name',
      (tester) async {
    final app = await _start(tester, local: await _newPhone());
    await _tap(tester, 'I already use live.tips');
    await _tap(tester, 'Sign in with Google');
    expect(find.text('No profile in this account yet'), findsOneWidget);
    expect(find.text('What is your artist or band name?'), findsNothing);
    expect(find.byType(BackButton), findsNothing);
    expect(
        tester.getTopLeft(find.text('Switch account')).dy,
        lessThan(tester.getTopLeft(find.text('Create a profile')).dy));
    await _tap(tester, 'Switch account');
    expect(find.text('Sign in to another account'), findsOneWidget);
    Navigator.of(tester.element(find.text('Sign in to another account'))).pop();
    await _wait(tester);
    await _tap(tester, 'Create a profile');
    expect(find.text('What is your artist or band name?'), findsOneWidget);
    expect(await app.cloud.bands(), isEmpty);
  });

  group('"Add a phone" of a profile that is only on this phone', () {
    late FakeCallables calls;
    setUp(() => calls = FakeCallables({'updateJarProfile': (_) => const {}}));

    testWidgets('opens again when the profile is saved', (tester) async {
      final app = await _start(tester, calls: calls);
      await _tap(tester, 'Settings');
      await _tap(tester, 'Add a phone');
      expect(find.text('Save your profile first'), findsOneWidget);
      await _tap(tester, 'Sign in with Google');
      await _expectSaved(app);
      expect(find.byType(AddDeviceScreen), findsOneWidget);
      expect(find.text('Save your profile first'), findsNothing);
      expect(app.container.read(addPhoneNextProvider), isFalse);
    });

    testWidgets('and after a sign-in in a browser', (tester) async {
      final local = await _phone();
      await local.savePendingRedirect(const PendingRedirect(
        appName: 'acct_slot_0',
        provider: 'google',
        link: false,
        origin: RedirectOrigin.phone,
        nonce: 'n1',
      ));
      final app = await _start(tester,
          local: local, bridge: const BridgeResponse(nonce: 'n1', token: 't'));
      await _wait(tester);
      await _expectSaved(app);
      expect(find.byType(AddDeviceScreen), findsOneWidget);
    });

    testWidgets('says why the sign-in in a browser did not work',
        (tester) async {
      final local = await _phone();
      await local.savePendingRedirect(const PendingRedirect(
        appName: 'acct_slot_0',
        provider: 'google',
        link: false,
        origin: RedirectOrigin.phone,
        nonce: 'n1',
      ));
      await _start(tester,
          local: local,
          bridge:
              const BridgeResponse(nonce: 'n1', error: 'auth/internal-error'));
      expect(find.text('Save your profile first'), findsOneWidget);
      expect(
          find.textContaining('That did not work.',
              findRichText: true),
          findsOneWidget);
    });

    testWidgets('does not open later by itself when the internet was gone',
        (tester) async {
      final cloud = _Cloud()..broken = _error('unavailable');
      final app = await _start(tester, cloud: cloud, calls: calls);
      await _tap(tester, 'Settings');
      await _tap(tester, 'Add a phone');
      await _tap(tester, 'Sign in with Google');
      expect(app.container.read(addPhoneNextProvider), isFalse);
      cloud.broken = null;
      await _wait(tester, 12);
      await _expectSaved(app);
      expect(find.byType(AddDeviceScreen), findsNothing);
    });
  });

  testWidgets('with the switch off nothing changes', (tester) async {
    final app =
        await _start(tester, release: NewFlow.off, phoneBrowser: true);
    expect(find.text('Save it'), findsNothing);
    await _tap(tester, 'Settings');
    expect(find.text('Save your profile'), findsNothing);
    expect(find.text('Put live.tips on your Home Screen'), findsNothing);
    expect(find.text('Sign in / Create account'), findsOneWidget);

    // A sign-in from Settings asks as before, in both flows.
    await _tap(tester, 'Sign in / Create account');
    await _tap(tester, 'Sign in with Google');
    expect(find.text(_question), findsOneWidget);
    expect(app.local.readProfileSave(), isNull);
    await _tap(tester, 'Not now');
    expect(find.text('ONLY ON THIS PHONE'), findsNothing);
    expect(find.text('Luna Ray is only on this phone'), findsNothing);
  });

  testWidgets('Settings has one way to sign in', (tester) async {
    await _start(tester);
    await _tap(tester, 'Settings');
    expect(find.text('Save your profile'), findsOneWidget);
    expect(find.text('Sign in / Create account'), findsNothing);
    await _tap(tester, 'Save your profile');
    await _tap(tester, 'Sign in with Google');
    expect(find.text(_question), findsNothing);
  });

  for (final (name, size, scale) in [
    ('a phone', const Size(390, 844), 1.0),
    ('a phone sideways', const Size(844, 390), 1.0),
    ('a small phone', const Size(320, 568), 1.0),
    ('a phone with large text', const Size(390, 844), 2.0),
    ('a tablet', const Size(820, 1180), 1.0),
    ('a tablet sideways', const Size(1180, 820), 1.0),
  ]) {
    testWidgets('every page fits $name', (tester) async {
      final onError = FlutterError.onError;
      final errors = <String>[];
      FlutterError.onError = (details) => errors.add(details.toString());
      try {
        for (final count in [1, 8]) {
          final cloud = _Cloud()..broken = _error('unavailable');
          for (var i = 0; i < count; i++) {
            await _saved(cloud, 'b$i',
                'Die Fröhlichen Stadtmusikanten von Bremen-Vegesack $i');
          }
          final app = await _start(tester,
              cloud: cloud, size: size, textScale: scale, phoneBrowser: true);
          await _save(tester);
          expect(find.text('Waiting for the internet'), findsOneWidget);
          cloud.broken = null;
          unawaited(app.container.read(profileSaveProvider.notifier).goOn());
          await _wait(tester);
          await _tap(tester, 'Add this one too');
          expect(find.byType(HomeScreenStep), findsOneWidget);
          await _tap(tester, 'Not now');
          await tester.drag(
              find.byType(Scrollable).hitTestable().first, const Offset(0, 900));
          await _wait(tester);
          expect(find.text('Your profile is saved'), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
        }
      } finally {
        FlutterError.onError = onError;
      }
      expect(errors, isEmpty);
    });
  }
}
