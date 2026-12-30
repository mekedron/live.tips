import 'dart:async';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';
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

/// Hands out a code that another device has scanned. The confirmation is the
/// real one.
class _ScannedCode extends LinkCodeService {
  _ScannedCode({super.functions});

  @override
  Future<LinkCode> createLinkCode() async => LinkCode(
      code: 'AbCd1234_-ZzYyXxWwVvQq',
      expiresAtMs:
          DateTime.now().add(const Duration(minutes: 2)).millisecondsSinceEpoch);

  @override
  Stream<LinkCodeState> watchLinkCode(String code) =>
      Stream.value(const LinkCodeState(
          status: LinkCodeStatus.claimed, requesterName: 'Tablet'));
}

const _slot = 'acct_slot_0';
const _defaultApp = 'default app';

AppAccount _account(String uid) => AppAccount(
    id: uid, name: uid, kind: AccountKind.google, email: '$uid@example.com');

MockFirebaseAuth _signedIn(String uid, {bool hidden = false}) =>
    MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(
            uid: uid,
            isAnonymous: hidden,
            email: hidden ? null : '$uid@example.com'));

/// "Security" with uid_A open, on the real session code. uid_B is on the device,
/// too.
class _Device {
  _Device(this.tester, this.store, this.sessions, this.requests, this._copy,
      this.askedAboutSet);

  final WidgetTester tester;
  final SlowStore store;
  final AccountSessions sessions;

  /// The apps through which requests went out.
  final List<String> requests;
  final _SlowCopy _copy;

  /// The accounts whose running set the server was asked about.
  final List<String> askedAboutSet;

  late final ProviderContainer container =
      ProviderScope.containerOf(tester.element(find.byType(SecurityScreen)));

  /// uid_A has its own session, or without [ownSlot] the default app.
  static Future<_Device> open(
    WidgetTester tester, {
    required MockFirebaseAuth inDefaultApp,
    bool ownSlot = true,
    bool scannedCode = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(600, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await seededStore(bandName: 'The Midnight Foxes');
    final store = SlowStore(await SharedPreferences.getInstance());
    await store.saveAccountsDirectory(AccountsDirectory.initial()
        .withAccount(_account('uid_B'))
        .withAccount(_account('uid_A'))
        .withActive('uid_A'));
    final requests = <String>[];
    final copy = _SlowCopy();
    final askedAboutSet = <String>[];
    var slots = <String, String>{if (ownSlot) 'uid_A': _slot};
    final own = _signedIn('uid_A');
    final sessions = AccountSessions(
      defaultHandles: SessionHandles(
          auth: inDefaultApp,
          firestore: FakeFirebaseFirestore(),
          functionsFor: (_) => _Functions(_defaultApp, requests)),
      readSlots: () => slots,
      saveSlots: (next) async => slots = next,
      openApp: (_) async => SessionHandles(
          auth: own,
          firestore: FakeFirebaseFirestore(),
          storedCopy: copy,
          functionsFor: (_) => _Functions(_slot, requests)),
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
        devicesProvider.overrideWith((ref) => Stream.value(const [
              DeviceInfo(
                  id: 'dev_b', name: 'Old Pixel', platform: 'android',
                  isCurrent: false),
            ])),
        activeSessionProvider.overrideWith((ref) => Stream.value(null)),
        // Firestore answers that, and this is about who signs a call.
        setOnServerProvider.overrideWithValue((uid) async {
          askedAboutSet.add(uid);
          return null;
        }),
        if (scannedCode)
          accountLinkCodesProvider.overrideWith((ref) => (uid) => _ScannedCode(
              functions: ref.read(accountFunctionsProvider)(uid))),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const SecurityScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    return _Device(tester, store, sessions, requests, copy, askedAboutSet)
      ..container;
  }

  /// Not pumpAndSettle: the page with the code counts down.
  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> tap(Finder button) async {
    await tester.ensureVisible(button);
    await tester.tap(button);
    await settle();
  }

  /// Another device signs this one out of uid_A. Until [close] that hangs where
  /// the database stops: the session is gone, and the page and the list of
  /// accounts say uid_A all the same.
  Future<void> beginSignOut() async {
    unawaited(container.read(leaveAccountProvider)('uid_A'));
    await tester.pump();
    await tester.pump();
    expect(sessions.isAlive('uid_A'), isFalse);
    expect(container.read(authControllerProvider).user?.uid, 'uid_A');
    expect(container.read(accountsDirectoryProvider).activeAccountId, 'uid_A');
  }

  Future<void> close() async {
    _copy.gate.complete();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }
}

/// What an artist does with the account on the screen, up to the last tap.
class _Act {
  const _Act(this.name, this.last,
      {required this.refusal, this.before, this.scannedCode = false});

  final String name;

  /// Opens the question or the page.
  final Future<void> Function(_Device device)? before;

  /// The button that sends the request.
  final Finder Function() last;
  final String refusal;
  final bool scannedCode;
}

/// Whose sign-in carries what the artist does on "Security".
void main() {
  final acts = [
    _Act(
      'deleting the account',
      () => find.widgetWithText(FilledButton, 'Delete forever'),
      before: (device) async {
        await device.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await device.tester.enterText(find.byType(TextField), 'DELETE');
        await device.settle();
      },
      refusal: 'Your account was not deleted, because you signed in too long '
          'ago. Sign in again, then delete it.',
    ),
    _Act(
      'signing out all other devices',
      () => find.widgetWithText(FilledButton, 'Sign out others'),
      before: (device) => device.tap(find.text('Sign out everywhere else')),
      refusal: "Couldn't sign the other devices out.",
    ),
    _Act(
      'signing out one device',
      () => find.widgetWithText(FilledButton, 'Sign out'),
      before: (device) => device.tap(find.byIcon(Icons.logout_rounded)),
      refusal: "Couldn't sign that device out.",
    ),
    _Act(
      'making a code for a new device',
      () => find.text('Add device'),
      refusal: "You're signed out. Sign in again to add a device.",
    ),
    _Act(
      'letting a new device in',
      () => find.text('Sign it in'),
      before: (device) => device.tap(find.text('Add device')),
      scannedCode: true,
      refusal: "You're signed out. Sign in again to add a device.",
    ),
  ];

  for (final act in acts) {
    group('${act.name}:', () {
      Future<_Device> open(WidgetTester tester, MockFirebaseAuth inDefaultApp,
          {bool ownSlot = true}) async {
        final device = await _Device.open(tester,
            inDefaultApp: inDefaultApp,
            ownSlot: ownSlot,
            scannedCode: act.scannedCode);
        await act.before?.call(device);
        expect(device.requests, isEmpty);
        return device;
      }

      testWidgets('the account signs it', (tester) async {
        final device = await open(tester, _signedIn('uid_B'));
        await device.tap(act.last());
        expect(device.requests, [_slot]);
        await device.close();
      });

      testWidgets('also when it lives in the default app', (tester) async {
        final device =
            await open(tester, _signedIn('uid_A'), ownSlot: false);
        await device.tap(act.last());
        expect(device.requests, [_defaultApp]);
        await device.close();
      });

      for (final (who, auth) in [
        ('another account of the artist', () => _signedIn('uid_B')),
        (
          'the hidden sign-in for tip pages',
          () => _signedIn('uid_hidden', hidden: true)
        ),
      ]) {
        testWidgets(
            'while this device is signed out of it, $who does not sign instead',
            (tester) async {
          final device = await open(tester, auth());
          await device.beginSignOut();
          await device.tap(act.last());
          expect(device.requests, isEmpty);
          expect(find.text(act.refusal), findsOneWidget);
          await device.close();
        });
      }
    });
  }

  testWidgets(
      'a deletion that nobody can sign leaves the list of an earlier try as it '
      'was', (tester) async {
    final device =
        await _Device.open(tester, inDefaultApp: _signedIn('uid_B'));
    String saved() => jsonEncode([
          for (final kept in device.store.readStripeLeftovers()) kept.toJson(),
        ]);
    await acts.first.before!(device);
    await device.beginSignOut();
    await device.store
        .keepStripeLeftovers(KeptLeftovers.accountTry('uid_A', atMs: 1));
    final before = saved();
    await device.tap(acts.first.last());
    expect(device.requests, isEmpty);
    expect(saved(), before);
    expect(find.text('Your account and everything in it are gone.'),
        findsNothing);
    expect(
        tester
            .widget<OutlinedButton>(
                find.widgetWithText(OutlinedButton, 'Delete account'))
            .onPressed,
        isNotNull);
    await device.close();
  });

  testWidgets(
      'deleting the account: another account that opens right before the server '
      'is asked is not deleted instead', (tester) async {
    final device =
        await _Device.open(tester, inDefaultApp: _signedIn('uid_B'));
    await acts.first.before!(device);
    final gate = device.store.gate = Completer<void>();
    await device.tap(acts.first.last());
    expect(device.store.waiting, isTrue);
    unawaited(device.container
        .read(accountsDirectoryProvider.notifier)
        .setActive('uid_B'));
    await device.settle();
    expect(device.container.read(authControllerProvider).user?.uid, 'uid_B');
    expect(device.sessions.isAlive('uid_A'), isTrue);
    expect(device.sessions.isAlive('uid_B'), isTrue);
    expect(device.requests, isEmpty);
    gate.complete();
    await device.settle();
    // The one that the artist confirmed, asked for and signed as itself.
    expect(device.askedAboutSet, ['uid_A']);
    expect(device.requests, [_slot]);
    await device.close();
  });

  for (final act in acts.skip(1).where((act) => act.before != null)) {
    testWidgets('${act.name}: another account that opens after the question '
        'does not sign it', (tester) async {
      final device =
          await _Device.open(tester,
              inDefaultApp: _signedIn('uid_B'), scannedCode: act.scannedCode);
      await act.before!(device);
      unawaited(device.container
          .read(accountsDirectoryProvider.notifier)
          .setActive('uid_B'));
      await device.settle();
      expect(device.container.read(authControllerProvider).user?.uid, 'uid_B');
      await device.tap(act.last());
      // The new session after "Sign out everywhere else" would have to land in
      // an account that is not open any more, so nothing is sent.
      expect(device.requests, act == acts[1] ? isEmpty : [_slot]);
      await device.close();
    });
  }
}
