import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/first_start/start_name_screen.dart';
import 'package:live_tips/features/first_start/country_picker.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/profile_switcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cache_first_firestore.dart';
import 'helpers.dart';

/// A band that was in use is not an unfinished profile: switching away from it
/// neither offers to discard it nor deletes it (TIP-100). Asked in both places
/// a band can live, on the device and in an account.
const _uid = 'uid_1';
const _used = 'acc_used';
const _other = 'acc_other';

const _artist = AuthUser(
  uid: _uid,
  kind: AccountKind.google,
  displayName: 'Casey',
  email: 'casey@example.com',
);

const _tipJar = TipJar(
  productId: 'prod_1',
  priceId: 'price_1',
  paymentLinkId: 'plink_1',
  url: 'https://buy.stripe.com/x',
  currency: 'eur',
  displayName: 'The Foxes',
  livemode: true,
);

const _relayJar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'The Foxes',
  currency: 'eur',
  revolutUsername: 'foxes',
  createdAtMs: 0,
);

/// The real one reads the band from the notifier that refreshes it, which
/// Riverpod refuses in debug builds only.
class _NoNotice extends RelayLinkNoticeNotifier {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

class _World {
  _World(this.container, this.local, this.db);

  final ProviderContainer container;
  final LocalStore local;
  final FakeFirebaseFirestore db;

  AccountDataRepository get repo =>
      container.read(accountDataRepositoryProvider);
  AppStateNotifier get app => container.read(appStateProvider.notifier);

  List<String> get bands => [for (final b in repo.listBands()) b.id];
}

/// Two bands without a payment method, with [_used] open.
Future<_World> _pump(
  WidgetTester tester, {
  required bool signedIn,
  String usedName = 'The Foxes',
  FakeFirebaseFirestore? account,
}) async {
  await tester.binding.setSurfaceSize(const Size(700, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final local = LocalStore(await SharedPreferences.getInstance());
  final db = account ?? FakeFirebaseFirestore();
  final bands = [
    BandAccount(id: _used, name: usedName, createdAtMs: 1),
    const BandAccount(id: _other, name: 'Night Shift', createdAtMs: 2),
  ];
  if (signedIn) {
    await local.saveAccountsDirectory(AccountsDirectory.initial()
        .withAccount(const AppAccount(
          id: _uid,
          name: 'Casey',
          kind: AccountKind.google,
          email: 'casey@example.com',
        ))
        .withActive(_uid));
    await local.saveActiveCloudBand(_uid, _used);
    for (final band in account == null ? bands : const <BandAccount>[]) {
      await _bandDoc(db, band.id)
          .set({'name': band.name, 'createdAtMs': band.createdAtMs});
    }
  } else {
    await local.saveAccountsRegistry(
        AccountsRegistry(accounts: bands, activeId: _used));
  }
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(local),
    secureStoreProvider.overrideWithValue(FakeSecureStore()),
    initialApiKeyProvider.overrideWithValue(null),
    relayClientProvider.overrideWithValue(fakeRelayClient(FakeCallables())),
    relayLinkNoticeProvider.overrideWith(_NoNotice.new),
    if (signedIn) ...[
      firestoreProvider.overrideWithValue(db),
      authServiceProvider.overrideWithValue(FakeAuthService(user: _artist)),
    ],
  ]);
  addTearDown(container.dispose);
  container.read(appStateProvider);
  await tester.pumpWidget(UncontrolledProviderScope(
    key: UniqueKey(),
    container: container,
    child: MaterialApp(
      localizationsDelegates: kTestL10nDelegates,
      locale: const Locale('en'),
      theme: buildLightTheme(),
      home: const Scaffold(
        body: SetupHomeScreen(),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  expect(container.read(appStateProvider).accountId, _used);
  return _World(container, local, db);
}

DocumentReference<Map<String, dynamic>> _bandDoc(
        FakeFirebaseFirestore db, String id) =>
    db.collection('users').doc(_uid).collection('bands').doc(id);

/// Opens the other band from the Home of [_used], as the artist does.
Future<void> _switchAway(WidgetTester tester, _World world) async {
  await tester.tap(find.descendant(
      of: find.byType(BandNameButton), matching: find.byType(InkWell)));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Night Shift'));
  await tester.pumpAndSettle();
}

/// The first start of the open band in [country], up to the question after the
/// name, and back.
Future<void> _startIn(WidgetTester tester, _World world, String country) async {
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.push(MaterialPageRoute<void>(
      builder: (_) => const StartNameScreen(practice: false)));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'The Foxes');
  await tester.tap(find.byType(CountryRow));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).last, country);
  await tester.pumpAndSettle();
  await tester.tap(find.text(country).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  navigator.popUntil((route) => route.isFirst);
  await tester.pumpAndSettle();
}

Future<void> _expectKept(WidgetTester tester, _World world) async {
  await _switchAway(tester, world);
  expect(find.text('Discard this unfinished profile?'), findsNothing);
  expect(world.container.read(appStateProvider).accountId, _other);
  expect(world.bands, [_used, _other]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final signedIn in [false, true]) {
    group(signedIn ? 'signed in' : 'without an account', () {
      testWidgets('a band with only songs is kept', (tester) async {
        final world = await _pump(tester, signedIn: signedIn);
        await world.app.saveSongRequests(
            world.repo,
            _used,
            const SongRequestSettings(
                songs: [SongEntry(id: 'song_1', title: 'Wonderwall')]));

        await _expectKept(tester, world);
        expect(
            world.repo
                .readBandSettings(_used)
                .songRequests
                .songs
                .single
                .title,
            'Wonderwall');
      });

      testWidgets('a started band with a goal of its own is kept',
          (tester) async {
        final world = await _pump(tester, signedIn: signedIn);
        await _startIn(tester, world, 'Hungary');
        AppState state() => world.container.read(appStateProvider);
        await world.app.updateBand(state().band.copyWith(lastGoalMinor: 10000));
        await tester.pumpAndSettle();
        expect(state().goalMinor, 4000000,
            reason: '100 forint count as no goal, but as a saved setting');

        await _expectKept(tester, world);
        expect(world.repo.readBandSettings(_used).lastGoalMinor, 10000);
      });

      testWidgets('a band with only history is kept', (tester) async {
        final world = await _pump(tester, signedIn: signedIn);
        await world.repo.appendSessionToHistory(
            _used,
            LiveSession(
              id: 'ses_1',
              startedAt: DateTime.utc(2026, 7, 3, 20),
              endedAt: DateTime.utc(2026, 7, 3, 22),
              currency: 'eur',
              goalMinor: 10000,
            ));

        await _expectKept(tester, world);
      });

      testWidgets('a band that lost its tip page is kept', (tester) async {
        final world = await _pump(tester, signedIn: signedIn);
        await world.app.setRelayJar(world.repo, _used, _relayJar, 'secret');
        await world.app.clearRelayJar(world.repo, _used);
        await tester.pumpAndSettle();
        expect(world.container.read(appStateProvider).connected, isFalse);

        await _expectKept(tester, world);
      });

      testWidgets('an unnamed band that lost its tip page is not collected',
          (tester) async {
        final world = await _pump(tester, signedIn: signedIn, usedName: '');
        await world.repo.saveRelayJar(_used, _relayJar);
        await world.repo.deleteRelaySecret(_used);
        await world.repo.clearRelayJar(_used);

        await _expectKept(tester, world);
      });

      testWidgets('a band that was never used is still offered for discarding',
          (tester) async {
        final world = await _pump(tester, signedIn: signedIn);

        await _switchAway(tester, world);
        expect(find.text('Discard this unfinished profile?'), findsOneWidget);
        await tester.tap(find.text('Discard & switch'));
        await tester.pumpAndSettle();
        expect(world.bands, [_other]);
      });

      for (final country in ['Sweden', 'Poland', 'Finland']) {
        testWidgets('a band that was only started in $country is offered too',
            (tester) async {
          final world = await _pump(tester, signedIn: signedIn);
          await _startIn(tester, world, country);
          expect(world.container.read(appStateProvider).activeAccount!.country,
              isNotNull);

          await _switchAway(tester, world);
          expect(
              find.text('Discard this unfinished profile?'), findsOneWidget);
          await tester.tap(find.text('Discard & switch'));
          await tester.pumpAndSettle();
          expect(world.bands, [_other]);
        });
      }

      testWidgets('an unnamed band that was never used is still collected',
          (tester) async {
        final world = await _pump(tester, signedIn: signedIn, usedName: '');
        expect(await world.app.switchAccount(_other), isTrue);
        await tester.pumpAndSettle();
        expect(world.bands, [_other]);
      });
    });
  }

  testWidgets('without an account, a band that lost Stripe is kept',
      (tester) async {
    final world = await _pump(tester, signedIn: false);
    await world.app.setTipJar(world.repo, _used, _tipJar);
    await world.app.disconnectStripe(world.repo, _used);
    await tester.pumpAndSettle();

    await _expectKept(tester, world);
  });

  testWidgets('signed in, a band that another device disconnected from Stripe '
      'is kept', (tester) async {
    final world = await _pump(tester, signedIn: true);
    // What clearConnectionTraces (functions/src/stripe-custody.ts) leaves.
    await _bandDoc(world.db, _used)
        .collection('secrets')
        .doc('v1')
        .set({'stripeKeyDeletedAtMs': 5, 'updatedAtMs': 5});
    await tester.pumpAndSettle();

    await _expectKept(tester, world);
  });

  testWidgets('after a restart, a phone that knew the band was empty asks too',
      (tester) async {
    final db = CacheFirstFirestore(_uid, emptyHistories: true)
      ..report({
        _used: {'name': 'The Foxes', 'createdAtMs': 1},
        _other: {'name': 'Night Shift', 'createdAtMs': 2},
      }, fromCache: false);
    final world = await _pump(tester, signedIn: true, account: db);

    await _switchAway(tester, world);
    expect(find.text('Discard this unfinished profile?'), findsOneWidget);
  });

  testWidgets('a history that only the phone calls empty keeps the band',
      (tester) async {
    final db = CacheFirstFirestore(_uid,
        emptyHistories: true, confirmsHistories: false)
      ..report({
        _used: {'name': 'The Foxes', 'createdAtMs': 1},
        _other: {'name': 'Night Shift', 'createdAtMs': 2},
      }, fromCache: false);
    final world = await _pump(tester, signedIn: true, account: db);
    expect(world.repo.accountHasData(_used), isNull);

    await _expectKept(tester, world);
  });

  testWidgets('a band that another device used while the question was open is '
      'kept', (tester) async {
    final world = await _pump(tester, signedIn: true);
    await _switchAway(tester, world);
    expect(find.text('Discard this unfinished profile?'), findsOneWidget);

    final set = LiveSession(
      id: 'ses_1',
      startedAt: DateTime.utc(2026, 7, 3, 20),
      endedAt: DateTime.utc(2026, 7, 3, 22),
      currency: 'eur',
      goalMinor: 10000,
    );
    final played = _bandDoc(world.db, _used).collection('sessions').doc(set.id);
    await played.set(set.toJson());
    await tester.pumpAndSettle();
    expect(world.repo.accountHasData(_used), isTrue);

    await tester.tap(find.text('Discard & switch'));
    await tester.pumpAndSettle();
    expect(world.container.read(appStateProvider).accountId, _other);
    expect(world.bands, [_used, _other]);
    expect((await played.get()).exists, isTrue);
  });

  testWidgets('without internet nobody can say it, and the band is kept',
      (tester) async {
    final db = CacheFirstFirestore(_uid)
      ..report({
        _used: {'name': 'The Foxes', 'createdAtMs': 1},
        _other: {'name': 'Night Shift', 'createdAtMs': 2},
      }, fromCache: true);
    final world = await _pump(tester, signedIn: true, account: db);
    expect(world.repo.accountHasData(_used), isNull);

    await _expectKept(tester, world);
  });

  testWidgets('the goal of a started band is the same on a second device',
      (tester) async {
    final first = await _pump(tester, signedIn: true);
    await _startIn(tester, first, 'Sweden');
    final doc = (await _bandDoc(first.db, _used).get()).data()!;
    expect(doc, isNot(contains('bandSettings')));

    final second = await _pump(tester, signedIn: true, account: first.db);
    final state = second.container.read(appStateProvider);
    expect(state.currency, 'sek');
    expect(state.goalMinor, 100000);
    expect(state.goalMinor, first.container.read(appStateProvider).goalMinor);
  });

  test('deleting a band on this device takes its mark along', () async {
    SharedPreferences.setMockInitialValues({});
    final local = LocalStore(await SharedPreferences.getInstance());
    await local.clearTipJar(_used);
    expect(local.accountHasData(_used), isFalse,
        reason: 'there was no tip link to lose');

    await local.saveTipJar(_used, _tipJar);
    await local.clearTipJar(_used);
    expect(local.accountHasData(_used), isTrue);

    await local.wipeAccount(_used);
    expect(local.accountHasData(_used), isFalse);
  });

  test('saved settings count even when they are the usual ones', () async {
    SharedPreferences.setMockInitialValues({});
    final local = LocalStore(await SharedPreferences.getInstance());
    await local.saveBandSettings(_used, const BandSettings());
    expect(local.accountHasData(_used), isTrue);
  });
}
