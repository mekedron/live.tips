import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// TIP-175: "Profile details" saves what the artist changed on it. During a set
/// the open band stays as it was, and the page can stand open for long: the rest
/// is what another device has saved meanwhile.
void main() {
  const band = StripeWorld.band;
  final key = fakeKey('abcd');
  const page = RelayJar(
    jarId: 'jar_1',
    tipUrl: 'https://tip.live.tips/t/jar_1',
    artistName: 'Neon Foxes',
    currency: 'eur',
    revolutUsername: 'foxes',
    message: 'Thanks',
    createdAtMs: 1,
  );

  late StripeWorld w;

  /// What fans see on the tip page.
  late Map<String, dynamic> fans;
  late bool pageFails;

  setUp(() {
    w = StripeWorld()..stripe.allow(key);
    fans = {};
    pageFails = false;
  });

  Future<StripeDevice> device(String id) async {
    final device = await w.device(id: id, also: [
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
      relayClientProvider.overrideWithValue(RelayClient(
          auth: FakeRelayAuth(owned: true),
          invoke: (name, args) async {
            if (name != 'updateJarProfile') return const {};
            // No server answers before the database has shown a write of ours.
            await pumpEventQueue();
            if (pageFails) throw http.ClientException('offline');
            fans = Map<String, dynamic>.from(args['profile'] as Map);
            return const {};
          })),
    ]);
    final data = device.container.read(accountDataRepositoryProvider);
    await data.writeRelaySecret(band, 'sec_1');
    return device;
  }

  /// A phone and a tablet with the band, which has a tip page, and with
  /// [stripe] a tip link.
  Future<({StripeDevice phone, StripeDevice tablet})> both(WidgetTester tester,
          {required bool stripe}) async =>
      (await tester.runAsync(() async {
        await w.addBand();
        await w.bandDoc().update({'relayJar': page.toJson()});
        final phone = await device('phone');
        final tablet = await device('tablet');
        if (stripe) {
          await phone.stripe.connect(key, draft: StripeDevice.draft);
          await tablet.stripe.connect(key, draft: StripeDevice.draft);
        }
        await pumpEventQueue(times: 200);
        return (phone: phone, tablet: tablet);
      }))!;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> open(WidgetTester tester, StripeDevice on) async {
    tester.view
      ..physicalSize = const Size(700, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: on.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const Scaffold(body: Text('below')),
      ),
    ));
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(builder: (_) => const AccountDetailsScreen()));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await settle(tester);
  }

  Future<void> pick(WidgetTester tester, String from, String to) async {
    await tap(tester, find.textContaining('$from —'));
    await tap(tester, find.textContaining('$to —').last);
  }

  Future<void> saveName(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).first, 'The Foxes');
    await tap(tester, find.text('Save changes'));
  }

  Future<void> start(WidgetTester tester, StripeDevice on) async {
    final set = on.container.read(liveSessionProvider.notifier);
    await tester.runAsync(() => set.start(goalMinor: 10000));
    await settle(tester);
    addTearDown(() => tester.runAsync(set.stop));
  }

  Future<void> save(WidgetTester tester, StripeDevice on,
      {String currency = 'eur', String thanks = 'Thanks'}) async {
    await tester.runAsync(() async {
      await on.stripe.saveDetails(
          name: 'Neon Foxes', currency: currency, thankYouMessage: thanks);
      await pumpEventQueue(times: 200);
    });
    await settle(tester);
  }

  testWidgets('a new name during a set keeps the currency of another device',
      (tester) async {
    final (:phone, :tablet) = await both(tester, stripe: false);
    await start(tester, phone);
    await save(tester, tablet, currency: 'nok');
    expect(phone.app.currency, 'eur');

    await open(tester, phone);
    await saveName(tester);
    expect(find.text('below'), findsOneWidget);
    final now = (await tester.runAsync(w.bandData))!;
    expect(now['name'], 'The Foxes');
    expect(now['currency'], 'nok');
    expect(now['relayJar'], containsPair('currency', 'nok'));
    expect(now['relayJar'], containsPair('artistName', 'The Foxes'));
    expect(fans['currency'], 'nok');
    expect(fans['artistName'], 'The Foxes');
    expect(phone.container.read(liveSessionProvider)!.session.currency, 'eur');
  });

  testWidgets('a new name during a set keeps the thank-you message, also at '
      'Stripe', (tester) async {
    final (:phone, :tablet) = await both(tester, stripe: true);
    await start(tester, phone);
    await save(tester, tablet, thanks: 'Cheers');
    expect(phone.app.tipJar!.thankYouMessage, 'Thanks');

    await open(tester, phone);
    await saveName(tester);
    expect(find.text('below'), findsOneWidget);
    final now = (await tester.runAsync(w.bandData))!;
    expect(now['name'], 'The Foxes');
    expect(now['tipJar'], containsPair('thankYouMessage', 'Cheers'));
    expect(now['tipJar'], containsPair('displayName', 'The Foxes'));
    expect(now['relayJar'], containsPair('message', 'Cheers'));
    expect(fans['message'], 'Cheers');
  });

  testWidgets('a page that was open meanwhile does not replace the new link',
      (tester) async {
    final (:phone, :tablet) = await both(tester, stripe: true);
    await open(tester, phone);
    await save(tester, tablet, currency: 'nok');
    final link = tablet.app.tipJar!.paymentLinkId;
    final links = w.stripe.links.length;

    expect(find.textContaining('creates a new Stripe link'), findsNothing);
    await saveName(tester);
    expect(find.text('Replace your Stripe link?'), findsNothing);
    expect(find.text('below'), findsOneWidget);
    final now = (await tester.runAsync(w.bandData))!;
    expect(now['name'], 'The Foxes');
    expect(now['tipJar'], containsPair('paymentLinkId', link));
    expect(now['tipJar'], containsPair('currency', 'nok'));
    expect(fans['currency'], 'nok');
    expect(w.stripe.links, hasLength(links));
    expect(w.stripe.links[link]!['active'], isTrue);
  });

  testWidgets('after a save that broke off the first currency can be taken '
      'again', (tester) async {
    final (:phone, tablet: _) = await both(tester, stripe: true);
    await open(tester, phone);
    await pick(tester, 'EUR', 'USD');
    pageFails = true;
    await tap(tester, find.text('Save changes'));
    await tap(tester, find.text('Replace link'));
    expect(find.byType(AccountDetailsScreen), findsOneWidget);
    expect(phone.app.tipJar!.currency, 'usd');

    pageFails = false;
    await pick(tester, 'USD', 'EUR');
    await tap(tester, find.text('Save changes'));
    await tap(tester, find.text('Replace link'));
    expect(find.text('below'), findsOneWidget);
    expect(phone.app.tipJar!.currency, 'eur');
    expect(phone.app.relayJar!.currency, 'eur');
    expect(fans['currency'], 'eur');
  });
}
