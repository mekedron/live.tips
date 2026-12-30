import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/settings/scan_device_screen.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/cloud_session_coordinator.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'stripe_world.dart' show EndableSession;

/// A [LinkCodeService] over no Firebase that records what the UI asked for.
class RecordingLinkCodeService extends LinkCodeService {
  RecordingLinkCodeService() : super();

  final revoked = <String>[];
  String? revokedAllFor;

  /// What the server hands back after the revoke: the caller's own way back in
  /// (#34). Null models a server that mints none — the revoke still happened.
  String? mintedToken = 'token-for-uid_1';

  /// Whether the server could not finish every step.
  bool unfinished = false;

  @override
  Future<void> revokeDevice(String deviceId) async => revoked.add(deviceId);

  @override
  Future<RevokedSessions> revokeAllOtherDevices(String currentDeviceId) async {
    revokedAllFor = currentDeviceId;
    return RevokedSessions(
        revokedCount: 2, token: mintedToken, unfinished: unfinished);
  }
}

/// A [FakeAuthService] that counts the thing the kill switch must NEVER do:
/// send the artist back through an interactive provider sign-in, at the one
/// moment their credentials have just been invalidated. The fakes used to make
/// that round-trip succeed unconditionally — which is precisely why the app
/// tests could not see #34.
class WatchingAuthService extends FakeAuthService {
  WatchingAuthService({super.user, super.nextUser, this.tokenFails = false});

  /// The re-entry cannot be completed (offline, a token the client could not
  /// redeem) — a session is NOT a thing to throw away over that.
  final bool tokenFails;

  int providerSignIns = 0;
  int signOuts = 0;
  final tokens = <String>[];

  @override
  Future<AuthUser?> signInWithApple({bool link = false}) {
    providerSignIns++;
    return super.signInWithApple(link: link);
  }

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) {
    providerSignIns++;
    return super.signInWithGoogle(link: link);
  }

  @override
  Future<AuthUser?> signInWithCustomToken(String token) async {
    tokens.add(token);
    return tokenFails ? null : user = nextUser;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    return super.signOut();
  }
}

DeviceInfo _device({
  required String id,
  required String name,
  String platform = 'ios',
  bool isCurrent = false,
  bool revoked = false,
  int lastSeenAtMs = 0,
}) =>
    DeviceInfo(
      id: id,
      name: name,
      platform: platform,
      isCurrent: isCurrent,
      revoked: revoked,
      lastSeenAtMs: lastSeenAtMs == 0
          ? DateTime.now().millisecondsSinceEpoch
          : lastSeenAtMs,
    );

Future<(RecordingLinkCodeService, WatchingAuthService)> _pump(
  WidgetTester tester, {
  required List<DeviceInfo> devices,
  AccountKind kind = AccountKind.google,
  String? ownDeviceId,
  bool tokenFails = false,
  bool newFlow = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(600, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final localStore = await seededStore();
  // An anonymous uid only counts as an ACCOUNT once the directory says so —
  // the relay's transport sign-in is anonymous too, and must never surface
  // here. An explicit sign-in is adopted, so the fixture records it.
  await localStore.saveAccountsDirectory(
    AccountsDirectory.initial().withAccount(
      AppAccount(id: 'uid_1', name: 'Casey', kind: kind),
    ),
  );
  final service = RecordingLinkCodeService();
  // The re-entry resolves to the SAME account it revoked for: same uid, same
  // kind, a session that is simply new.
  final casey = AuthUser(uid: 'uid_1', kind: kind, displayName: 'Casey');
  final auth = WatchingAuthService(
    user: casey,
    nextUser: casey,
    tokenFails: tokenFails,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(localStore),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        authServiceProvider.overrideWithValue(auth),
        accountLinkCodesProvider.overrideWithValue((_) => service),
        newFlowReleaseProvider
            .overrideWithValue(newFlow ? NewFlow.everyone : NewFlow.off),
        devicesProvider.overrideWith((ref) => Stream.value(devices)),
        if (ownDeviceId != null)
          deviceRegistryProvider.overrideWithValue(
              DeviceRegistry(db: null, deviceId: ownDeviceId)),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const Scaffold(),
      ),
    ),
  );
  await _openSecurity(tester);
  return (service, auth);
}

/// As Settings opens it: the page goes when its account does.
Future<void> _openSecurity(WidgetTester tester) async {
  await tester.pumpAndSettle();
  unawaited(tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(RootBoundRoute<void>(builder: (_) => const SecurityScreen())));
  await tester.pumpAndSettle();
}

/// The deleteAccount callable, recorded. [stranded] models the one residue the
/// server cannot clear: an endpoint the artist's Stripe account kept.
class FakeAccountService extends AccountService {
  FakeAccountService({this.stranded = const [], this.error});

  final List<String> stranded;
  final AccountCallError? error;
  int calls = 0;

  @override
  Future<List<String>> deleteAccount() async {
    calls++;
    final failure = error;
    if (failure != null) throw failure;
    return stranded;
  }
}

/// A set on another device. Its lease runs out at [leaseUntilMs].
ActiveSessionInfo _setElsewhere({int? leaseUntilMs}) =>
    ActiveSessionInfo.fromData(_entryOfSet(leaseUntilMs: leaseUntilMs))!;

Map<String, dynamic> _entryOfSet({int? leaseUntilMs}) => {
      'active': true,
      'bandId': 'band_1',
      'sessionId': 'ses_1',
      'leaderLeaseUntilMs': leaseUntilMs ??
          DateTime.now().millisecondsSinceEpoch +
              CloudSessionCoordinator.leaseMs,
    };

/// A lease of a set that counts as over.
int get _longAgo =>
    DateTime.now().millisecondsSinceEpoch -
    CloudSessionCoordinator.staleMs -
    60 * 1000;

/// The server's word about the set of uid_1, which this device may not have
/// heard yet. Everything else is an ordinary database.
class _ServerWithSet extends Fake implements FirebaseFirestore {
  _ServerWithSet(this.set);

  /// Its entry, null when there is none. Never completes: no answer.
  final Future<Map<String, dynamic>?> set;
  final _rest = FakeFirebaseFirestore();
  int asked = 0;

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      path == 'users/uid_1/live/current' ? _SetEntry(this) : _rest.doc(path);

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _rest.collection(path);

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) =>
      _rest.runTransaction((tx) => handler(_Asks(tx)));
}

/// Only a transaction asks the server. A plain read may be answered with what
/// the phone heard last.
class _Asks extends Fake implements Transaction {
  _Asks(this.rest);

  final Transaction rest;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
          DocumentReference<T> ref) async =>
      ref is _SetEntry
          ? await (ref as _SetEntry).answer() as DocumentSnapshot<T>
          : await rest.get(ref);
}

// ignore: subtype_of_sealed_class
class _SetEntry extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _SetEntry(this.server);

  final _ServerWithSet server;

  Future<DocumentSnapshot<Map<String, dynamic>>> answer() async {
    server.asked++;
    final data = await server.set;
    final entry = FakeFirebaseFirestore().doc('users/uid_1/live/current');
    if (data != null) await entry.set(data);
    return entry.get();
  }
}

class _Live extends LiveSessionController {
  @override
  LiveState? build() => null;

  void play() => state = LiveState(
          session: LiveSession(
        id: 'ses_here',
        startedAt: DateTime.now(),
        currency: 'eur',
        goalMinor: 1000,
      ));
}

class _DeleteHarness {
  _DeleteHarness(this.store, this.secure, this.account);

  final SlowStore store;
  final FakeSecureStore secure;
  final FakeAccountService account;
}

/// The harness the delete tests brought over from sign_in_methods_test.dart:
/// a signed-in Google account that is ALSO the active profile, with a band and
/// its Stripe key on the device — so "the device lets go of its copy" is a
/// claim with something to let go of.
///
/// With [running], the sets on the artist's other devices, the page is opened
/// over a first page, inside the guard that the app has around both.
Future<_DeleteHarness> _pumpDelete(
  WidgetTester tester, {
  FakeAccountService? account,
  Stream<ActiveSessionInfo?>? running,
  FirebaseFirestore? server,
}) async {
  await tester.binding.setSurfaceSize(const Size(600, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  const user = AuthUser(
    uid: 'uid_1',
    kind: AccountKind.google,
    displayName: 'Casey',
    email: 'casey@example.com',
    providers: [AccountKind.google],
  );
  await seededStore(bandName: 'The Midnight Foxes');
  final localStore = SlowStore(await SharedPreferences.getInstance());
  await localStore.saveAccountsDirectory(
    AccountsDirectory.initial()
        .withAccount(AppAccount(
          id: user.uid,
          name: user.displayName ?? '',
          kind: user.kind,
          email: user.email,
        ))
        .withActive(user.uid),
  );
  await localStore.noteStripeKeyBand(user.uid, 'band_1');
  final secure = FakeSecureStore({
    '${SecureStore.kApiKeyBase}_$kTestAccountId': 'sk_test_seeded',
    '${SecureStore.kDeviceKeyBase}_band_1': 'rk_test_seeded',
  });
  final service = account ?? FakeAccountService();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(localStore),
        secureStoreProvider.overrideWithValue(secure),
        initialApiKeyProvider.overrideWithValue(null),
        authServiceProvider.overrideWithValue(FakeAuthService(
            user: user,
            nextUser: const AuthUser(uid: 'uid_2', kind: AccountKind.google))),
        accountServiceProvider.overrideWithValue((_) => service),
        devicesProvider.overrideWith((ref) => Stream.value(const <DeviceInfo>[])),
        if (running != null)
          activeSessionProvider.overrideWith((ref) => running),
        firestoreProvider
            .overrideWithValue(server ?? _ServerWithSet(Future.value())),
        liveSessionProvider.overrideWith(_Live.new),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: running == null
            ? const Scaffold()
            : const DeviceSessionGuard(child: Scaffold()),
      ),
    ),
  );
  await _openSecurity(tester);
  return _DeleteHarness(localStore, secure, service);
}

void main() {
  testWidgets('the device list renders, with this device marked', (
    tester,
  ) async {
    await _pump(tester, devices: [
      _device(id: 'dev_a', name: "Casey's iPhone", isCurrent: true),
      _device(
        id: 'dev_b',
        name: 'MacBook Pro',
        platform: 'macos',
        lastSeenAtMs: DateTime.now()
            .subtract(const Duration(hours: 3))
            .millisecondsSinceEpoch,
      ),
    ]);

    expect(find.text("Casey's iPhone"), findsOneWidget);
    expect(find.text('MacBook Pro'), findsOneWidget);
    expect(find.text('This device'), findsOneWidget);
    expect(find.text('Last seen 3 h ago'), findsOneWidget);
    // The current device offers no revoke button — you don't kick yourself out
    // from here (that's "Sign out"), and the other one does.
    expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
  });

  testWidgets('"Scan QR" opens a page that outlives the account beneath it',
      (tester) async {
    await _pump(tester, devices: [
      _device(id: 'dev_a', name: "Casey's iPhone", isCurrent: true),
    ]);
    await tester.tap(find.text('Scan QR'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
        ModalRoute.of(tester.element(find.byType(ScanDeviceScreen))),
        isA<CodeEntryRoute<void>>());
  });

  testWidgets('revoking asks first, then calls revokeDevice', (tester) async {
    final (service, _) = await _pump(tester, devices: [
      _device(id: 'dev_a', name: "Casey's iPhone", isCurrent: true),
      _device(id: 'dev_b', name: 'Old Pixel', platform: 'android'),
    ]);

    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();

    // The dialog is honest about what revoking can and cannot do.
    expect(find.text('Sign out Old Pixel?'), findsOneWidget);
    expect(find.textContaining('Without internet it keeps the key. You can add'),
        findsOneWidget);
    // The button on this screen, by its name in this flow.
    expect(find.text('Add device'), findsOneWidget);
    expect(find.textContaining('add it back later with “Add device”'),
        findsOneWidget);
    expect(service.revoked, isEmpty); // nothing happened yet

    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(service.revoked, ['dev_b']);
    expect(find.text('That device was asked to sign out.'), findsOneWidget);
  });

  testWidgets('the new flow quotes its own button, “Add a phone”',
      (tester) async {
    await _pump(tester, newFlow: true, devices: [
      _device(id: 'dev_a', name: "Casey's iPhone", isCurrent: true),
      _device(id: 'dev_b', name: 'Old Pixel', platform: 'android'),
    ]);
    expect(find.text('Add a phone'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('add it back later with “Add a phone”'),
        findsOneWidget);
  });

  testWidgets('cancelling the confirm dialog revokes nothing', (tester) async {
    final (service, _) = await _pump(tester, devices: [
      _device(id: 'dev_b', name: 'Old Pixel', platform: 'android'),
    ]);

    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();

    expect(service.revoked, isEmpty);
    expect(find.text('Sign out Old Pixel?'), findsNothing);
  });

  testWidgets(
      'the revoke button names its device to the a11y tree — a screen-reader '
      'user must know WHOSE session they are ending', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, devices: [
      _device(id: 'dev_a', name: "Casey's iPhone", isCurrent: true),
      _device(id: 'dev_b', name: 'Old Pixel', platform: 'android'),
    ]);

    // A bare "Sign out" is exactly the production bug: one unlabeled tap with
    // no way to tell which device it kills.
    expect(find.bySemanticsLabel('Sign out'), findsNothing);
    expect(find.bySemanticsLabel('Sign out Old Pixel'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
      'the device in your hand never gets the foreign-revoke path — even '
      'when the isCurrent marker has drifted', (tester) async {
    // The production shape: registration failed / the device id rotated, so
    // the list's isCurrent flag marks nothing — but a row still carries the
    // id this device calls itself. Tapping its Revoke must NOT run
    // revokeDevice (which wipes this device's own keys); it is a sign-out,
    // and must say so.
    final (service, _) = await _pump(
      tester,
      ownDeviceId: 'dev_self',
      devices: [
        _device(id: 'dev_self', name: 'This very phone', isCurrent: false),
      ],
    );

    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Sign out this device?'), findsOneWidget,
        reason: 'an honest dialog: this is the device being held');
    expect(find.textContaining('asks that device to sign out'), findsNothing,
        reason: 'never the foreign-revoke wording for yourself');

    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(service.revoked, isEmpty,
        reason: 'revokeDevice must never be sent this device\'s own id');
  });

  testWidgets(
      'the kill switch keeps the artist signed in — and never sends them '
      'back through a provider (#34)', (tester) async {
    // The bug: it revoked THIS device's session too and then re-ran an
    // interactive Apple/Google sign-in to restore it. A redirect that never
    // came back, a cancelled sheet — and the app signed the artist out of the
    // account they were protecting. The server now hands the caller a token
    // minted after the revoke, and that is the entire re-entry.
    final (service, auth) = await _pump(
      tester,
      kind: AccountKind.google,
      ownDeviceId: 'dev_a',
      devices: [
        _device(id: 'dev_a', name: "Casey's iPhone", isCurrent: true),
        _device(id: 'dev_b', name: 'Old Pixel', platform: 'android'),
      ],
    );

    await tester.tap(find.text('Sign out everywhere else'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out others'));
    await tester.pumpAndSettle();

    expect(service.revokedAllFor, 'dev_a');
    // The session is re-seated with the server's token, and NOTHING asked a
    // provider for anything.
    expect(auth.tokens, ['token-for-uid_1']);
    expect(auth.providerSignIns, 0,
        reason: 'no sheet, no redirect — nothing for the artist to cancel');
    expect(auth.signOuts, 0);
    expect(auth.user?.uid, 'uid_1');
    expect(find.text('Signed out 2 other device(s).'), findsOneWidget);
    expect(find.text("Casey's iPhone"), findsOneWidget,
        reason: 'still on the security screen, still signed in');
  });

  testWidgets(
      'a re-entry that fails does NOT sign the artist out of a session that '
      'is still valid', (tester) async {
    // The old code called auth.signOut() here. The session in hand is valid
    // until its ID token expires, the minted token stays good for an hour, and
    // a guest has no provider to come back with: signing out is the one thing
    // that turns a hiccup into a lockout.
    final (_, auth) = await _pump(
      tester,
      kind: AccountKind.google,
      ownDeviceId: 'dev_a',
      tokenFails: true,
      devices: [_device(id: 'dev_a', name: "Casey's iPhone", isCurrent: true)],
    );

    await tester.tap(find.text('Sign out everywhere else'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out others'));
    await tester.pumpAndSettle();

    expect(auth.signOuts, 0);
    expect(auth.user?.uid, 'uid_1');
    expect(auth.providerSignIns, 0);
    expect(find.textContaining('You are still signed in here'), findsOneWidget);
    expect(find.text("Casey's iPhone"), findsOneWidget);
    // And the token is still good, so the artist gets another go at it.
    expect(find.text('Try again'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(auth.tokens, ['token-for-uid_1', 'token-for-uid_1']);
  });

  testWidgets(
      'a guest account can sign out everywhere else — and keeps the door #32 '
      'built', (tester) async {
    // The restriction existed for one reason: a guest had no provider to
    // re-authenticate with. The server's token needs none (#34), so the switch
    // is armed — and linking, still worth offering, is no longer a hostage.
    final (service, auth) = await _pump(
      tester,
      kind: AccountKind.anonymous,
      ownDeviceId: 'dev_a',
      devices: [
        _device(id: 'dev_a', name: 'Guest phone', isCurrent: true),
        _device(id: 'dev_b', name: 'Old Pixel', platform: 'android'),
      ],
    );

    expect(find.textContaining('Link Apple or Google first'), findsNothing);
    expect(find.textContaining('works for a guest account too'), findsOneWidget);
    final button = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Sign out everywhere else'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(button.onPressed, isNotNull);

    await tester.tap(find.text('Sign out everywhere else'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out others'));
    await tester.pumpAndSettle();

    expect(service.revokedAllFor, 'dev_a');
    expect(auth.tokens, ['token-for-uid_1']);
    expect(auth.providerSignIns, 0);
    expect(auth.user?.uid, 'uid_1');
    expect(find.text('Signed out 2 other device(s).'), findsOneWidget);

    // #32's door is still there: linking is how a guest gets back in on a NEW
    // device, it just is not a prerequisite for the kill switch any more.
    await tester.tap(find.text('Link Apple or Google'));
    await tester.pumpAndSettle();
    expect(find.text('Sign-in methods'), findsOneWidget);
  });

  for (final kind in [AccountKind.google, AccountKind.anonymous]) {
    testWidgets(
        'a sign-out that did not reach every device: this one signs in again '
        'first, then says so, and the next tap finishes it (${kind.name})',
        (tester) async {
      final (service, auth) = await _pump(tester,
          kind: kind,
          ownDeviceId: 'dev_a',
          devices: [
            _device(id: 'dev_a', name: 'This phone', isCurrent: true),
            _device(id: 'dev_b', name: 'Old Pixel', platform: 'android'),
          ]);
      final unfinished = find.text('Not every device was reached. You are '
          'still signed in here. Tap "Sign out everywhere else" again to '
          'finish.');
      Future<void> signOutOthers() async {
        await tester.tap(find.text('Sign out everywhere else'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Sign out others'));
        await tester.pumpAndSettle();
      }

      service.unfinished = true;
      await signOutOthers();
      expect(auth.tokens, ['token-for-uid_1']);
      expect(unfinished, findsOneWidget);
      expect(find.textContaining('Signed out 2'), findsNothing);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      service.unfinished = false;
      await signOutOthers();
      expect(auth.tokens, hasLength(2));
      expect(auth.providerSignIns, 0);
      expect(unfinished, findsNothing);
      expect(find.text('Signed out 2 other device(s).'), findsOneWidget);
    });
  }

  testWidgets('an empty account still renders its (empty) list', (
    tester,
  ) async {
    await _pump(tester, devices: const []);
    expect(find.text('No devices listed yet.'), findsOneWidget);
  });

  // ------------------------------------------------------ delete account ---
  //
  // The exit #33 asked for. It used to live at the bottom of the sign-in
  // methods screen, where nobody thinking "delete my account" ever looked;
  // it now sits here, last of the account's sharp tools — moved, not
  // rewritten, so these tests moved with it (from sign_in_methods_test.dart)
  // and assert the same flow: nothing at all happens until the word is
  // typed, then the server erases first and the device lets go only after.

  testWidgets('deleting the account does nothing until the word is typed',
      (tester) async {
    final harness = await _pumpDelete(tester);

    await tester.ensureVisible(find.text('Delete account'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await tester.pumpAndSettle();

    // The confirmation is proportional: it names what goes AND what stays.
    expect(find.text('Delete this account?'), findsOneWidget);
    expect(find.textContaining('the tip.live.tips links stop working'),
        findsOneWidget);
    expect(find.textContaining('live in YOUR Stripe account'), findsOneWidget);

    // Armed only by the exact word — a stray tap deletes nothing.
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Delete forever'),
    );
    expect(button.onPressed, isNull);
    expect(harness.account.calls, 0);

    await tester.enterText(find.byType(TextField), 'delete');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Delete forever'))
          .onPressed,
      isNull,
      reason: 'the word must match exactly',
    );

    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await tester.pumpAndSettle();

    // The server erases the account; the device lets go of its copy only then.
    expect(harness.account.calls, 1);
    expect(harness.store.readAccountsDirectory()!.contains('uid_1'), isFalse);
    expect(await harness.secure.readDeviceKey('band_1'), isNull);
    // The profile without an account keeps its own.
    expect(await harness.secure.readApiKey(kTestAccountId), 'sk_test_seeded');
    expect(find.text('Your account and everything in it are gone.'),
        findsOneWidget);
  });

  testWidgets('a refused delete keeps the account, and never claims otherwise',
      (tester) async {
    final harness = await _pumpDelete(
      tester,
      account: FakeAccountService(
        error: const AccountCallError(AccountCallErrorKind.unauthenticated),
      ),
    );

    await tester.ensureVisible(find.text('Delete account'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await tester.pumpAndSettle();

    // A stale session is the ONE refusal with a fix the artist can act on.
    expect(find.textContaining('Sign in again'), findsOneWidget);
    // And nothing local was touched: the account still exists.
    expect(harness.store.readAccountsDirectory()!.contains('uid_1'), isTrue);
    expect(await harness.secure.readApiKey(kTestAccountId), 'sk_test_seeded');
  });

  testWidgets('an endpoint Stripe kept is named, not swallowed', (tester) async {
    final harness = await _pumpDelete(
      tester,
      account: FakeAccountService(stranded: const ['we_left_behind']),
    );

    await tester.ensureVisible(find.text('Delete account'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await tester.pumpAndSettle();

    // The list "Clean up in Stripe" opens exactly this one.
    final kept = harness.store.readStripeLeftovers().single;
    expect(kept.webhookIds, ['we_left_behind']);
    expect((kept.uid, kept.unconfirmed), (null, null));
  });

  group('deleting the account and a set on another device:', () {
    final question = find.text('Delete this account?');
    final refusal =
        find.text('Stop the set before deleting the account.');
    late StreamController<ActiveSessionInfo?> running;
    setUp(() => running = StreamController<ActiveSessionInfo?>());
    // Not awaited: it never ends while nobody listens.
    tearDown(() => unawaited(running.close()));

    Future<void> hear(WidgetTester tester, ActiveSessionInfo? info) async {
      running.add(info);
      await tester.pumpAndSettle();
    }

    Future<void> tapDelete(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Delete account'));
      await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
      await tester.pumpAndSettle();
    }

    Future<void> confirm(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField), 'DELETE');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    }

    /// The account is there, the artist was told why, and can try again.
    void expectRefused(WidgetTester tester, _DeleteHarness harness) {
      expect(harness.account.calls, 0);
      expect(refusal, findsOneWidget);
      expect(harness.store.readAccountsDirectory()!.contains('uid_1'), isTrue);
      expect(harness.store.readStripeLeftovers(), isEmpty);
      expect(
          tester
              .widget<OutlinedButton>(
                  find.widgetWithText(OutlinedButton, 'Delete account'))
              .onPressed,
          isNotNull);
    }

    /// Ends the guard's timers.
    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }

    testWidgets('it blocks, and no longer once it was stopped',
        (tester) async {
      final harness = await _pumpDelete(tester, running: running.stream);
      await hear(tester, _setElsewhere());
      await tapDelete(tester);
      expect(question, findsNothing);
      expectRefused(tester, harness);

      await hear(tester, null);
      await tapDelete(tester);
      expect(question, findsOneWidget);
      await confirm(tester);
      await tester.pumpAndSettle();
      expect(harness.account.calls, 1);
      await close(tester);
    });

    testWidgets('it blocks, and no longer once it has died without a stop',
        (tester) async {
      await _pumpDelete(tester, running: running.stream);
      // Counts as over in a moment. The rule reads the real clock.
      final set = _setElsewhere(
          leaseUntilMs: DateTime.now().millisecondsSinceEpoch -
              CloudSessionCoordinator.staleMs +
              3000);
      await hear(tester, set);
      await tapDelete(tester);
      expect(question, findsNothing);
      expect(refusal, findsOneWidget);

      await tester.runAsync(() async {
        while (CloudSessionCoordinator.leaseAlive(set.leaderLeaseUntilMs)) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tapDelete(tester);
      expect(question, findsOneWidget);
      await close(tester);
    });

    testWidgets('it starts while the question is open', (tester) async {
      final harness = await _pumpDelete(tester, running: running.stream);
      await hear(tester, null);
      await tapDelete(tester);
      expect(question, findsOneWidget);
      await hear(tester, _setElsewhere());
      await confirm(tester);
      await tester.pumpAndSettle();
      expectRefused(tester, harness);
      await close(tester);
    });

    testWidgets('it starts after the answer, right before the server is asked',
        (tester) async {
      final harness = await _pumpDelete(tester, running: running.stream);
      await hear(tester, null);
      await tapDelete(tester);
      final gate = harness.store.gate = Completer<void>();
      await confirm(tester);
      await tester.pump();
      expect(harness.store.waiting, isTrue);
      running.add(_setElsewhere());
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();
      expectRefused(tester, harness);
      await close(tester);
    });

    /// Confirms the deletion while this device last heard of a set long ago.
    Future<_DeleteHarness> deleteAfterOldNews(
        WidgetTester tester, _ServerWithSet server,
        {bool unclear = false}) async {
      final harness = await _pumpDelete(tester,
          running: running.stream, server: server);
      if (unclear) {
        await harness.store.keepStripeLeftovers(KeptLeftovers.accountTry(
            'uid_1',
            atMs: DateTime.now().millisecondsSinceEpoch));
      }
      await hear(tester, _setElsewhere(leaseUntilMs: _longAgo));
      await tapDelete(tester);
      expect(question, findsOneWidget);
      expect(server.asked, 0);
      await confirm(tester);
      // Not until it settles: the page is busy while it waits for the answer.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(server.asked, 1);
      return harness;
    }

    testWidgets('this phone has not heard of it: the server knows that it runs',
        (tester) async {
      final harness = await _pumpDelete(tester,
          running: running.stream,
          server: _ServerWithSet(Future.value(_entryOfSet())));
      await hear(tester, null);
      await tapDelete(tester);
      await confirm(tester);
      await tester.pumpAndSettle();
      expectRefused(tester, harness);
      await close(tester);
    });

    testWidgets('it only looked over here: the server knows that it runs',
        (tester) async {
      final harness = await deleteAfterOldNews(
          tester, _ServerWithSet(Future.value(_entryOfSet())));
      await tester.pumpAndSettle();
      expectRefused(tester, harness);
      await close(tester);
    });

    for (final (how, entry) in [
      ('its browser was closed', _entryOfSet(leaseUntilMs: _longAgo)),
      ('it was stopped', {..._entryOfSet(), 'active': false}),
      ('its entry is gone', null),
    ]) {
      testWidgets('it is over on the server, too: $how', (tester) async {
        final harness = await deleteAfterOldNews(
            tester, _ServerWithSet(Future.value(entry)));
        expect(harness.account.calls, 1);
        expect(refusal, findsNothing);
        await close(tester);
      });
    }

    testWidgets('the server does not say whether it runs', (tester) async {
      final harness = await deleteAfterOldNews(
          tester, _ServerWithSet(Completer<Never>().future));
      expect(harness.account.calls, 0);
      // The page says all the time that it is at work.
      await tester.pump(kSetOnServerPatience - const Duration(seconds: 1));
      final button = find.widgetWithText(OutlinedButton, 'Delete account');
      expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
      expect(
          find.descendant(
              of: button, matching: find.byType(CircularProgressIndicator)),
          findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(refusal, findsNothing);
      expect(
          find.text('Your account was not deleted. '
              'Check your internet and try again.'),
          findsOneWidget);
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(harness.account.calls, 0);
      expect(harness.store.readStripeLeftovers(), isEmpty);
      await tapDelete(tester);
      expect(question, findsOneWidget);
      await close(tester);
    });

    testWidgets('no answer, and an earlier try may have deleted the account',
        (tester) async {
      final harness = await _pumpDelete(tester,
          running: running.stream,
          server: _ServerWithSet(Completer<Never>().future));
      await hear(tester, null);
      await harness.store
          .keepStripeLeftovers(KeptLeftovers.accountTry('uid_1', atMs: 1));
      await tapDelete(tester);
      await confirm(tester);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(kSetOnServerPatience);
      await tester.pumpAndSettle();
      expect(harness.account.calls, 0);
      expect(find.textContaining('We could not check whether your account'),
          findsOneWidget);
      await close(tester);
    });

    testWidgets('the sign-in is too old for an answer', (tester) async {
      final harness = await _pumpDelete(tester,
          running: running.stream,
          server: _ServerWithSet(Future.error(EndableSession.refused)
            ..ignore()));
      await hear(tester, null);
      await tapDelete(tester);
      await confirm(tester);
      await tester.pumpAndSettle();
      expect(harness.account.calls, 0);
      expect(find.textContaining('Sign in again, then delete it'),
          findsOneWidget);
      await close(tester);
    });

    for (final (code, message) in [
      (
        'permission-denied',
        'Your account was not deleted, because you signed in too long ago. '
            'Sign in again, then delete it.'
      ),
      (
        'unavailable',
        'Your account was not deleted. Check your internet and try again.'
      ),
    ]) {
      testWidgets('the server answers with $code', (tester) async {
        final answer = Completer<Map<String, dynamic>?>();
        final harness = await deleteAfterOldNews(
            tester, _ServerWithSet(answer.future));
        answer.completeError(
            FirebaseException(plugin: 'cloud_firestore', code: code));
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        expect(harness.account.calls, 0);
        expect(harness.store.readStripeLeftovers(), isEmpty);
        await close(tester);
      });
    }

    testWidgets(
        'the server refuses after a try that ended unclear: that one may have '
        'deleted the account', (tester) async {
      final answer = Completer<Map<String, dynamic>?>();
      final harness =
          await deleteAfterOldNews(tester, _ServerWithSet(answer.future),
              unclear: true);
      answer.completeError(FirebaseException(
          plugin: 'cloud_firestore', code: 'permission-denied'));
      await tester.pumpAndSettle();
      expect(
          find.text('We could not check whether your account was deleted. '
              'Connect to the internet and open live.tips again. If your '
              'account is still there, delete it again.'),
          findsOneWidget);
      expect(harness.account.calls, 0);
      await close(tester);
    });

    testWidgets('another one starts while the server is asked',
        (tester) async {
      final answer = Completer<Map<String, dynamic>?>();
      final harness =
          await deleteAfterOldNews(tester, _ServerWithSet(answer.future));
      running.add(_setElsewhere());
      await tester.pump();
      answer.complete(null);
      await tester.pumpAndSettle();
      expectRefused(tester, harness);
      await close(tester);
    });

    testWidgets('another account opens while the server is asked',
        (tester) async {
      final answer = Completer<Map<String, dynamic>?>();
      final harness =
          await deleteAfterOldNews(tester, _ServerWithSet(answer.future));
      await ProviderScope.containerOf(
              tester.element(find.byType(SecurityScreen)))
          .read(authControllerProvider.notifier)
          .signInWithCustomToken('token');
      answer.complete(null);
      await tester.pumpAndSettle();
      expect(harness.account.calls, 0);
      await close(tester);
    });

    /// Back to the first page, as an artist who does not want to wait.
    Future<ProviderContainer> leavePage(WidgetTester tester) async {
      final page = tester.element(find.byType(SecurityScreen));
      final container = ProviderScope.containerOf(page);
      Navigator.of(page).pop();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.byType(SecurityScreen), findsNothing);
      return container;
    }

    for (final before in [true, false]) {
      final when = before ? 'before' : 'while';
      Future<(_DeleteHarness, ProviderContainer, Completer<Map<String, dynamic>?>)>
          deleteAndLeave(WidgetTester tester) async {
        final answer = Completer<Map<String, dynamic>?>();
        final server = _ServerWithSet(answer.future);
        if (!before) {
          final harness = await deleteAfterOldNews(tester, server);
          return (harness, await leavePage(tester), answer);
        }
        final harness = await _pumpDelete(tester,
            running: running.stream, server: server);
        await hear(tester, null);
        await tapDelete(tester);
        final gate = harness.store.gate = Completer<void>();
        await confirm(tester);
        await tester.pump();
        final container = await leavePage(tester);
        gate.complete();
        await tester.pump();
        await tester.pump();
        expect(server.asked, 1);
        return (harness, container, answer);
      }

      testWidgets('the page is closed $when the server is asked, and a set '
          'starts on this phone', (tester) async {
        final (harness, container, answer) = await deleteAndLeave(tester);
        // The server's word is from before the set.
        (container.read(liveSessionProvider.notifier) as _Live).play();
        answer.complete(null);
        await tester.pumpAndSettle();
        expect(harness.account.calls, 0);
        expect(refusal, findsOneWidget);
        expect(harness.store.readStripeLeftovers(), isEmpty);
        await close(tester);
      });

      testWidgets('the page is closed $when the server is asked, and no set '
          'runs', (tester) async {
        final (harness, _, answer) = await deleteAndLeave(tester);
        answer.complete(null);
        await tester.pumpAndSettle();
        expect(harness.account.calls, 1);
        await close(tester);
      });

      testWidgets('the page is closed $when the server is asked, and it knows '
          'of a set', (tester) async {
        final (harness, _, answer) = await deleteAndLeave(tester);
        answer.complete(_entryOfSet());
        await tester.pumpAndSettle();
        expect(harness.account.calls, 0);
        expect(refusal, findsOneWidget);
        await close(tester);
      });
    }
  });
}
