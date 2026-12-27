import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/features/settings/scan_device_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/news.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/providers.dart' show activeSessionProvider;
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/terms_notice.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:live_tips/widgets/code_scanner.dart';
import 'package:mobile_scanner/mobile_scanner.dart' show MobileScannerPlatform;

import 'live_screen_leave_test.dart' show mockWakelock;
import 'stripe_key_transfer_screens_test.dart' show FakeCamera;
import 'stripe_world.dart';
import 'venue_sign_in_test.dart' show FakeLinkCodeService, fakeCustomToken;

/// "Add device" on a device that was signed out from another one and has not
/// noticed it yet. The code itself makes it notice: the old key goes, and the
/// artist gets in with that same code. In the whole app, because what stood in
/// the way were the pages and guards around the code page.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const uid = StripeWorld.uid;
  const band = StripeWorld.band;
  const code = 'AAAAAAAAAAAAAAAAAAAAAA';
  final key = fakeKey('abcd');
  final notice = find.textContaining('This device was signed out');

  late StripeWorld w;
  late EndableSession session;
  late _Server codes;
  late StreamController<String> links;
  late DateTime now;

  setUp(() {
    mockWakelock();
    now = DateTime.now();
    MobileScannerPlatform.instance = FakeCamera();
    w = StripeWorld()..stripe.allow(key);
    w.exists[uid] = true;
    session = EndableSession(w.db);
    codes = _Server(w, session);
    links = StreamController();
    addTearDown(links.close);
  });

  Future<void> settle(WidgetTester tester, [int rounds = 4]) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      for (var j = 0; j < 4; j++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }
  }

  List<Override> also() => [
        clockProvider.overrideWithValue(() => now),
        linkCodeServiceProvider.overrideWith((ref) => _Codes(
            codes,
            ref.watch(accountsDirectoryProvider
                .select((directory) => directory.activeAccountId)))),
        deepLinkCodesProvider.overrideWith((ref) => links.stream),
        scannerAvailableProvider.overrideWithValue(false),
        describeDeviceProvider.overrideWithValue(() async =>
            const DeviceDescription(name: 'Phone', platform: 'ios')),
      ];

  /// The app on a device that has the key of the account.
  Future<StripeDevice> app(WidgetTester tester,
      {bool signedIn = true, DeviceKind kind = DeviceKind.performer}) async {
    late StripeDevice device;
    await tester.runAsync(() async {
      await w.addBand();
      final first = await w.device();
      await first.stripe.connect(key, draft: StripeDevice.draft);
      await first.local.saveDeviceKind(kind);
      device = await w.device(
          restarts: first,
          signedIn: signedIn,
          kind: kind,
          through: session,
          also: also());
    });
    codes.device = device;
    expect(await device.key, key);
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Home watches them. Asleep under the code page they would wake up in the
    // middle of a build, which Riverpod refuses in debug builds.
    device.container
      ..listen(notificationPrefsProvider, (_, _) {})
      ..listen(pushStatusProvider, (_, _) {})
      ..listen(pushNudgeVisibleProvider, (_, _) {})
      ..listen(unreadNotificationsProvider, (_, _) {})
      ..listen(newsListProvider, (_, _) {})
      ..listen(unreadImportantNewsProvider, (_, _) {})
      ..listen(dueNewsProvider, (_, _) {})
      ..listen(termsNoticeProvider, (_, _) {})
      ..listen(activeSessionProvider, (_, _) {});
    await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container, child: const LiveTipsApp()));
    await settle(tester);
    return device;
  }

  Future<void> signOutElsewhere(WidgetTester tester) => tester.runAsync(() async {
        session.end();
        await w.db.doc('users/$uid/devices/phone').update({'revoked': true});
      });

  /// The app is gone, and with it what it still waits for.
  Future<void> close(WidgetTester tester, StripeDevice device) async {
    await tester.pumpWidget(const SizedBox());
    device.container.dispose();
    await tester.pump(const Duration(minutes: 1));
  }

  /// Settings, the account, Security, "Scan QR", as far as the routes go.
  Future<void> openCodePage(WidgetTester tester) async {
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(navigator.push(RootBoundRoute<void>(
        builder: (_) => const Scaffold(body: Text('the account')))));
    await settle(tester, 1);
    unawaited(navigator.push(
        CodeEntryRoute<void>(builder: (_) => const ScanDeviceScreen())));
    await settle(tester, 1);
  }

  Future<void> type(WidgetTester tester) async {
    if (find.byType(TextField).evaluate().isEmpty) {
      await tester.tap(find.text('Type the code instead'));
      await tester.pump();
    }
    await tester.enterText(find.byType(TextField).last, code);
    await tester.tap(find.text('Continue').last);
    await settle(tester);
  }

  /// In, without the old key, and still in when the app has asked again.
  Future<void> expectIn(WidgetTester tester, StripeDevice device) async {
    await settle(tester);
    expect(codes.keyAtUse, [null], reason: 'one code, used after the key went');
    expect(device.container.read(authControllerProvider).user?.uid, uid);
    expect(device.container.read(accountsDirectoryProvider).activeAccountId, uid);
    expect(device.secure.values, isEmpty);
    expect(find.byType(ScanDeviceScreen), findsNothing);
    expect(find.text('the account'), findsNothing);
    expect(notice, findsNothing);
    now = now.add(const Duration(minutes: 61));
    await tester.pump(const Duration(minutes: 5, seconds: 1));
    await settle(tester);
    expect(device.container.read(authControllerProvider).user?.uid, uid);
    await close(tester, device);
  }

  testWidgets('the app is open, and its session had ended', (tester) async {
    final phone = await app(tester, signedIn: false);
    await signOutElsewhere(tester);
    await openCodePage(tester);
    expect(await phone.key, key, reason: 'it has not asked yet');
    await type(tester);
    await expectIn(tester, phone);
  });

  for (final signedIn in [true, false]) {
    testWidgets(
        'a code link opens the closed app, and the question of the start is '
        'under way, session ${signedIn ? 'alive' : 'dead'}', (tester) async {
      final answer = Completer<void>();
      w.answering = answer.future;
      final phone = await app(tester, signedIn: signedIn);
      await signOutElsewhere(tester);
      links.add(code);
      await settle(tester);
      expect(find.byType(ScanDeviceScreen), findsOneWidget);
      expect(codes.keyAtUse, isEmpty);
      answer.complete();
      await expectIn(tester, phone);
    });
  }

  testWidgets('the sign-out is under way and waits for a set', (tester) async {
    final phone = await app(tester);
    final set = phone.container.read(liveSessionProvider.notifier);
    await tester.runAsync(() => set.start(goalMinor: 1000));
    session.silent = true;
    // "Revoke": the device reads the mark itself, no question is asked.
    await tester.runAsync(() =>
        w.db.doc('users/$uid/devices/phone').update({'revoked': true}));
    await settle(tester, 1);
    expect(await phone.key, isNull);
    await openCodePage(tester);
    await type(tester);
    expect(codes.keyAtUse, isEmpty, reason: 'the old session must end first');
    await tester.pump(const Duration(seconds: 20));
    await expectIn(tester, phone);
  });

  testWidgets('without an answer the code is not used, and "Back" leaves',
      (tester) async {
    final phone = await app(tester, signedIn: false);
    await signOutElsewhere(tester);
    await openCodePage(tester);
    w.exists.remove(uid);
    await type(tester);
    expect(find.textContaining('No connection'), findsWidgets);
    expect(codes.keyAtUse, isEmpty);
    expect(await phone.key, key);
    // Back on the network the app hears it. The code page stays, but what is
    // beneath it was about the account.
    w.exists[uid] = true;
    now = now.add(const Duration(minutes: 61));
    await tester.pump(const Duration(minutes: 5, seconds: 1));
    await settle(tester);
    expect(await phone.key, isNull);
    expect(find.byType(ScanDeviceScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await settle(tester);
    expect(find.byType(ScanDeviceScreen), findsNothing);
    expect(find.text('the account'), findsNothing);
    await close(tester, phone);
  });

  testWidgets('a page that was left does not use the code', (tester) async {
    final phone = await app(tester, signedIn: false);
    await signOutElsewhere(tester);
    final answer = Completer<void>();
    w.answering = answer.future;
    await openCodePage(tester);
    await type(tester);
    await tester.tap(find.byType(BackButton).last);
    await settle(tester);
    expect(find.byType(ScanDeviceScreen), findsNothing);
    answer.complete();
    await settle(tester);
    expect(await phone.key, isNull);
    expect(codes.keyAtUse, isEmpty);
    await close(tester, phone);
  });

  group('a venue tablet', () {
    Future<void> expectVenueIn(WidgetTester tester, StripeDevice tablet) async {
      await settle(tester);
      expect(codes.keyAtUse, [null]);
      expect(tablet.container.read(authControllerProvider).user?.uid, uid);
      expect(tablet.container.read(venueSessionProvider)?.uid, uid);
      expect(tablet.secure.values, isEmpty);
      now = now.add(const Duration(minutes: 61));
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      await settle(tester);
      expect(tablet.container.read(venueSessionProvider)?.uid, uid);
      await close(tester, tablet);
    }

    for (final running in [false, true]) {
      testWidgets(
          'with a key from before'
          '${running ? ', and the question of the start under way' : ''}',
          (tester) async {
        final answer = Completer<void>();
        if (running) w.answering = answer.future;
        // Nobody is signed in, but the key and its note are still here.
        final tablet = await app(tester, signedIn: false, kind: DeviceKind.venue);
        await signOutElsewhere(tester);
        await tablet.local.noteStripeKeyBand(uid, band);
        await tablet.secure.writeDeviceKey(band, key);
        await type(tester);
        if (running) {
          expect(codes.keyAtUse, isEmpty);
          answer.complete();
        }
        await expectVenueIn(tester, tablet);
      });
    }
  });
}

/// The server's side of a code, with the artist's "confirm" on the other
/// device: it takes the mark away and lets this one in with a new session.
class _Server {
  _Server(this.world, this.session);

  final StripeWorld world;
  final EndableSession session;
  late StripeDevice device;

  /// The key this device had whenever a code was used.
  final keyAtUse = <String?>[];
}

/// Speaks through the session of [account], like the real one, and is of no
/// use once this device has left that account.
class _Codes extends FakeLinkCodeService {
  _Codes(this.server, this.account)
      : super(token: fakeCustomToken(StripeWorld.uid));

  final _Server server;
  final String account;

  @override
  Future<String> redeemLinkCode({
    required String code,
    required String deviceName,
    required String devicePlatform,
    String? deviceId,
  }) async {
    if (!server.device.container
        .read(accountsDirectoryProvider)
        .contains(account)) {
      throw const LinkCodeError(LinkCodeErrorKind.network, 'app deleted');
    }
    server.keyAtUse.add(await server.device.key);
    await server.world.db
        .doc('users/${StripeWorld.uid}/devices/phone')
        .update({'revoked': false});
    server.session
      ..silent = false
      ..resume();
    return super.redeemLinkCode(
        code: code,
        deviceName: deviceName,
        devicePlatform: devicePlatform,
        deviceId: deviceId);
  }
}
