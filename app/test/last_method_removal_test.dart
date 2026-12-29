import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;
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

/// Deletions and changes as `authorizeJar` in firebase/functions/src/jars.ts
/// decides them: a page that is gone is `not-found`, and else the secret or the owner counts.
class _Server {
  _Server(this.auth);

  final FakeAuthService auth;
  bool offline = false;
  String? broken;

  /// Page id to the secret it takes and its owner.
  final pages = <String, ({String secret, String? owner})>{};

  late final backend = FakeCallables({
    'deleteJar': (args) {
      _authorize(args);
      pages.remove(args['jarId']);
      return const {'ok': true};
    },
    'updateJarProfile': (args) {
      _authorize(args);
      shown = ((args['profile'] as Map)['methods'] as Map).keys.toSet();
      return const {'ok': true};
    },
  });

  /// The methods that the last change left on the page.
  Set<Object?>? shown;

  void _authorize(Map<String, dynamic> args) {
    if (offline) throw Exception('Failed host lookup');
    if (broken case final code?) throw FakeFunctionsException(code);
    final page = pages[args['jarId']];
    if (page == null) throw FakeFunctionsException('not-found');
    final owner = page.owner != null && page.owner == auth.currentUser?.uid;
    if (!owner && args['secret'] != page.secret) {
      throw FakeFunctionsException('permission-denied');
    }
  }
}

typedef _World = ({
  _Server server,
  FakeSecureStore secure,
  FakeFirebaseFirestore db,
  ProviderContainer container,
});

/// The Monzo screen of a band whose tip page has only Monzo, or [page]. With
/// [locked] the storage of the device cannot be read, from the start.
Future<_World> _open(WidgetTester tester,
    {required bool account,
    bool secret = true,
    bool owned = true,
    bool locked = false,
    RelayJar page = _page}) async {
  tester.view
    ..physicalSize = const Size(600, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = await seededStore(bandName: 'The Foxes');
  final db = FakeFirebaseFirestore();
  if (account) {
    await db.doc('users/${_google.uid}/bands/$_band').set(
        {'name': 'The Foxes', 'createdAtMs': 1, 'relayJar': page.toJson()});
    await store.saveActiveCloudBand(_google.uid, _band);
    await store.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      AppAccount(id: _google.uid, name: 'Maya', kind: _google.kind),
    ], activeAccountId: _google.uid));
  } else {
    await store.saveRelayJar(_band, page);
  }
  final secure = FakeSecureStore({
    if (secret) '${SecureStore.kRelaySecretBase}_$_band': _secret,
  })
    ..failing = locked;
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
    initialRelaySecretProvider.overrideWithValue(
        secret && !locked ? _secret : null),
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
  final world = (server: server, secure: secure, db: db, container: container);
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

const _tryAgain =
    'live.tips could not do this right now. Try again in a moment.';
const _bothMethods = RelayJar(
  jarId: _jarId,
  tipUrl: 'https://tip.live.tips/t/$_jarId',
  artistName: 'The Foxes',
  currency: 'gbp',
  revolutUsername: 'foxes',
  monzoUsername: 'neonfoxes',
  createdAtMs: 1,
);

/// Another phone takes the page from the band.
Future<void> _lostElsewhere(WidgetTester tester, _World world) async {
  await world.db
      .doc('users/${_google.uid}/bands/$_band')
      .update({'relayJar': FieldValue.delete()});
  await _turns(tester);
  expect(_forgotten(world), isTrue);
}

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

      testWidgets('storage that cannot be read is no missing secret: the next '
          'try takes the page offline', (tester) async {
        final world =
            await _open(tester, account: account, owned: false, locked: true);
        await _remove(tester);
        expect(find.text(_staysOnline), findsNothing);
        expect(find.text(_tryAgain), findsOneWidget);
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);

        world.secure.failing = false;
        await _remove(tester);
        expect(find.text(_disconnected), findsOneWidget);
        expect(world.server.pages, isEmpty);
        expect(_forgotten(world), isTrue);
      });

      testWidgets('the app cannot forget the deleted page at once: it says so, '
          'and the next try ends it', (tester) async {
        final world = await _open(tester, account: account);
        world.secure.failing = true;
        await _remove(tester);
        expect(world.server.pages, isEmpty);
        expect(find.text(_tryAgain), findsOneWidget);
        expect(_field(tester), 'neonfoxes');

        world.secure.failing = false;
        await _remove(tester);
        expect(find.text(_disconnected), findsOneWidget);
        expect(_forgotten(world), isTrue);
      });

      testWidgets('"Remove here anyway" that fails says so', (tester) async {
        final world = await _open(tester, account: account, owned: false);
        world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
        await _remove(tester);
        world.secure.failing = true;
        await _tap(tester, 'Remove here anyway');
        expect(find.text(_tryAgain), findsOneWidget);
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);
      });

      testWidgets('one of two methods without the secret', (tester) async {
        final world = await _open(tester,
            account: account, secret: false, page: _bothMethods);
        await _tap(tester, 'Remove Monzo');
        if (account) {
          // The owner needs none.
          expect(find.text('Monzo removed'), findsOneWidget);
          expect(world.server.shown, {'revolutUsername'});
        } else {
          expect(find.text(_staysOnline), findsOneWidget);
          await _tap(tester, 'Remove here anyway');
          expect(
              find.text('Monzo removed here. Your tip page is still online.'),
              findsOneWidget);
          expect(world.server.shown, isNull);
        }
        expect(_stored(world)?.hasMonzo, isFalse);
        expect(_stored(world)?.revolutUsername, 'foxes');
      });

      testWidgets('one of two methods with storage that cannot be read',
          (tester) async {
        final world = await _open(tester,
            account: account, owned: false, locked: true, page: _bothMethods);
        await _tap(tester, 'Remove Monzo');
        expect(find.text(_tryAgain), findsOneWidget);
        expect(_field(tester), 'neonfoxes');
        expect(_kept(world), isTrue);
      });

      testWidgets('one of two methods of a page that is gone', (tester) async {
        final world =
            await _open(tester, account: account, page: _bothMethods);
        world.server.pages.clear();
        await _tap(tester, 'Remove Monzo');
        expect(find.text('Monzo removed'), findsOneWidget);
        expect(_stored(world)?.hasMonzo, isFalse);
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

  group('the band loses its page on another phone while this one asks', () {
    testWidgets('a page left online there goes offline here', (tester) async {
      final world = await _open(tester, account: true);
      await _tap(tester, 'Remove Monzo');
      await _lostElsewhere(tester, world);
      expect(world.server.pages, isNotEmpty);
      await _tap(tester, 'Disconnect');
      expect(world.server.pages, isEmpty);
      expect(find.text(_disconnected), findsOneWidget);
    });

    testWidgets('a page deleted there is gone', (tester) async {
      final world = await _open(tester, account: true);
      await _tap(tester, 'Remove Monzo');
      world.server.pages.clear();
      await _lostElsewhere(tester, world);
      await _tap(tester, 'Disconnect');
      expect(find.text(_disconnected), findsOneWidget);
    });

    testWidgets('without internet the next try is about the same page',
        (tester) async {
      final world = await _open(tester, account: true);
      await _tap(tester, 'Remove Monzo');
      await _lostElsewhere(tester, world);
      world.server.offline = true;
      await _tap(tester, 'Disconnect');
      expect(find.text(_disconnected), findsNothing);
      expect(find.text('No connection. Check the network and try again.'),
          findsOneWidget);
      expect(_field(tester), 'neonfoxes');

      world.server.offline = false;
      await _remove(tester);
      expect(world.server.pages, isEmpty);
      expect(find.text(_disconnected), findsOneWidget);
    });

    testWidgets('a page the server does not let go is not called disconnected',
        (tester) async {
      final world = await _open(tester, account: true, owned: false);
      world.server.pages[_jarId] = (secret: 'sec_other', owner: null);
      await _tap(tester, 'Remove Monzo');
      await _lostElsewhere(tester, world);
      await _tap(tester, 'Disconnect');
      expect(find.text(_staysOnline), findsOneWidget);
      await _tap(tester, 'Remove here anyway');
      expect(find.text(_disconnected), findsNothing);
      expect(find.text('Monzo removed here. Your tip page is still online.'),
          findsOneWidget);
    });
  });
}
