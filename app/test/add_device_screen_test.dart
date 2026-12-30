import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/features/settings/add_device_screen.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';
import 'package:live_tips/widgets/qr_card.dart';

import 'helpers.dart';

const _code = 'AbCd1234_-ZzYyXxWwVvQq'; // 22 chars, like the server mints

/// A scriptable [LinkCodeService]: the code it hands out, the doc updates it
/// pushes, and whether the confirm ever landed.
class FakeLinkCodeService extends LinkCodeService {
  FakeLinkCodeService({this.failWith, this.lasts = const Duration(minutes: 2)})
      : super();

  Duration lasts;

  /// When set, createLinkCode throws this instead of minting a code.
  final LinkCodeErrorKind? failWith;

  final _states = StreamController<LinkCodeState>.broadcast();
  String? confirmed;

  /// When set, confirmLinkCode throws this.
  LinkCodeErrorKind? refuses;

  /// While set, each answer to confirmLinkCode waits until the test gives it.
  List<Completer<void>>? answers;
  int created = 0;

  void push(LinkCodeState state) => _states.add(state);

  @override
  Future<LinkCode> createLinkCode() async {
    created++;
    final kind = failWith;
    if (kind != null) throw LinkCodeError(kind);
    return LinkCode(
      code: created == 1 ? _code : '$_code$created',
      expiresAtMs:
          DateTime.now().add(lasts).millisecondsSinceEpoch,
    );
  }

  @override
  Stream<LinkCodeState> watchLinkCode(String code) => _states.stream;

  @override
  Future<void> confirmLinkCode(String code) async {
    if (answers case final answers?) {
      final answer = Completer<void>();
      answers.add(answer);
      await answer.future;
    }
    final kind = refuses;
    if (kind != null) throw LinkCodeError(kind);
    confirmed = code;
  }
}

Future<FakeLinkCodeService> _pump(
  WidgetTester tester, {
  LinkCodeErrorKind? failWith,
  Duration lasts = const Duration(minutes: 2),
}) async {
  await tester.binding.setSurfaceSize(const Size(600, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final localStore = await seededStore();
  final service = FakeLinkCodeService(failWith: failWith, lasts: lasts);
  addTearDown(service._states.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(localStore),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        accountLinkCodesProvider.overrideWithValue((_) => service),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const AddDeviceScreen(),
      ),
    ),
  );
  // Not pumpAndSettle: the expiry countdown ticks forever by design.
  await tester.pump();
  await tester.pump();
  return service;
}

void main() {
  testWidgets('a fresh code renders as a QR of the universal link', (
    tester,
  ) async {
    await _pump(tester);

    final qr = tester.widget<QrBlock>(find.byType(QrBlock));
    expect(qr.data, 'https://tip.live.tips/link#c=$_code');
    // The code is also readable for anyone who'd rather type it.
    expect(find.text(_code), findsOneWidget);
    expect(find.textContaining('Expires in'), findsOneWidget);
  });

  testWidgets('a scan (claimed) shows the requester and asks to confirm', (
    tester,
  ) async {
    final service = await _pump(tester);

    service.push(const LinkCodeState(
      status: LinkCodeStatus.claimed,
      requesterName: "Casey's iPad",
      requesterPlatform: 'ios',
    ));
    await tester.pump();
    await tester.pump();

    expect(find.text("Sign in Casey's iPad?"), findsOneWidget);
    expect(find.textContaining('is waiting to be let in'), findsOneWidget);
    // The QR is gone — nobody else gets to scan this code now.
    expect(find.byType(QrBlock), findsNothing);
    expect(service.confirmed, isNull);

    await tester.tap(find.text('Sign it in'));
    await tester.pump();
    expect(service.confirmed, _code);
  });

  testWidgets('denying kills the code and offers a fresh one', (tester) async {
    final service = await _pump(tester);

    service.push(const LinkCodeState(
      status: LinkCodeStatus.claimed,
      requesterName: 'Someone else',
      requesterPlatform: 'android',
    ));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text("That's not me"));
    await tester.pump();

    expect(service.confirmed, isNull);
    expect(find.textContaining('Denied.'), findsOneWidget);

    await tester.tap(find.text('New code'));
    await tester.pump();
    await tester.pump();
    expect(service.created, 2);
    expect(find.byType(QrBlock), findsOneWidget);
  });

  testWidgets('once used, the screen says the device is in', (tester) async {
    final service = await _pump(tester);

    service.push(const LinkCodeState(
      status: LinkCodeStatus.used,
      requesterName: "Casey's iPad",
      requesterPlatform: 'ios',
    ));
    await tester.pump();
    await tester.pump();

    // Honest, not triumphant: 'used' means the device COLLECTED its sign-in
    // token — it is still finishing on its own side. "X is on your account
    // now" was a lie whenever the token mint failed after the status flip
    // (see collectLinkTokenHandler's mint-before-burn).
    expect(find.text('Device let in'), findsOneWidget);
    expect(
        find.text("Casey's iPad picked up its sign-in and is finishing up on "
            'its side. It should appear in your device list in a moment.'),
        findsOneWidget);
  });

  testWidgets('"Sign it in" that comes too late says so', (tester) async {
    final service = await _pump(tester);
    service
      ..refuses = LinkCodeErrorKind.failedPrecondition
      ..push(const LinkCodeState(
          status: LinkCodeStatus.claimed,
          requesterName: "Casey's iPad",
          requesterPlatform: 'ios'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Sign it in'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('This code expired'), findsOneWidget);
    expect(find.textContaining('Guest accounts'), findsNothing);
    await tester.tap(find.text('New code'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(QrBlock), findsOneWidget);
  });

  group('"Sign it in" without an answer', () {
    const offline = 'Check your internet, then try again.';
    LinkCodeState state(LinkCodeStatus status) => LinkCodeState(
        status: status, requesterName: "Casey's iPad", requesterPlatform: 'ios');

    Future<void> confirm(WidgetTester tester) async {
      await tester.tap(find.text('Sign it in'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Future<FakeLinkCodeService> lost(
        WidgetTester tester, LinkCodeErrorKind kind) async {
      final service = await _pump(tester);
      service
        ..refuses = kind
        ..push(state(LinkCodeStatus.claimed));
      await tester.pump();
      await tester.pump();
      await confirm(tester);
      return service;
    }

    for (final kind in [LinkCodeErrorKind.network, LinkCodeErrorKind.unknown]) {
      testWidgets('${kind.name}: the question stays, and can be answered again',
          (tester) async {
        final service = await lost(tester, kind);
        expect(find.text(offline), findsOneWidget);
        expect(find.text("Sign in Casey's iPad?"), findsOneWidget);
        expect(find.textContaining("Couldn't create a code"), findsNothing);
        expect(find.text("That's not me"), findsNothing,
            reason: 'the device may be in');

        service.refuses = null;
        await confirm(tester);
        expect(service.confirmed, _code);
        expect(find.text(offline), findsNothing);
      });
    }

    for (final again in [false, true]) {
      testWidgets(
          'a yes to the ${again ? 'second' : 'first'} tap ends the question, '
          'also when the news of the code is late', (tester) async {
        final service = again
            ? await lost(tester, LinkCodeErrorKind.network)
            : await _pump(tester);
        service
          ..refuses = null
          ..push(state(LinkCodeStatus.claimed));
        await tester.pump();
        await tester.pump();
        await confirm(tester);

        // Neither button is there to say "expired" or "denied" of a device
        // that is being let in.
        for (var i = 0; i < 2; i++) {
          expect(find.textContaining('Confirmed. Finishing'), findsOneWidget);
          expect(find.text('Sign it in'), findsNothing);
          expect(find.text("That's not me"), findsNothing);
          // The old news once more.
          service.push(state(LinkCodeStatus.claimed));
          await tester.pump();
          await tester.pump();
        }
        service.push(state(LinkCodeStatus.used));
        await tester.pump();
        await tester.pump();
        expect(find.text('Device let in'), findsOneWidget);
      });
    }

    testWidgets('the device was let in all the same, and the screen says so',
        (tester) async {
      final service = await lost(tester, LinkCodeErrorKind.network);
      // The server does not take a second yes.
      service.refuses = LinkCodeErrorKind.failedPrecondition;
      await confirm(tester);
      expect(find.textContaining('This code expired'), findsNothing);
      service.push(state(LinkCodeStatus.used));
      await tester.pump();
      await tester.pump();
      expect(find.text('Device let in'), findsOneWidget);
    });

    testWidgets('a new code starts afresh', (tester) async {
      final service = await _pump(tester,
          lasts: const Duration(milliseconds: 300));
      service
        ..refuses = LinkCodeErrorKind.network
        ..push(state(LinkCodeStatus.claimed));
      await tester.pump();
      await tester.pump();
      await confirm(tester);
      await tester
          .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
      await tester.pump(const Duration(seconds: 1));
      service.lasts = const Duration(minutes: 2);
      await tester.tap(find.text('New code'));
      await tester.pump();
      await tester.pump();
      service.push(state(LinkCodeStatus.claimed));
      await tester.pump();
      await tester.pump();
      expect(find.text(offline), findsNothing);
      expect(find.text("That's not me"), findsOneWidget);
    });
  });

  group('when the time is up', () {
    const lasts = Duration(milliseconds: 300);

    LinkCodeState state(LinkCodeStatus status) => LinkCodeState(
        status: status, requesterName: "Casey's iPad", requesterPlatform: 'ios');

    /// The countdown reads the real clock.
    Future<void> timeUp(WidgetTester tester) async {
      await tester.runAsync(() => Future<void>.delayed(lasts * 2));
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('a device that was let in stays let in', (tester) async {
      final service = await _pump(tester, lasts: lasts);
      service.push(state(LinkCodeStatus.used));
      await tester.pump();
      await tester.pump();
      await timeUp(tester);
      expect(find.text('Device let in'), findsOneWidget);
      // The server deletes the code within the hour.
      service.push(const LinkCodeState(status: LinkCodeStatus.unknown));
      await tester.pump();
      await tester.pump();
      expect(find.text('Device let in'), findsOneWidget);
      expect(find.text('New code'), findsNothing);
    });

    for (final (kind, news) in [
      (LinkCodeErrorKind.failedPrecondition, 'refusal'),
      (LinkCodeErrorKind.unknown, 'error'),
      (null, 'yes'),
    ]) {
      testWidgets('a late $news about it leaves the new code alone',
          (tester) async {
        final service = await _pump(tester, lasts: lasts);
        final answers = service.answers = [];
        Future<void> confirm() async {
          service.push(state(LinkCodeStatus.claimed));
          await tester.pump();
          await tester.pump();
          await tester.tap(find.text('Sign it in'));
          await tester.pump();
        }

        void answer(int which, LinkCodeErrorKind? kind) => kind == null
            ? answers[which].complete()
            : answers[which].completeError(LinkCodeError(kind));
        bool busy() =>
            tester.widget<LtPrimaryButton>(find.byType(LtPrimaryButton)).busy;

        await confirm();
        await timeUp(tester);
        service.lasts = const Duration(minutes: 2);
        await tester.tap(find.text('New code'));
        await tester.pump();
        await tester.pump();
        expect(find.byType(QrBlock), findsOneWidget);
        service.push(state(LinkCodeStatus.claimed));
        await tester.pump();
        await tester.pump();
        expect(busy(), isFalse, reason: 'nobody has confirmed the new one');
        await confirm();
        answer(0, kind);
        await tester.pump();
        await tester.pump();
        expect(find.text("Sign in Casey's iPad?"), findsOneWidget);
        expect(busy(), isTrue, reason: 'the new one has no answer yet');
        answer(1, LinkCodeErrorKind.failedPrecondition);
        await tester.pump();
        await tester.pump();
        expect(find.textContaining('This code expired'), findsOneWidget);
      });
    }

    testWidgets('the news that it was let in just before still counts',
        (tester) async {
      final service = await _pump(tester, lasts: lasts);
      await timeUp(tester);
      expect(find.text('New code'), findsOneWidget);
      service.push(state(LinkCodeStatus.used));
      await tester.pump();
      await tester.pump();
      expect(find.text('Device let in'), findsOneWidget);
    });

    for (final status in [
      null,
      LinkCodeStatus.pending,
      LinkCodeStatus.claimed,
      LinkCodeStatus.confirmed,
    ]) {
      testWidgets('a code has expired: ${status?.name ?? 'no news of it'}',
          (tester) async {
        final service = await _pump(tester, lasts: lasts);
        if (status != null) service.push(state(status));
        await tester.pump();
        await tester.pump();
        expect(find.text('New code'), findsNothing);
        await timeUp(tester);
        expect(find.textContaining('expired'), findsOneWidget);
        expect(find.text('New code'), findsOneWidget);
        expect(find.text('Sign it in'), findsNothing);
      });
    }
  });

  testWidgets('a guest account is told to link a provider, with no retry', (
    tester,
  ) async {
    await _pump(tester, failWith: LinkCodeErrorKind.failedPrecondition);

    expect(find.textContaining("Guest accounts can't add devices"),
        findsOneWidget);
    expect(find.text('New code'), findsNothing);
  });

  testWidgets('too many open codes is a retryable message', (tester) async {
    await _pump(tester, failWith: LinkCodeErrorKind.resourceExhausted);

    expect(find.textContaining('Too many codes open'), findsOneWidget);
    expect(find.text('New code'), findsOneWidget);
  });
}
