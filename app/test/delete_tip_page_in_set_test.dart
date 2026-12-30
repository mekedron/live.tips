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
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/tip_page/tip_page_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// TIP-161: "Delete tip page" while a set runs. The stage may still show the QR
/// code of the page, also after "My own tip page" was switched off elsewhere.

const _maya = AuthUser(
    uid: 'maya', kind: AccountKind.google, providers: [AccountKind.google]);
const _band = 'band_1';
const _link = TipJar(
  productId: 'prod_1',
  priceId: 'price_1',
  paymentLinkId: 'plink_1',
  url: 'https://buy.stripe.com/test_own',
  currency: 'eur',
  displayName: 'Maya',
  livemode: false,
  thankYouMessage: 'Cheers!',
);
const _page = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://tip.live.tips/t/jar_1',
  artistName: 'Maya',
  currency: 'eur',
  createdAtMs: 1,
);
const _running = 'A set is running. Stop it first, then delete the page.';

void main() {
  late FakeFirebaseFirestore db;
  late LocalStore store;
  late List<String> deleted;

  setUp(() async {
    db = FakeFirebaseFirestore();
    deleted = [];
    store = await seededStore();
    for (final (id, name) in [(_band, 'Maya'), ('band_2', 'Night Shift')]) {
      await db.doc('users/${_maya.uid}/bands/$id').set({
        'name': name,
        'createdAtMs': id == _band ? 1 : 2,
        if (id == _band) ...{
          'tipJar': _link.toJson(),
          'relayJar': _page.toJson(),
        },
        'bandSettings': const BandSettings().toJson(),
      });
    }
    await store.saveActiveCloudBand(_maya.uid, _band);
    await store.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      AppAccount(id: _maya.uid, name: 'Maya', kind: _maya.kind),
    ], activeAccountId: _maya.uid));
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<ProviderContainer> device(WidgetTester tester, String id,
      {List<Override> more = const []}) async {
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      firestoreProvider.overrideWithValue(db),
      authServiceProvider.overrideWithValue(FakeAuthService(user: _maya)),
      deviceIdProvider.overrideWithValue(id),
      newFlowReleaseProvider.overrideWithValue(NewFlow.everyone),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
      relayClientProvider.overrideWithValue(RelayClient(
          auth: FakeRelayAuth(owned: true),
          invoke: (name, args) async {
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

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.tap(what);
    await settle(tester);
  }

  /// [on] switches "My own tip page" off, and the artist wants to delete it.
  Future<void> switchOffAndDelete(
      WidgetTester tester, ProviderContainer on) async {
    tester.view
      ..physicalSize = const Size(600, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: on,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const TipPageScreen(),
      ),
    ));
    await settle(tester);
    await tap(tester, find.byType(Switch));
    expect(on.read(appStateProvider).band.qrMode, QrMode.stripe);
    await tap(tester, find.text('Delete tip page'));
    await tap(tester, find.text('Delete'));
  }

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

  testWidgets('on another device: the page stays, and goes after the set',
      (tester) async {
    final tablet = await device(tester, 'tablet');
    final phone = await device(tester, 'phone');
    await start(tester, tablet);
    await switchOffAndDelete(tester, phone);
    expect(find.text(_running), findsOneWidget);
    expect(deleted, isEmpty);
    expect(phone.read(appStateProvider).relayJar?.jarId, 'jar_1');
    // What the stage still shows.
    expect(tablet.read(appStateProvider).activeQrUrl, _page.tipUrl);

    await stop(tester, tablet);
    await tap(tester, find.text('Delete tip page'));
    await tap(tester, find.text('Delete'));
    expect(deleted, ['jar_1']);
    expect(phone.read(appStateProvider).relayJar, isNull);
  });

  testWidgets('on this device', (tester) async {
    final phone = await device(tester, 'phone');
    await start(tester, phone);
    await switchOffAndDelete(tester, phone);
    expect(find.text(_running), findsOneWidget);
    expect(deleted, isEmpty);
    await stop(tester, phone);
  });

  testWidgets('of another profile, or of a device that is gone, holds nothing '
      'up', (tester) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final (band, lease) in [
      ('band_2', now + 45000),
      (_band, now - 10 * 60 * 1000),
    ]) {
      deleted.clear();
      await tester.runAsync(() async {
        await db.doc('users/${_maya.uid}/bands/$_band').update({
          'relayJar': _page.toJson(),
          'bandSettings': const BandSettings().toJson(),
        });
        await db.doc('users/${_maya.uid}/live/current').set({
          'active': true,
          'bandId': band,
          'sessionId': 'set_1',
          'startedAtMs': now,
          'goalMinor': 10000,
          'currency': 'eur',
          'leaderDeviceId': 'tablet',
          'leaderLeaseUntilMs': lease,
        });
      });
      final phone = await device(tester, 'phone');
      await switchOffAndDelete(tester, phone);
      expect(deleted, ['jar_1'], reason: band);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('without a word from the server the page stays', (tester) async {
    final phone = await device(tester, 'phone', more: [
      setOnServerProvider.overrideWithValue((_) async =>
          throw FirebaseException(plugin: 'firestore', code: 'unavailable')),
    ]);
    await switchOffAndDelete(tester, phone);
    expect(find.text('No connection. Check the network and try again.'),
        findsOneWidget);
    expect(deleted, isEmpty);
    expect(phone.read(appStateProvider).relayJar?.jarId, 'jar_1');
  });
}
