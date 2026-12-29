import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

const _band = kTestAccountId;
const _jarId = 'jar_foxes';
const _secret = 'sec_foxes';
const _google = AuthUser(
    uid: 'uid_google',
    kind: AccountKind.google,
    providers: [AccountKind.google]);

const _page = RelayJar(
  jarId: _jarId,
  tipUrl: 'https://tip.live.tips/t/$_jarId',
  artistName: 'The Foxes',
  currency: 'gbp',
  monzoUsername: 'neonfoxes',
  createdAtMs: 1,
);

/// The deletion as `authorizeJar` in firebase/functions/src/jars.ts decides it:
/// a page that is gone is `not-found`, and else the secret or the owner counts.
class _Server {
  _Server(this.auth);

  final FakeAuthService auth;
  bool offline = false;
  String? broken;

  /// Page id to the secret it takes and its owner.
  final pages = <String, ({String secret, String? owner})>{};

  late final backend = FakeCallables({'deleteJar': _delete});

  Map<String, dynamic> _delete(Map<String, dynamic> args) {
    if (offline) throw Exception('Failed host lookup');
    if (broken case final code?) throw FakeFunctionsException(code);
    final page = pages[args['jarId']];
    if (page == null) throw FakeFunctionsException('not-found');
    final owner = page.owner != null && page.owner == auth.currentUser?.uid;
    if (!owner && args['secret'] != page.secret) {
      throw FakeFunctionsException('permission-denied');
    }
    pages.remove(args['jarId']);
    return const {'ok': true};
  }
}

typedef _World = ({
  _Server server,
  FakeSecureStore secure,
  ProviderContainer container,
});

/// The Monzo screen of a band whose tip page has only Monzo.
Future<_World> _open(WidgetTester tester,
    {required bool account, bool secret = true, bool owned = true}) async {
  tester.view
    ..physicalSize = const Size(600, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = await seededStore(bandName: 'The Foxes');
  final db = FakeFirebaseFirestore();
  if (account) {
    await db.doc('users/${_google.uid}/bands/$_band').set(
        {'name': 'The Foxes', 'createdAtMs': 1, 'relayJar': _page.toJson()});
    await store.saveActiveCloudBand(_google.uid, _band);
    await store.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      AppAccount(id: _google.uid, name: 'Maya', kind: _google.kind),
    ], activeAccountId: _google.uid));
  } else {
    await store.saveRelayJar(_band, _page);
  }
  final secure = FakeSecureStore({
    if (secret) '${SecureStore.kRelaySecretBase}_$_band': _secret,
  });
  final auth = account
      ? FakeAuthService(user: _google)
      : FakeAuthService(
          nextUser:
              const AuthUser(uid: 'uid_device', kind: AccountKind.anonymous));
  final server = _Server(auth);
  server.pages[_jarId] =
      (secret: _secret, owner: account && owned ? _google.uid : null);
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(store),
    secureStoreProvider.overrideWithValue(secure),
    firestoreProvider.overrideWithValue(db),
    authServiceProvider.overrideWithValue(auth),
    deviceIdProvider.overrideWithValue('dev_a'),
    initialApiKeyProvider.overrideWithValue(null),
    initialRelaySecretProvider.overrideWithValue(secret ? _secret : null),
    relayClientProvider.overrideWith((ref) => RelayClient(
        auth: ref.watch(relayAuthProvider), invoke: server.backend.call)),
  ]);
  addTearDown(container.dispose);
  container.read(appStateProvider);
  await tester.runAsync(pumpEventQueue);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      localizationsDelegates: kTestL10nDelegates,
      locale: const Locale('en'),
      theme: buildLightTheme(),
      home: const Scaffold(body: Text('Settings')),
    ),
  ));
  final world = (server: server, secure: secure, container: container);
  expect(_kept(world), isTrue);
  await _show(tester);
  return world;
}

Future<void> _show(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).push(
      MaterialPageRoute<void>(
          builder: (_) => const RelayMethodScreen(method: TipMethod.monzo)));
  await _turns(tester);
  expect(_field(tester), 'neonfoxes');
}

/// Not pumpAndSettle: the button behind the second question keeps turning.
Future<void> _turns(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(pumpEventQueue);
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await _turns(tester);
}

Future<void> _remove(WidgetTester tester) async {
  await _tap(tester, 'Remove Monzo');
  await _tap(tester, 'Disconnect');
}

String _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

RelayJar? _stored(_World world) => world.container
    .read(accountDataRepositoryProvider)
    .readRelayJar(world.container.read(appStateProvider).accountId);

/// The band has its page, in the open app and in what is stored.
bool _kept(_World world) =>
    world.container.read(appStateProvider).relayJar?.monzoUsername ==
        'neonfoxes' &&
    _stored(world)?.monzoUsername == 'neonfoxes';

bool _forgotten(_World world) =>
    world.container.read(appStateProvider).relayJar == null &&
    _stored(world) == null;

const _disconnected = 'Tip page disconnected';
const _staysOnline = 'Your tip page stays online';

void main() {
  for (final account in [true, false]) {
    group(account ? 'in an account' : 'without an account', () {
      testWidgets('without internet the method stays, and the next try takes '
          'the page offline', (tester) async {
        final world = await _open(tester, account: account);
        world.server.offline = true;
        await _remove(tester);

        expect(find.text(_disconnected), findsNothing);
        expect(find.text('No connection. Check the network and try again.'),
            findsOneWidget);
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);
        expect(world.secure.values.values, contains(_secret));

        world.server.offline = false;
        await _remove(tester);
        expect(find.text(_disconnected), findsOneWidget);
        expect(find.byType(RelayMethodScreen), findsNothing);
        expect(world.server.pages, isEmpty);
        expect(_forgotten(world), isTrue);
      });

      for (final code in ['internal', 'unauthenticated', 'resource-exhausted']) {
        testWidgets('the method stays when the server answers $code',
            (tester) async {
          final world = await _open(tester, account: account);
          world.server.broken = code;
          await _remove(tester);
          expect(find.text(_disconnected), findsNothing);
          expect(
              find.text('live.tips could not do this right now. Try again in a '
                  'moment.'),
              findsOneWidget);
          expect(_field(tester), 'neonfoxes');
          expect(_kept(world), isTrue);
        });
      }

      testWidgets('a page that is already gone can be removed', (tester) async {
        final world = await _open(tester, account: account);
        world.server.pages.clear();
        await _remove(tester);
        expect(find.text(_disconnected), findsOneWidget);
        expect(_forgotten(world), isTrue);
      });

      testWidgets('after "Cancel" the field shows the method again',
          (tester) async {
        final world = await _open(tester, account: account);
        await _tap(tester, 'Remove Monzo');
        await _tap(tester, 'Cancel');
        expect(_field(tester), 'neonfoxes');

        // Emptied by hand, it is the same question.
        await tester.enterText(find.byType(TextField), '');
        await _tap(tester, 'Save');
        await _tap(tester, 'Cancel');
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);
        expect(world.server.backend.calls.where((c) => c.name == 'deleteJar'),
            isEmpty);
      });

      testWidgets('a page the server does not let go is never called '
          'disconnected, and the artist decides', (tester) async {
        final world = await _open(tester, account: account, owned: false);
        world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
        await _remove(tester);
        expect(find.text(_staysOnline), findsOneWidget);
        await _tap(tester, 'Cancel');
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);

        await _remove(tester);
        await _tap(tester, 'Remove here anyway');
        expect(find.text(_disconnected), findsNothing);
        expect(
            find.text('Monzo removed here. Your tip page is still online.'),
            findsOneWidget);
        expect(world.server.pages, contains(_jarId));
        expect(_forgotten(world), isTrue);
      });

      testWidgets('without the secret the server is asked all the same',
          (tester) async {
        final world = await _open(tester, account: account, secret: false);
        await _remove(tester);
        expect(world.server.backend.calls.last.args, {'jarId': _jarId});
        if (account) {
          // The owner needs none.
          expect(find.text(_disconnected), findsOneWidget);
          expect(world.server.pages, isEmpty);
          expect(_forgotten(world), isTrue);
        } else {
          expect(find.text(_staysOnline), findsOneWidget);
          expect(_kept(world), isTrue);
          await _tap(tester, 'Cancel');
        }
      });

      testWidgets('the internet goes between the two questions',
          (tester) async {
        final world = await _open(tester, account: account, owned: false);
        world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
        await _remove(tester);
        world.server.offline = true;
        await _tap(tester, 'Remove here anyway');
        expect(find.text('No connection. Check the network and try again.'),
            findsOneWidget);
        expect(_kept(world), isTrue);
      });
    });
  }
}
