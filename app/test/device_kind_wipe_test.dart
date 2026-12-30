import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/push_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/onboarding/profile_pick_screen.dart';
import 'package:live_tips/features/onboarding/welcome_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/features/venue/venue_sign_in_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/features/venue/venue_code_entry.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/venue_providers.dart';

import 'helpers.dart';

/// A keychain that is slow to empty.
class _SlowKeys extends FakeSecureStore {
  _SlowKeys(super.values);

  Completer<void>? gate;

  @override
  Future<void> wipeAll() async {
    await gate?.future;
    await super.wipeAll();
  }
}

/// Changing what a device is wipes it — ALL of it: sessions, directory,
/// profiles, secrets, the venue record, the kind itself.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('wipeDevice signs everything out and erases every local trace',
      () async {
    final store = await seededStore(
      values: {LocalStore.kDeviceKind: 'performer'},
      bandName: 'The Foxes',
      accountValues: {LocalStore.kTipJarBase: '{"id":"jar_1"}'},
    );
    final secure = FakeSecureStore({
      'stripe_api_key_$kTestAccountId': 'rk_live_secret',
      'relay_jar_secret_$kTestAccountId': 'relay_secret',
    });

    // One cloud account signed in, in its own slot.
    var slots = <String, String>{};
    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (name) async => SessionHandles(
          auth: MockFirebaseAuth(), firestore: FakeFirebaseFirestore()),
      closeApp: (_) async {},
    );
    final pending = await sessions.begin();
    await (pending.auth as MockFirebaseAuth).signInWithCustomToken('t');
    final live = await sessions.commit(pending, 'uid_cloud');

    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(secure),
      accountSessionsProvider.overrideWithValue(sessions),
    ]);
    addTearDown(container.dispose);

    await container.read(accountsDirectoryProvider.notifier).upsert(
        const AppAccount(
            id: 'uid_cloud', name: 'Cloud', kind: AccountKind.google));
    expect(container.read(deviceKindProvider), DeviceKind.performer);

    await container.read(deviceKindProvider.notifier).wipeDevice();

    // Every account signed out of its own instance.
    expect(sessions.liveUids, isEmpty);
    expect(live.auth.currentUser, isNull);
    // Every cached secret gone.
    expect(secure.values, isEmpty);
    // Every local profile and blob gone; the kind cleared — back to
    // onboarding, where the device is chosen again.
    expect(store.readAccountsRegistry(), isNull);
    expect(store.readTipJar(kTestAccountId), isNull);
    expect(store.readDeviceKind(), isNull);
    expect(store.readVenueSession(), isNull);
    expect(container.read(deviceKindProvider), isNull);
    expect(container.read(accountsDirectoryProvider).accounts.length, 1,
        reason: 'only the permanent local profile remains');
    expect(container.read(accountsDirectoryProvider).activeAccountId,
        kLocalAccountId);
  });

  group('after the wipe the start page is on screen, without a restart', () {
    final key = ['rk', 'test', 'fake0000abcd'].join('_');

    /// The app as it starts on a device that has [atStart] in its keychain.
    Future<ProviderContainer> launch(
      WidgetTester tester, {
      required DeviceKind kind,
      String? atStart,
      bool cloud = false,
    }) async {
      await tester.binding.setSurfaceSize(const Size(700, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = await seededStore(
          values: {LocalStore.kDeviceKind: kind.name}, bandName: 'The Foxes');
      await store.saveTipJar(kTestAccountId, TipJar.demo);
      var slots = <String, String>{};
      final sessions = AccountSessions(
        readSlots: () => slots,
        saveSlots: (next) async => slots = Map.of(next),
        openApp: (_) async => SessionHandles(
            auth: MockFirebaseAuth(
                mockUser: MockUser(uid: 'uid_cloud', email: 'c@example.com')),
            firestore: FakeFirebaseFirestore()),
        closeApp: (_) async {},
      );
      if (cloud) {
        await tester.runAsync(() async {
          final pending = await sessions.begin();
          await (pending.auth as MockFirebaseAuth).signInWithCustomToken('t');
          final session = await sessions.commit(pending, 'uid_cloud');
          await session.firestore!.doc('users/uid_cloud/bands/acc_cloud').set({
            'name': 'Neon Foxes',
            'createdAtMs': 1,
            'tipJar': TipJar.demo.toJson(),
          });
        });
        await store.saveAccountsDirectory(AccountsDirectory.initial()
            .withAccount(const AppAccount(
                id: 'uid_cloud', name: 'Cloud', kind: AccountKind.google))
            .withActive('uid_cloud'));
      }
      await tester.pumpWidget(ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(store),
          secureStoreProvider.overrideWithValue(_SlowKeys({
            if (atStart != null && !cloud)
              'stripe_api_key_$kTestAccountId': atStart,
          })),
          initialApiKeyProvider.overrideWithValue(atStart),
          initialRelaySecretProvider.overrideWithValue('relay-secret'),
          accountSessionsProvider.overrideWithValue(sessions),
          deviceIdProvider.overrideWithValue('dev_phone'),
          functionsProvider.overrideWithValue(null),
          pushServiceProvider.overrideWithValue(PushService(messaging: null)),
          venueCameraAvailableProvider.overrideWithValue(false),
          stripeHttpClientProvider.overrideWithValue(() => MockClient(
              (_) async => throw http.ClientException('offline'))),
        ],
        child: const LiveTipsApp(),
      ));
      await tester.pump();
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pump(const Duration(seconds: 1));
      return ProviderScope.containerOf(
          tester.element(find.byType(LiveTipsApp)));
    }

    Future<void> expectStartPage(
        WidgetTester tester, ProviderContainer container) async {
      await tester.pump();
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ProfilePickScreen), findsNothing);
      expect(find.byType(WelcomeScreen), findsOneWidget);
      final app = container.read(appStateProvider);
      expect(app.apiKey, isNull, reason: 'a wiped key is gone');
      expect(app.relaySecret, isNull, reason: 'and so is the other secret');
    }

    for (final cloud in [false, true]) {
      for (final (what, atStart, dead) in [
        ('a working key', key, false),
        ('a dead key', key, true),
        ('no key at the start', null, false),
      ]) {
        testWidgets('${cloud ? 'an account' : 'no account'}, $what',
            (tester) async {
          final container = await launch(tester,
              kind: DeviceKind.performer, atStart: atStart, cloud: cloud);
          expect(find.byType(AppShell), findsOneWidget);
          final app = container.read(appStateProvider.notifier);
          if (dead) {
            app.stripeKeyRefused(container.read(appStateProvider).keyInUse);
          }
          await tester.runAsync(
              () => container.read(deviceKindProvider.notifier).wipeDevice());
          await expectStartPage(tester, container);
          await tester.pumpWidget(const SizedBox());
        });
      }
    }

    testWidgets('the sign-in page of a shared device', (tester) async {
      final container =
          await launch(tester, kind: DeviceKind.venue, atStart: key);
      expect(find.byType(VenueSignInScreen), findsOneWidget);
      final out = find.text("This isn't a venue device");
      await tester.ensureVisible(out);
      await tester.tap(out);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wipe and start over'));
      await expectStartPage(tester, container);
      await tester.pumpWidget(const SizedBox());
    });

    /// Wipes with [out], the button that asks for it, and looks at the page
    /// meanwhile.
    Future<void> wipeWith(
        WidgetTester tester, ProviderContainer container, Finder out) async {
      final gate = Completer<void>();
      (container.read(secureStoreProvider) as _SlowKeys).gate = gate;
      await tester.ensureVisible(out);
      await tester.tap(out);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wipe and start over'));
      await tester.pump();
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pump(const Duration(seconds: 1));
      expect(container.read(deviceKindProvider), isNotNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Neither a tap nor "Back" gets through.
      await tester.tap(out, warnIfMissed: false);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Wipe this device?'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.complete();
      await expectStartPage(tester, container);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }

    testWidgets('and a spinner takes every tap until then: a shared device',
        (tester) async {
      final container = await launch(tester, kind: DeviceKind.venue);
      await wipeWith(
          tester, container, find.text("This isn't a venue device"));
    });

    testWidgets('and a spinner takes every tap until then: Settings',
        (tester) async {
      final container = await launch(tester, kind: DeviceKind.performer);
      await tester.tap(find.text('Settings').last);
      await tester.pump(const Duration(seconds: 1));
      final row = find.text('My own device');
      await tester.scrollUntilVisible(row, 200,
          scrollable: find.byType(Scrollable).last);
      await wipeWith(tester, container, row);
    });
  });
}
