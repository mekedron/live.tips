import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/seen_ping.dart';

import 'helpers.dart';

/// Who a tip page belongs to, through the REAL [RelayAuth] and the real
/// providers. The other suites hand the relay client a fake that already says
/// "owned", which is how a guest's page could stay unowned unnoticed: the
/// server then queued its tips where a guest's set never looks.

const _guest = AuthUser(uid: 'uid_guest', kind: AccountKind.anonymous);
const _google = AuthUser(
    uid: 'uid_google',
    kind: AccountKind.google,
    providers: [AccountKind.google]);

Map<String, dynamic> _jarJson(String jarId) => {
      'jarId': jarId,
      'tipUrl': 'https://tip.live.tips/t/$jarId',
      'artistName': 'Maya',
      'currency': 'eur',
      'revolutUsername': 'maya',
      'createdAtMs': 1,
    };

class _World {
  _World(this.db, this.store, this.auth, this.backend, this.container);

  final FakeFirebaseFirestore db;
  final LocalStore store;
  final FakeAuthService auth;
  final FakeCallables backend;
  final ProviderContainer container;

  List<Map<String, dynamic>> get claims => [
        for (final call in backend.calls)
          if (call.name == 'claimJar') call.args,
      ];
}

/// A device signed in as [user], with every account in [pages] known to it and
/// holding one band per entry (band id → jar id, null for a band without a
/// page). A null [user] is an artist without an account.
Future<_World> _world({
  AuthUser? user,
  Map<AuthUser, Map<String, String?>> pages = const {},
  Map<String, Map<String, dynamic> Function(Map<String, dynamic>)> routes =
      const {},
}) async {
  final store = await seededStore();
  final db = FakeFirebaseFirestore();
  final secrets = <String, String>{};
  for (final MapEntry(key: account, value: bands) in pages.entries) {
    for (final MapEntry(key: bandId, value: jarId) in bands.entries) {
      await db.doc('users/${account.uid}/bands/$bandId').set({
        'name': 'Band $bandId',
        'createdAtMs': 1,
        if (jarId != null) 'relayJar': _jarJson(jarId),
      });
      if (jarId != null) {
        secrets['${SecureStore.kRelaySecretBase}_$bandId'] = 'sec_$jarId';
      }
    }
    if (bands.length == 1) {
      await store.saveActiveCloudBand(account.uid, bands.keys.first);
    }
  }
  if (user != null) {
    await store.saveAccountsDirectory(AccountsDirectory(
      accounts: [
        AppAccount.localProfile(),
        for (final account in pages.keys)
          AppAccount(id: account.uid, name: 'Maya', kind: account.kind),
      ],
      activeAccountId: user.uid,
    ));
  }
  final auth = FakeAuthService(user: user);
  final backend = FakeCallables(routes);
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(store),
    secureStoreProvider.overrideWithValue(FakeSecureStore(secrets)),
    firestoreProvider.overrideWithValue(db),
    authServiceProvider.overrideWithValue(auth),
    deviceIdProvider.overrideWithValue('dev_a'),
    tipSourceFactoryProvider.overrideWithValue(
        ({required demo, required apiKey, required jar}) => NullTipSource()),
    relayClientProvider.overrideWith((ref) => RelayClient(
        auth: ref.watch(relayAuthProvider), invoke: backend.call)),
  ]);
  addTearDown(container.dispose);
  return _World(db, store, auth, backend, container);
}

Future<void> _settle([int rounds = 40]) async {
  for (var i = 0; i < rounds; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// The app as it opens: only the root wrapper that looks after tip pages.
Future<void> _open(WidgetTester tester, _World world) async {
  await tester.pumpWidget(UncontrolledProviderScope(
    container: world.container,
    child: const RelayKeepalive(child: SizedBox()),
  ));
  await tester.pumpAndSettle();
}

Map<String, dynamic> _routed(String jarId, String bandId) => {
      'jarId': jarId,
      'secret': 'sec_$jarId',
      'owned': true,
      'bandId': bandId,
    };

/// Saves a page for the open band, as the setup screen does.
Future<bool> _saveNewPage(_World world, String jarId) {
  final app = world.container.read(appStateProvider);
  return world.container.read(appStateProvider.notifier).setRelayJar(
      world.container.read(accountDataRepositoryProvider),
      app.accountId,
      RelayJar.fromJson(_jarJson(jarId)),
      'sec_$jarId');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a guest\'s live set connects the tip page to the guest\'s account',
      () async {
    final world = await _world(user: _guest, pages: {
      _guest: {'band_g': 'jar_g'},
    });
    world.container.read(appStateProvider);
    await _settle();

    await world.container
        .read(liveSessionProvider.notifier)
        .start(goalMinor: 1000);
    await _settle();

    expect(world.claims, [_routed('jar_g', 'band_g')],
        reason: 'without owned + bandId the server queues the tips, and an '
            'account\'s set never reads the queue');
    await world.container.read(liveSessionProvider.notifier).stop();
  });

  test('a page a guest creates belongs to the guest from the start', () async {
    final world = await _world(user: _guest, pages: {
      _guest: {'band_g': null},
    }, routes: {
      'createJar': (_) => {
            'jarId': 'jar_new',
            'secret': 's',
            'tipUrl': 'https://tip.live.tips/t/jar_new',
          },
    });
    await world.container
        .read(relayClientProvider)
        .createJar(artistName: 'Maya', currency: 'eur');
    expect(world.backend.argsFor('createJar')['owned'], isTrue);
  });

  testWidgets('a guest\'s existing pages are connected when the app opens, '
      'without a set', (tester) async {
    final world = await _world(user: _guest, pages: {
      _guest: {'band_a': 'jar_a', 'band_b': 'jar_b', 'band_c': null},
    });
    await _open(tester, world);

    expect(
        world.claims,
        unorderedEquals(
            [_routed('jar_a', 'band_a'), _routed('jar_b', 'band_b')]),
        reason: 'the idle band\'s page takes tips too');

    // Coming back to the app asks nothing again.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(world.claims, hasLength(2));
  });

  for (final user in [_guest, _google]) {
    testWidgets('a new page is connected as soon as it is made '
        '(${user.kind.name})', (tester) async {
      final world = await _world(user: user, pages: {
        user: {'band_1': null},
      });
      await _open(tester, world);
      expect(world.claims, isEmpty);

      expect(await _saveNewPage(world, 'jar_new'), isTrue);
      await tester.pumpAndSettle();

      expect(world.claims, [_routed('jar_new', 'band_1')]);
    });
  }

  testWidgets('no network at the start: the page is connected when the artist '
      'comes back', (tester) async {
    var offline = true;
    final world = await _world(user: _guest, pages: {
      _guest: {'band_g': 'jar_g'},
    }, routes: {
      'claimJar': (_) =>
          offline ? throw FakeFunctionsException('unavailable') : const {},
    });
    await _open(tester, world);
    expect(world.claims, hasLength(1));

    offline = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(world.claims, hasLength(2));

    await tester.pump(const Duration(minutes: 5));
    expect(world.claims, hasLength(2), reason: 'connected: nothing to retry');
  });

  for (final (code, message) in [
    ('unauthenticated', 'unauthorized'),
    ('resource-exhausted', 'refused'),
  ]) {
    testWidgets('a page the server refused ($code) is tried again when the '
        'artist comes back', (tester) async {
      var refusing = true;
      final world = await _world(user: _guest, pages: {
        _guest: {'band_g': 'jar_g'},
      }, routes: {
        'claimJar': (_) =>
            refusing ? throw FakeFunctionsException(code, message) : const {},
      });
      await _open(tester, world);
      await tester.pump(const Duration(minutes: 5));
      expect(world.claims, hasLength(1), reason: 'no hammering meanwhile');

      refusing = false;
      for (var i = 0; i < 2; i++) {
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
      }
      expect(world.claims, hasLength(2),
          reason: 'one more try, and none once connected');
    });
  }

  testWidgets('a move into the account connects every moved page, and only '
      'once its profile has left the device', (tester) async {
    late final _World world;
    final onDeviceAtClaim = <bool>[];
    world = await _world(user: _google, pages: {
      _google: {'band_x': null},
    }, routes: {
      'claimJar': (data) {
        onDeviceAtClaim.add(world.store.hasBand(data['bandId'] as String));
        return const {};
      },
    });
    final secure = world.container.read(secureStoreProvider);
    for (final id in ['band_m', 'band_n']) {
      await world.store.saveRelayJar(id, RelayJar.fromJson(_jarJson('jar_$id')));
      await secure.writeRelaySecret(id, 'sec_jar_$id');
    }
    await world.store.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: 'band_m', name: 'M', createdAtMs: 1),
      BandAccount(id: 'band_n', name: 'N', createdAtMs: 2),
    ], activeId: 'band_m'));
    await _open(tester, world);

    await CloudMigrator(local: world.store, secure: secure, db: world.db)
        .uploadLocalBands(_google.uid);
    await tester.pumpAndSettle();

    expect(
        world.claims,
        unorderedEquals([
          _routed('jar_band_m', 'band_m'),
          _routed('jar_band_n', 'band_n'),
        ]));
    expect(onDeviceAtClaim, everyElement(isFalse));
  });

  testWidgets('a move that stopped halfway leaves the page with the profile '
      'on the device', (tester) async {
    final world = await _world(user: _google, pages: {
      _google: {'band_m': 'jar_m', 'band_x': 'jar_x'},
    });
    // In the account already, and still here.
    await world.store.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: 'band_m', name: 'M', createdAtMs: 1),
    ], activeId: 'band_m'));
    await _open(tester, world);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(world.claims, [_routed('jar_x', 'band_x')]);

    await world.store.saveAccountsRegistry(
        const AccountsRegistry(accounts: [], activeId: ''));
    await tester.pumpAndSettle();
    expect(world.claims,
        [_routed('jar_x', 'band_x'), _routed('jar_m', 'band_m')]);
  });

  testWidgets('an artist without an account never claims a page',
      (tester) async {
    final world = await _world();
    world.auth.user = const AuthUser(
        uid: 'uid_transport', kind: AccountKind.anonymous);
    await _open(tester, world);
    expect(await _saveNewPage(world, 'jar_l'), isTrue);
    await tester.pumpAndSettle();

    expect(world.container.read(relayAuthProvider).ownsJars, isFalse);
    expect(world.claims, isEmpty);
  });

  test('a page made on the local profile is not a guest\'s, even where the '
      'relay borrows that guest\'s sign-in', () async {
    final world = await _world(user: _guest, pages: {_guest: {}});
    expect(world.container.read(relayAuthProvider).ownsJars, isTrue);

    await world.container
        .read(accountsDirectoryProvider.notifier)
        .setActive(kLocalAccountId);
    expect(world.container.read(relayAuthProvider).ownsJars, isFalse);
  });

  testWidgets('adding Google to the guest account keeps the page with it',
      (tester) async {
    final world = await _world(user: _guest, pages: {
      _guest: {'band_g': 'jar_g'},
    });
    await _open(tester, world);
    expect(world.claims, [_routed('jar_g', 'band_g')]);

    await world.container
        .read(authControllerProvider.notifier)
        .signInWithGoogle(linkTo: _guest.uid);
    await tester.pumpAndSettle();

    final user = world.container.read(authControllerProvider).user!;
    expect(user.uid, _guest.uid);
    expect(user.kind, AccountKind.google);
    expect(world.container.read(relayAuthProvider).ownsJars, isTrue);
    expect(world.claims, everyElement(_routed('jar_g', 'band_g')));
  });

  testWidgets('signing in to another account leaves the guest\'s page with '
      'the guest', (tester) async {
    final world = await _world(user: _guest, pages: {
      _guest: {'band_g': 'jar_g'},
      _google: {'band_x': 'jar_x'},
    });
    await _open(tester, world);
    expect(world.claims, [_routed('jar_g', 'band_g')]);

    world.auth.nextUser = _google;
    await world.container
        .read(authControllerProvider.notifier)
        .signInWithGoogle();
    await tester.pumpAndSettle();

    expect(world.container.read(accountsDirectoryProvider).activeAccountId,
        _google.uid);
    expect(world.claims,
        [_routed('jar_g', 'band_g'), _routed('jar_x', 'band_x')],
        reason: 'the new account claims its own page and nothing else');
  });
}
