import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/features/venue/venue_code_entry.dart';
import 'package:live_tips/features/venue/venue_identity_screen.dart';
import 'package:live_tips/features/venue/venue_sign_in_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// A custom token whose payload claims [uid] — enough for the re-approval
/// check, and shaped like the real thing.
String fakeCustomToken(String uid) {
  final payload =
      base64Url.encode(utf8.encode(jsonEncode({'uid': uid}))).replaceAll('=', '');
  return 'eyJhbGciOiJSUzI1NiJ9.$payload.sig';
}

/// The tablet's half of the handshake, scripted: redeem hands back a nonce,
/// then the server side of the poll is modelled by [collectLinkToken] so the
/// REAL [LinkCodeService.awaitToken] loop runs — the waiting window the phone
/// backs out of only exists if the poll actually polls. [confirmed] is device
/// A's tap: while false, collect answers `pending`; once true, it hands over
/// the token (and flips [tokenCollected] — the moment the code would burn to
/// 'used'). Arm [failWith] to model the backend refusing the code on redeem.
class FakeLinkCodeService extends LinkCodeService {
  FakeLinkCodeService({required this.token, this.failWith, this.confirmed = true});

  final String token;
  LinkCodeError? failWith;

  /// Has device A tapped confirm yet? Defaults true: the happy-path tests want
  /// the first poll to succeed immediately. The disposal test starts it false.
  bool confirmed;

  /// Flipped the instant collect hands the token over — i.e. the instant the
  /// real code would flip to 'used' and the phone would claim success. A
  /// device that backed out must never trip this.
  bool tokenCollected = false;
  final calls = <String>[];

  @override
  bool get available => true;

  @override
  Future<String> redeemLinkCode({
    required String code,
    required String deviceName,
    required String devicePlatform,
    String? deviceId,
  }) async {
    // The tablet names itself, so the artist's confirm can re-admit a device
    // they once revoked (#36).
    calls.add('redeem:$code:${deviceId ?? 'unnamed'}');
    final failure = failWith;
    if (failure != null) {
      failWith = null;
      throw failure;
    }
    return 'nonce_1';
  }

  @override
  Future<CollectedToken> collectLinkToken({
    required String code,
    required String nonce,
  }) async {
    calls.add('collect:$nonce');
    if (!confirmed) return const CollectedToken(pending: true);
    tokenCollected = true;
    return CollectedToken(token: token);
  }
}

const _artistCode = 'AAAAAAAAAAAAAAAAAAAAAA'; // 22 chars, the real shape

void main() {
  Future<
      ({
        FakeAuthService auth,
        FakeLinkCodeService link,
        LocalStore store,
        FakeSecureStore secure,
      })> pumpVenueApp(
    WidgetTester tester, {
    required AuthUser artist,
  }) async {
    final store = await seededStore(
      values: {LocalStore.kDeviceKind: 'venue'},
    );
    final secure = FakeSecureStore(
        {'stripe_api_key_$kTestAccountId': 'rk_test_cached'});
    final auth = FakeAuthService(nextUser: artist);
    final link = FakeLinkCodeService(token: fakeCustomToken(artist.uid));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(store),
          secureStoreProvider.overrideWithValue(secure),
          initialApiKeyProvider.overrideWithValue(null),
          authServiceProvider.overrideWithValue(auth),
          linkCodeServiceProvider.overrideWithValue(link),
          deviceRegistryProvider.overrideWithValue(
              DeviceRegistry(db: null, deviceId: 'dev_tablet')),
          // The host test platform claims android; there is no camera and
          // no device-info channel.
          venueCameraAvailableProvider.overrideWithValue(false),
          describeDeviceProvider.overrideWithValue(() async =>
              const DeviceDescription(
                  name: 'Bar iPad', platform: 'android')),
        ],
        child: const LiveTipsApp(),
      ),
    );
    await tester.pumpAndSettle();
    return (auth: auth, link: link, store: store, secure: secure);
  }

  Future<void> typeCodeAndGo(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).first, _artistCode);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'venue sign-in: typed code → redeem → collect → signed in, '
      'identity confirmed, banner up', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final env = await pumpVenueApp(
      tester,
      artist: const AuthUser(
          uid: 'uid_ana',
          kind: AccountKind.google,
          displayName: 'Ana',
          email: 'ana@example.com'),
    );

    // A venue install with no session opens on the front door — with the
    // typed-code path right there, not hidden behind a camera toggle.
    expect(find.byType(VenueSignInScreen), findsOneWidget);
    expect(find.text('Type the code instead'), findsOneWidget);

    await typeCodeAndGo(tester);
    expect(env.link.calls, ['redeem:$_artistCode:dev_tablet', 'collect:nonce_1']);

    // The token signed Ana in; the gate demands the identity check before
    // anything else — WHOSE account is on this tablet, said out loud.
    expect(find.byType(VenueIdentityScreen), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text("This isn't me — sign out"), findsOneWidget);

    // The 12-hour deadline was persisted the moment the session started.
    final session = env.store.readVenueSession();
    expect(session, isNotNull);
    expect(session!.uid, 'uid_ana');
    expect(session.expiresAtMs - session.startedAtMs,
        const Duration(hours: 12).inMilliseconds);
    expect(session.identityConfirmed, isFalse);

    await tester.tap(find.text("That's me — continue"));
    await tester.pumpAndSettle();

    // In the shell now, with the public-device banner above everything.
    expect(find.textContaining('Public device'), findsOneWidget);
    expect(find.text('End session'), findsOneWidget);
    expect(env.store.readVenueSession()!.identityConfirmed, isTrue);

    // The banner's End session asks once, inline, then actually ends it:
    // signed out, secrets wiped, session record gone, front door again.
    await tester.tap(find.text('End session'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, end it'));
    await tester.pumpAndSettle();

    expect(find.byType(VenueSignInScreen), findsOneWidget);
    expect(env.auth.user, isNull);
    expect(env.secure.values, isEmpty);
    expect(env.store.readVenueSession(), isNull);
  });

  testWidgets('a screen reader finds the banner and can end the session',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final env = await pumpVenueApp(
      tester,
      artist: const AuthUser(
          uid: 'uid_ana', kind: AccountKind.google, displayName: 'Ana'),
    );
    await typeCodeAndGo(tester);
    await tester.tap(find.text("That's me — continue"));
    await tester.pumpAndSettle();

    final label = find.semantics.byLabel(RegExp('Public device.*Ana'));
    expect(label, findsOne);
    // A stop of its own, not the name of everything on the screen.
    expect(label.evaluate().single.childrenCount, 0);
    // The page below it, too.
    expect(find.semantics.byLabel(RegExp('^Create a new profile')), findsOne);
    tester.semantics.tap(find.semantics.byLabel('End session'));
    await tester.pumpAndSettle();
    tester.semantics.tap(find.semantics.byLabel('Yes, end it'));
    await tester.pumpAndSettle();
    expect(find.byType(VenueSignInScreen), findsOneWidget);
    expect(env.auth.user, isNull);
    semantics.dispose();
  });

  testWidgets(
      'a wrong account (mistyped or stranger-approved code) is caught by the '
      'identity screen, and "this isn\'t me" leaves nothing behind',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final env = await pumpVenueApp(
      tester,
      artist: const AuthUser(
          uid: 'uid_mallory',
          kind: AccountKind.google,
          displayName: 'Mallory',
          email: 'mallory@example.com'),
    );

    await typeCodeAndGo(tester);

    // The tablet never slides silently into an account: the name is shown
    // and the artist must say "that's me" first.
    expect(find.byType(VenueIdentityScreen), findsOneWidget);
    expect(find.text('Mallory'), findsOneWidget);

    await tester.tap(find.text("This isn't me — sign out"));
    await tester.pumpAndSettle();

    // Back at the front door, signed out, session record gone, cached
    // secrets scrubbed, and no directory row remembering the account.
    expect(find.byType(VenueSignInScreen), findsOneWidget);
    expect(env.auth.user, isNull);
    expect(env.store.readVenueSession(), isNull);
    expect(env.secure.values, isEmpty);

    final container = ProviderScope.containerOf(
        tester.element(find.byType(VenueSignInScreen)));
    expect(
        container.read(accountsDirectoryProvider).contains('uid_mallory'),
        isFalse);
    expect(container.read(accountsDirectoryProvider).activeAccountId,
        kLocalAccountId);
  });

  testWidgets(
      'the signed-out front door always offers a way out of venue mode — '
      'a mis-tapped device kind must never be a soft-lock', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final env = await pumpVenueApp(
      tester,
      artist: const AuthUser(uid: 'uid_x', kind: AccountKind.google),
    );

    // Venue mode's front door has no Settings, no back button — the escape
    // must live ON this screen or nowhere.
    expect(find.byType(VenueSignInScreen), findsOneWidget);
    final escape = find.text("This isn't a venue device");
    await tester.scrollUntilVisible(escape, 80,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(escape);
    await tester.pumpAndSettle();

    // Same blunt warning as the Settings kind change — it IS that wipe.
    expect(find.text('Wipe this device?'), findsOneWidget);

    // Backing out leaves venue mode untouched.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(env.store.readDeviceKind(), DeviceKind.venue);
    expect(find.byType(VenueSignInScreen), findsOneWidget);

    // Going through wipes the device kind and returns to onboarding.
    await tester.tap(escape);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wipe and start over'));
    await tester.pumpAndSettle();

    expect(env.store.readDeviceKind(), isNull,
        reason: 'the kind is cleared — the device chooses again');
    expect(find.byType(VenueSignInScreen), findsNothing,
        reason: 'the gate must fall away, not re-render the locked door');
  });

  testWidgets('a random QR payload is refused with a clear message',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final env = await pumpVenueApp(
      tester,
      artist: const AuthUser(uid: 'uid_x', kind: AccountKind.google),
    );

    await tester.enterText(
        find.byType(TextField).first, 'https://example.com/poster');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.textContaining("doesn't look like a live.tips code"),
        findsOneWidget);
    expect(env.link.calls, isEmpty,
        reason: 'nothing that fails the shape check may reach the backend');
  });

  testWidgets(
      'backing out of "Confirm on your phone" never collects the token: a code '
      'confirmed after the tablet leaves stays uncollected (#58)', (tester) async {
    await tester.binding.setSurfaceSize(const Size(700, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // The artist has NOT tapped confirm yet, so the poll must keep waiting.
    final link = FakeLinkCodeService(
      token: fakeCustomToken('uid_ana'),
      confirmed: false,
    );
    String? delivered;

    final store = await seededStore();
    Widget host({required bool showEntry}) => ProviderScope(
          overrides: [
            localStoreProvider.overrideWithValue(store),
            linkCodeServiceProvider.overrideWithValue(link),
            venueCameraAvailableProvider.overrideWithValue(false),
            deviceRegistryProvider.overrideWithValue(
                DeviceRegistry(db: null, deviceId: 'dev_tablet')),
            describeDeviceProvider.overrideWithValue(() async =>
                const DeviceDescription(name: 'Bar iPad', platform: 'android')),
          ],
          child: MaterialApp(
            theme: buildLightTheme(),
            localizationsDelegates: kTestL10nDelegates,
            locale: const Locale('en'),
            home: Scaffold(
              body: showEntry
                  ? VenueCodeEntry(onToken: (t) async {
                      delivered = t;
                      return null;
                    })
                  : const SizedBox.shrink(),
            ),
          ),
        );

    await tester.pumpWidget(host(showEntry: true));
    await tester.enterText(find.byType(TextField).first, _artistCode);
    await tester.tap(find.text('Continue'));
    await tester.pump(); // redeem
    await tester.pump(); // first collect → pending → enter the waiting phase

    // We are on "Confirm on your phone", and the poll has already asked once.
    expect(find.text('Confirm on your phone'), findsOneWidget);
    expect(link.calls, ['redeem:$_artistCode:dev_tablet', 'collect:nonce_1']);
    expect(link.tokenCollected, isFalse);

    // The tablet backs out — the widget is disposed (mounted → false).
    await tester.pumpWidget(host(showEntry: false));

    // ...and only NOW does the artist tap confirm on their phone.
    link.confirmed = true;

    // Let the dead poll loop wake from several intervals. Pre-fix it collects
    // the token the moment confirm lands, burning the code and lighting the
    // phone's success card for a sign-in that never happened. With keepWaiting
    // it refuses to poll again once the tablet is gone.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));

    expect(link.tokenCollected, isFalse,
        reason: 'a disposed tablet must not collect (and burn) the token');
    expect(link.calls, ['redeem:$_artistCode:dev_tablet', 'collect:nonce_1'],
        reason: 'no second collect fired after the widget was disposed');
    expect(delivered, isNull,
        reason: 'no token reached onToken, so no ghost sign-in');
  });
}
