import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_connection.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';

import 'helpers.dart';

/// TIP-171: the artist changes the ways to pay while a set runs, on this device
/// or on another one. The QR code on the stage keeps working, the set can always
/// be reached, and Settings tells the truth about Stripe.

const _maya = AuthUser(
    uid: 'maya', kind: AccountKind.google, providers: [AccountKind.google]);
const _band = 'band_1';
final _link = tipLink('https://buy.stripe.com/test_own');
const _page = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://tip.live.tips/t/jar_1',
  artistName: 'Maya',
  currency: 'eur',
  revolutUsername: 'maya',
  createdAtMs: 1,
);
const _connection = <String, dynamic>{
  'livemode': false,
  'keyHint': 'rk_test_…wxyz',
  'custody': StripeConnection.kDeviceCustody,
  'connectionId': 'conn_1',
  'endpointId': 'we_1',
  'connectedAtMs': 1,
};
const _late = 'Stripe has not reached us yet';

String _running(String method) =>
    'A set is running. Stop it first, then remove $method.';
const _runningStripe =
    'A set is running. Stop it first, then disconnect Stripe.';

void main() {
  late FakeFirebaseFirestore db;
  late LocalStore store;
  late List<String> deleted;
  late List<String> disconnected;

  /// What the app asked the tip page to do.
  late List<String> asked;

  /// The band of the account has [page] and [link], and Stripe with the link.
  Future<void> seed({RelayJar? page, TipJar? link}) async {
    await db.doc('users/${_maya.uid}/bands/$_band').set({
      'name': 'Maya',
      'createdAtMs': 1,
      if (link != null) ...{
        'tipJar': link.toJson(),
        'stripeConnection': _connection,
      },
      'relayJar': ?page?.toJson(),
      'bandSettings':
          BandSettings(qrMode: page == null ? QrMode.stripe : QrMode.connected)
              .toJson(),
    });
    await store.saveActiveCloudBand(_maya.uid, _band);
    await store.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      AppAccount(id: _maya.uid, name: 'Maya', kind: _maya.kind),
    ], activeAccountId: _maya.uid));
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    deleted = [];
    disconnected = [];
    asked = [];
    store = await seededStore(bandName: 'Maya');
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<ProviderContainer> device(WidgetTester tester, String id,
      {bool account = true, List<Override> more = const []}) async {
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore({
        '${SecureStore.kRelaySecretBase}_${account ? _band : kTestAccountId}':
            'sec_jar_1',
      })),
      if (account) ...[
        firestoreProvider.overrideWithValue(db),
        authServiceProvider.overrideWithValue(FakeAuthService(user: _maya)),
        accountCallablesProvider.overrideWithValue((_) => (name, args) async {
              if (name == 'stripeDisconnect') {
                disconnected.add(args['bandId'] as String);
              }
              return const {};
            }),
      ],
      deviceIdProvider.overrideWithValue(id),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
      relayClientProvider.overrideWithValue(RelayClient(
          auth: FakeRelayAuth(owned: account),
          invoke: (name, args) async {
            asked.add(name);
            if (name == 'deleteJar') deleted.add(args['jarId'] as String);
            return const {};
          })),
      ...more,
    ]);
    addTearDown(container.dispose);
    container.read(appStateProvider);
    await settle(tester);
    return container;
  }

  /// [screen] on device [on], over an empty page.
  Future<void> show(
      WidgetTester tester, ProviderContainer on, Widget screen) async {
    tester.view
      ..physicalSize = const Size(600, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      key: UniqueKey(),
      container: on,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const Scaffold(body: Text('Settings')),
      ),
    ));
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.tap(what);
    await settle(tester);
  }

  Finder answer(String text) => find.descendant(
      of: find.byType(AlertDialog), matching: find.text(text));

  Future<void> start(WidgetTester tester, ProviderContainer on) async {
    await tester.runAsync(
        () => on.read(liveSessionProvider.notifier).start(goalMinor: 10000));
    await settle(tester);
    expect(on.read(liveSessionProvider), isNotNull);
  }

  Future<void> stop(WidgetTester tester, ProviderContainer on) async {
    await tester.runAsync(() => on.read(liveSessionProvider.notifier).stop());
    await settle(tester);
  }

  /// Another device, or one that is gone, says that a set of [band] runs.
  Future<void> setElsewhere(WidgetTester tester, String band,
      {bool gone = false}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await tester
        .runAsync(() => db.doc('users/${_maya.uid}/live/current').set({
              'active': true,
              'bandId': band,
              'sessionId': 'set_1',
              'startedAtMs': now,
              'goalMinor': 10000,
              'currency': 'eur',
              'leaderDeviceId': 'tablet',
              'leaderLeaseUntilMs': gone ? now - 600000 : now + 45000,
            }));
  }

  Override noAnswer() => setOnServerProvider.overrideWithValue((_) async =>
      throw FirebaseException(plugin: 'firestore', code: 'unavailable'));

  group('the last method', () {
    Future<void> remove(WidgetTester tester, ProviderContainer on) async {
      await show(
          tester, on, const RelayMethodScreen(method: TipMethod.revolut));
      await tap(tester, find.text('Remove Revolut'));
      await tap(tester, answer('Remove Revolut'));
    }

    testWidgets('stays while the set runs on another device, and goes after it',
        (tester) async {
      await seed(page: _page);
      final tablet = await device(tester, 'tablet');
      final phone = await device(tester, 'phone');
      await start(tester, tablet);
      await remove(tester, phone);
      expect(deleted, isEmpty);
      expect(find.text(_running('Revolut')), findsOneWidget);
      expect(phone.read(appStateProvider).relayJar?.revolutUsername, 'maya');
      expect(tablet.read(appStateProvider).activeQrUrl, _page.tipUrl);

      await stop(tester, tablet);
      await tap(tester, find.text('Remove Revolut'));
      await tap(tester, answer('Remove Revolut'));
      expect(deleted, ['jar_1']);
      expect(phone.read(appStateProvider).relayJar, isNull);
    });

    for (final account in [true, false]) {
      testWidgets(
          'stays while the set runs here, '
          '${account ? 'in' : 'without'} an account', (tester) async {
        account
            ? await seed(page: _page)
            : await store.saveRelayJar(kTestAccountId, _page);
        final phone = await device(tester, 'phone', account: account);
        await start(tester, phone);
        await remove(tester, phone);
        expect(deleted, isEmpty);
        expect(find.text(_running('Revolut')), findsOneWidget);
        expect(phone.read(appStateProvider).activeQrUrl, _page.tipUrl);
        await stop(tester, phone);
      });
    }

    testWidgets('stays without a word from the server', (tester) async {
      await seed(page: _page);
      final phone = await device(tester, 'phone', more: [noAnswer()]);
      await remove(tester, phone);
      expect(deleted, isEmpty);
      expect(find.text('No connection. Check the network and try again.'),
          findsOneWidget);
      expect(phone.read(appStateProvider).relayJar?.jarId, 'jar_1');
    });

    for (final (what, band, gone) in [
      ('of another profile', 'band_2', false),
      ('of a device that is gone', _band, true),
    ]) {
      testWidgets('goes during a set $what', (tester) async {
        await seed(page: _page);
        await setElsewhere(tester, band, gone: gone);
        final phone = await device(tester, 'phone');
        await remove(tester, phone);
        expect(deleted, ['jar_1']);
      });
    }

    testWidgets('stays with its songs, also when they are about to change',
        (tester) async {
      // A change of the currency broke off: the page did not get it.
      await seed(link: _link, page: _page.copyWith(currency: 'usd'));
      await tester.runAsync(
          () => db.doc('users/${_maya.uid}/bands/$_band').update({
                'bandSettings': const BandSettings(
                    songRequests: SongRequestSettings(
                        enabled: true,
                        defaultPriceMinor: 500,
                        currency: 'usd',
                        methods: [
                          'revolut'
                        ],
                        songs: [
                          SongEntry(id: 'sng_a', title: 'Blackbird'),
                        ])).toJson(),
              }));
      await setElsewhere(tester, _band);
      final phone = await device(tester, 'phone');
      asked.clear();
      await remove(tester, phone);
      expect(find.text(_running('Revolut')), findsOneWidget);
      expect(asked, isEmpty);
    });

    testWidgets('one of several goes during a set, and a method can change',
        (tester) async {
      await seed(page: _page.copyWith(monzoUsername: 'maya'));
      final tablet = await device(tester, 'tablet');
      final phone = await device(tester, 'phone');
      await start(tester, tablet);
      await show(
          tester, phone, const RelayMethodScreen(method: TipMethod.revolut));
      await tap(tester, find.text('Remove Revolut'));
      expect(phone.read(appStateProvider).relayJar?.hasRevolut, isFalse);

      await show(
          tester, phone, const RelayMethodScreen(method: TipMethod.monzo));
      await tester.enterText(find.byType(TextField), 'mayalive');
      await tap(tester, find.text('Save'));
      expect(phone.read(appStateProvider).relayJar?.monzoUsername, 'mayalive');
      expect(deleted, isEmpty);
      await stop(tester, tablet);
    });
  });

  group('Home without a way to pay', () {
    testWidgets('leads back into the running set', (tester) async {
      await seed(link: _link);
      final phone = await device(tester, 'phone');
      await start(tester, phone);
      await tester.runAsync(() => phone
          .read(appStateProvider.notifier)
          .disconnectStripe(phone.read(accountDataRepositoryProvider), _band));
      expect(phone.read(appStateProvider).connected, isFalse);
      await show(tester, phone, const AppShell());
      expect(find.textContaining('Return to session'), findsOneWidget);
      expect(find.text('Set it up'), findsNothing);
      expect(find.text('Go live'), findsNothing);

      await stop(tester, phone);
      expect(find.textContaining('Return to session'), findsNothing);
      expect(find.text('Set it up'), findsOneWidget);
    });

    testWidgets('leads back into a set that the app was closed on',
        (tester) async {
      await store.saveTipJar(kTestAccountId, _link);
      await store.saveRelayJar(kTestAccountId, _page);
      final before = await device(tester, 'phone', account: false);
      await start(tester, before);
      await tester.runAsync(() async {
        await store.clearTipJar(kTestAccountId);
        await store.clearRelayJar(kTestAccountId);
      });

      final phone = await device(tester, 'phone', account: false);
      expect(phone.read(appStateProvider).connected, isFalse);
      await show(tester, phone, const AppShell());
      expect(find.text('Resume session'), findsOneWidget);
      expect(find.byTooltip('Discard it'), findsOneWidget);
      // It would lead to a stage without a QR code.
      expect(find.text('Go live'), findsNothing);
      await tester.runAsync(
          () => phone.read(liveSessionProvider.notifier).discardStored());
      await settle(tester);
      expect(find.text('Set it up'), findsOneWidget);
      await stop(tester, before);
    });
  });

  testWidgets('the first report of Stripe is heard during a set, and nothing '
      'else changes', (tester) async {
    await seed(link: _link, page: _page);
    final phone = await device(tester, 'phone');
    await start(tester, phone);
    await show(tester, phone, const StripeKeyScreen());
    expect(find.text(_late), findsOneWidget);
    final before = phone.read(appStateProvider);

    Future<void> change(Map<String, Object?> data) async {
      await tester.runAsync(
          () => db.doc('users/${_maya.uid}/bands/$_band').update(data));
      await settle(tester);
    }

    // Another connection, made on another device, is not the set's.
    await change({
      'stripeConnection': {
        ..._connection,
        'connectionId': 'conn_2',
        'verifiedAtMs': 5,
      },
    });
    expect(phone.read(appStateProvider).stripeConnection,
        before.stripeConnection);

    await change({
      'stripeConnection': {..._connection, 'verifiedAtMs': 5},
      'tipJar': {
        ..._link.toJson(),
        'url': 'https://buy.stripe.com/test_other',
        'currency': 'usd',
      },
      'relayJar': {..._page.toJson(), 'currency': 'usd'},
    });
    expect(find.text(_late), findsNothing);
    final now = phone.read(appStateProvider);
    expect(now.stripeConnection?.verified, isTrue);
    expect(now.tipJar, same(before.tipJar));
    expect(now.relayJar, same(before.relayJar));
    expect(now.apiKey, before.apiKey);
    expect(now.keyInUse, before.keyInUse);
    expect(now.activeQrUrl, before.activeQrUrl);
    expect(now.currency, before.currency);
    await stop(tester, phone);
  });

  group('"Disconnect Stripe"', () {
    Future<void> disconnect(WidgetTester tester, ProviderContainer on) async {
      await show(tester, on, const StripeKeyScreen());
      await tap(tester, find.text('Disconnect Stripe'));
      await tap(tester, answer('Disconnect anyway'));
    }

    testWidgets('waits for the end of a set whose QR code opens Stripe',
        (tester) async {
      await seed(link: _link);
      final tablet = await device(tester, 'tablet');
      final phone = await device(tester, 'phone');
      await start(tester, tablet);
      expect(tablet.read(appStateProvider).activeQrUrl, _link.url);
      await disconnect(tester, phone);
      expect(disconnected, isEmpty);
      expect(find.text(_runningStripe), findsOneWidget);
      expect(phone.read(appStateProvider).tipJar, isNotNull);

      await stop(tester, tablet);
      await tap(tester, find.text('Disconnect Stripe'));
      await tap(tester, answer('Disconnect anyway'));
      expect(disconnected, [_band]);
      expect(phone.read(appStateProvider).tipJar, isNull);
    });

    testWidgets('waits on the device of the set, without an account',
        (tester) async {
      await store.saveTipJar(kTestAccountId, _link);
      final phone = await device(tester, 'phone', account: false, more: [
        initialApiKeyProvider.overrideWithValue('rk_${'test'}_1234567890wxyz'),
      ]);
      await start(tester, phone);
      await show(tester, phone, const StripeKeyScreen());
      await tap(tester, find.text('Disconnect Stripe'));
      await tap(tester, answer('Disconnect'));
      expect(find.text(_runningStripe), findsOneWidget);
      expect(phone.read(appStateProvider).activeQrUrl, _link.url);
      await stop(tester, phone);
    });

    testWidgets('does nothing without a word from the server', (tester) async {
      await seed(link: _link);
      final phone = await device(tester, 'phone', more: [noAnswer()]);
      await disconnect(tester, phone);
      expect(disconnected, isEmpty);
      expect(
          find.text('Stripe was not disconnected. Check the network, then try '
              'again.'),
          findsOneWidget);
    });

    testWidgets('waits, too, when the tip page has no other way to pay',
        (tester) async {
      await seed(
          link: _link,
          page: RelayJar.fromJson(_page.toJson()..remove('revolutUsername')));
      final tablet = await device(tester, 'tablet');
      final phone = await device(tester, 'phone');
      await start(tester, tablet);
      expect(tablet.read(appStateProvider).activeQrUrl, _page.tipUrl);
      await disconnect(tester, phone);
      expect(disconnected, isEmpty);
      expect(find.text(_runningStripe), findsOneWidget);
      await stop(tester, tablet);
    });

    testWidgets('waits, too, when the QR code opens a tip page with Revolut',
        (tester) async {
      await seed(link: _link, page: _page);
      final tablet = await device(tester, 'tablet');
      final phone = await device(tester, 'phone');
      await start(tester, tablet);
      await disconnect(tester, phone);
      expect(disconnected, isEmpty);
      expect(find.text(_runningStripe), findsOneWidget);
      await stop(tester, tablet);
    });

    // The stage goes on with what it had when the set began, and this device
    // knows only what the profile has now.
    Future<void> change(WidgetTester tester, Map<String, Object?> data) async {
      await tester.runAsync(
          () => db.doc('users/${_maya.uid}/bands/$_band').update(data));
      await settle(tester);
    }

    testWidgets('waits when Revolut came during the set', (tester) async {
      await seed(link: _link);
      final tablet = await device(tester, 'tablet');
      final phone = await device(tester, 'phone');
      await start(tester, tablet);
      await change(tester, {
        'relayJar': _page.toJson(),
        'bandSettings': const BandSettings(qrMode: QrMode.connected).toJson(),
      });
      expect(phone.read(appStateProvider).activeQrUrl, _page.tipUrl);
      expect(tablet.read(appStateProvider).tipJar?.url, _link.url);
      await disconnect(tester, phone);
      expect(disconnected, isEmpty);
      expect(find.text(_runningStripe), findsOneWidget);
      await stop(tester, tablet);
    });

    testWidgets('waits when the QR code was switched to the tip page during '
        'the set', (tester) async {
      await seed(link: _link, page: _page);
      await change(tester, {
        'bandSettings': const BandSettings(qrMode: QrMode.stripe).toJson(),
      });
      final tablet = await device(tester, 'tablet');
      final phone = await device(tester, 'phone');
      await start(tester, tablet);
      expect(tablet.read(appStateProvider).activeQrUrl, _link.url);
      await change(tester, {
        'bandSettings': const BandSettings(qrMode: QrMode.connected).toJson(),
      });
      expect(phone.read(appStateProvider).activeQrUrl, _page.tipUrl);
      await disconnect(tester, phone);
      expect(disconnected, isEmpty);
      expect(find.text(_runningStripe), findsOneWidget);
      await stop(tester, tablet);
    });

    testWidgets('waits when another device removed Revolut and this one is in '
        'the set', (tester) async {
      await seed(link: _link, page: _page);
      final phone = await device(tester, 'phone');
      await start(tester, phone);
      await change(tester, {
        'relayJar': (_page.toJson()..remove('revolutUsername')),
      });
      expect(phone.read(appStateProvider).relayJar?.hasRevolut, isTrue);
      await disconnect(tester, phone);
      expect(disconnected, isEmpty);
      expect(find.text(_runningStripe), findsOneWidget);
      await stop(tester, phone);
    });
  });

  group('deleting the profile asks the server', () {
    Future<void> delete(WidgetTester tester, ProviderContainer on) async {
      await show(tester, on, const AccountDetailsScreen());
      await tap(tester, find.text('Delete this profile'));
      await tester.enterText(
          find.descendant(
              of: find.byType(AlertDialog), matching: find.byType(TextField)),
          'DELETE');
      await tester.pump();
      await tap(
          tester,
          find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(FilledButton)));
    }

    /// This device was cut off, and has not heard of any set.
    Override deaf() => activeSessionProvider
        .overrideWith((ref) => Stream<ActiveSessionInfo?>.value(null));

    for (final (what, more, text) in [
      (
        'about a set it has not heard of',
        <Override>[],
        'Stop the live session before removing a profile.'
      ),
      (
        'and deletes nothing without an answer',
        [noAnswer()],
        "Can't delete this profile right now — its cloud data is unreachable. "
            'Nothing was deleted; try again online.'
      ),
    ]) {
      testWidgets(what, (tester) async {
        await seed(page: _page);
        await setElsewhere(tester, _band);
        final phone = await device(tester, 'phone', more: [deaf(), ...more]);
        await delete(tester, phone);
        expect(deleted, isEmpty);
        expect(find.text(text), findsOneWidget);
        expect(phone.read(appStateProvider).relayJar?.jarId, 'jar_1');
      });
    }

    testWidgets('and goes on without a set', (tester) async {
      await seed(page: _page);
      final phone = await device(tester, 'phone', more: [deaf()]);
      await delete(tester, phone);
      expect(deleted, ['jar_1']);
    });
  });
}
