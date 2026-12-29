import 'dart:async';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Notes in [requests] that a request goes out through the app [name]: its
/// address and its signature both come from [app].
class _Functions extends Fake implements FirebaseFunctions {
  _Functions(this.name, this.requests);

  final String name;
  final List<String> requests;

  @override
  FirebaseApp get app {
    requests.add(name);
    throw UnimplementedError('no network in a test');
  }
}

/// A database that takes its time to stop, as one without internet does.
class _SlowCopy extends Fake implements StoredCopy {
  final gate = Completer<void>();

  @override
  bool get hasFiles => true;

  @override
  Future<void> flush() async {}

  @override
  Future<void> stop() => gate.future;

  @override
  Future<void>? get underWay => null;

  @override
  Future<void> clear() async {}
}

/// Whose sign-in carries "Delete forever", with the real session code.
void main() {
  const slot = 'acct_slot_0';
  const defaultApp = 'default app';

  AppAccount account(String uid) => AppAccount(
      id: uid, name: uid, kind: AccountKind.google, email: '$uid@example.com');

  MockFirebaseAuth signedIn(String uid, {bool hidden = false}) =>
      MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(
              uid: uid,
              isAnonymous: hidden,
              email: hidden ? null : '$uid@example.com'));

  String saved(LocalStore store) => jsonEncode(
      [for (final kept in store.readStripeLeftovers()) kept.toJson()]);

  /// Taps "Delete forever" for uid_A and returns where requests went. With
  /// [leaving], another device signs this one out of uid_A at that moment.
  Future<List<String>> delete(
    WidgetTester tester, {
    required MockFirebaseAuth inDefaultApp,
    bool ownSlot = true,
    bool leaving = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(600, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await seededStore(bandName: 'The Midnight Foxes');
    final store = LocalStore(await SharedPreferences.getInstance());
    await store.saveAccountsDirectory(AccountsDirectory.initial()
        .withAccount(account('uid_B'))
        .withAccount(account('uid_A'))
        .withActive('uid_A'));
    final requests = <String>[];
    final copy = _SlowCopy();
    var slots = <String, String>{if (ownSlot) 'uid_A': slot};
    final own = signedIn('uid_A');
    final sessions = AccountSessions(
      defaultHandles: SessionHandles(
          auth: inDefaultApp,
          functionsFor: (_) => _Functions(defaultApp, requests)),
      readSlots: () => slots,
      saveSlots: (next) async => slots = next,
      openApp: (_) async => SessionHandles(
          auth: own,
          storedCopy: copy,
          functionsFor: (_) => _Functions(slot, requests)),
      closeApp: (_) async {},
    );
    await tester.runAsync(sessions.restore);
    // As main() does.
    final uid = inDefaultApp.currentUser!.uid;
    if (store.readAccountsDirectory()!.contains(uid)) {
      await sessions.adoptDefault(uid);
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        accountSessionsProvider.overrideWithValue(sessions),
        devicesProvider
            .overrideWith((ref) => Stream.value(const <DeviceInfo>[])),
        activeSessionProvider.overrideWith((ref) => Stream.value(null)),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const SecurityScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final container =
        ProviderScope.containerOf(tester.element(find.byType(SecurityScreen)));
    await tester.ensureVisible(find.text('Delete account'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    if (leaving) {
      unawaited(container.read(leaveAccountProvider)('uid_A'));
      await tester.pump();
      await tester.pump();
      expect(sessions.isAlive('uid_A'), isFalse);
    }
    // The page and the list of accounts say uid_A all the same.
    expect(container.read(authControllerProvider).user?.uid, 'uid_A');
    expect(container.read(accountsDirectoryProvider).activeAccountId, 'uid_A');
    // From an earlier try nobody knows the end of.
    await store
        .keepStripeLeftovers(KeptLeftovers.accountTry('uid_A', atMs: 1));
    final before = saved(store);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Your account and everything in it are gone.'),
        findsNothing);
    if (leaving) {
      expect(requests, isEmpty);
      expect(saved(store), before);
      expect(
          tester
              .widget<OutlinedButton>(
                  find.widgetWithText(OutlinedButton, 'Delete account'))
              .onPressed,
          isNotNull);
    }
    copy.gate.complete();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
    return requests;
  }

  testWidgets('the account signs its own deletion', (tester) async {
    expect(await delete(tester, inDefaultApp: signedIn('uid_B')), [slot]);
  });

  testWidgets('also when it lives in the default app', (tester) async {
    expect(
        await delete(tester, inDefaultApp: signedIn('uid_A'), ownSlot: false),
        [defaultApp]);
  });

  testWidgets(
      'while this device is signed out of it, another account of the artist '
      'does not sign instead', (tester) async {
    expect(
        await delete(tester, inDefaultApp: signedIn('uid_B'), leaving: true),
        isEmpty);
  });

  testWidgets(
      'while this device is signed out of it, the hidden sign-in for tip pages '
      'does not sign instead', (tester) async {
    expect(
        await delete(tester,
            inDefaultApp: signedIn('uid_hidden', hidden: true), leaving: true),
        isEmpty);
  });
}
