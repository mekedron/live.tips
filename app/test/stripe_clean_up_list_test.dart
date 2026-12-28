import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/stripe_onboarding.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/stripe/stripe_clean_up.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_requests.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/onboarding/profile_pick_screen.dart';
import 'package:live_tips/features/onboarding/welcome_screen.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_clean_up_list.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

class _Account extends AccountService {
  @override
  Future<List<String>> deleteAccount() async => const [];
}

/// What the version before this one makes of a saved list, copied from it.
({String id, String? uid, String? webhook, bool links, int songs, bool live})
    _versionBefore(Map<String, dynamic> json) => (
          id: json['id'] as String,
          uid: json['uid'] as String?,
          webhook: json['webhook'] as String?,
          links: json['links'] == true,
          songs: (json['songs'] as num?)?.toInt() ?? 0,
          live: json['livemode'] as bool,
        );

Map<String, dynamic> _song(String link, String title) => SongEntry(
      id: 'sng_$link',
      title: title,
      stripe: StripeSongLink(
        productId: 'prod_s',
        priceId: 'price_s',
        paymentLinkId: link,
        url: 'https://buy.stripe.com/$link',
        priceMinor: 500,
        title: title,
      ),
    ).toJson();

Map<String, dynamic> _songs(Map<String, String> songs) => {
      'songRequests': {
        ...const SongRequestSettings(enabled: true).toJson(),
        'songs': [
          for (final MapEntry(:key, :value) in songs.entries) _song(key, value),
        ],
      },
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');

  List<KeptLeftovers> listed(StripeDevice device) => stillToCleanUp(
      device.container.read(stripeLeftoversProvider),
      stripeInUse(device.container.read(accountDataRepositoryProvider)));

  final title = find.text('Clean up in Stripe');
  final disconnected = find.text('Stripe is disconnected');
  final card = find.byType(StripeCleanUpCard);
  final open = find.text('Open the list');
  final later = find.text('Later');
  final done = find.text('Everything is done');

  const full = StripeLeftovers(
    bandName: 'Neon Foxes',
    webhook: 'https://tip.live.tips/stripe/webhook/conn_12345678',
    webhookIds: ['we_1'],
    links: true,
    songs: 1,
    linkList: [
      StripeLeftLink('plink_tip'),
      StripeLeftLink('plink_song', song: 'Lost Song'),
    ],
  );

  group('a saved list', () {
    test('of this version opens in the one before, and the other way round', () {
      final json = jsonDecode(jsonEncode(
              const KeptLeftovers('plink_tip', full, uid: 'u', later: true)
                  .toJson())) as Map<String, dynamic>;
      expect(_versionBefore(json), (
        id: 'plink_tip',
        uid: 'u',
        webhook: full.webhook,
        links: true,
        songs: 1,
        live: true,
      ));
      final again = KeptLeftovers.fromJson(json);
      expect(again.later, isTrue);
      expect(again.toJson(), json);
      expect(again.left.linkList.last.song, 'Lost Song');

      final old = KeptLeftovers.fromJson({
        for (final MapEntry(:key, :value) in json.entries)
          if (!{'linkList', 'webhookIds', 'later'}.contains(key)) key: value,
      });
      expect(old.later, isFalse);
      expect(old.tipLinkId, 'plink_tip');
      expect(old.webhookIds, isEmpty);
      expect(old.left.songs, 1);
    });

    test('has the ids of the webhooks also where they stood for the address', () {
      const old = KeptLeftovers(
          'x', StripeLeftovers(bandName: 'A', webhook: 'we_1, we_2'),
          uid: null);
      expect(old.webhookIds, ['we_1', 'we_2']);
    });

    test('goes without what is used again', () {
      const kept = KeptLeftovers('plink_tip', full, uid: null, later: true);
      KeptLeftovers but({
        Set<String> links = const {},
        Set<String> hooks = const {},
        Set<String> bands = const {},
      }) =>
          kept.without(StripeInUse(
              links: links, webhooks: hooks, bandsWithSongLinks: bands));

      expect(but(links: {'other'}, hooks: {'we_9'}), same(kept));
      expect(but(links: {'plink_tip'}).tipLinkId, isNull);
      expect(but(links: {'plink_tip'}).left.songs, 1);
      expect(but(links: {'plink_tip'}).later, isTrue);
      expect(but(links: {'plink_song'}).left.songs, 0);
      expect(but(links: {'plink_song'}).tipLinkId, 'plink_tip');
      expect(but(links: {'plink_tip', 'plink_song'}).left.links, isFalse);
      expect(but(hooks: {'we_1'}).left.webhook, isNull);
      expect(but(hooks: {full.webhook!}).left.webhook, isNull);
      expect(
          but(links: {'plink_tip', 'plink_song'}, hooks: {'we_1'}).left.isEmpty,
          isTrue);
      expect(but(bands: {'Neon Foxes'}), same(kept),
          reason: 'it knows its own songs');
    });

    test('of the version before cannot tell its songs from new ones', () {
      const kept = KeptLeftovers('plink_tip',
          StripeLeftovers(bandName: 'Neon Foxes', links: true, songs: 3),
          uid: null);
      final other =
          kept.without(const StripeInUse(bandsWithSongLinks: {'Two'}));
      expect(other.left.songs, 3);
      final again =
          kept.without(const StripeInUse(bandsWithSongLinks: {'Neon Foxes'}));
      expect(again.left.songs, 0);
      expect(again.tipLinkId, 'plink_tip');
      expect(kept.without(const StripeInUse(links: {'plink_tip'})).left.isEmpty,
          isTrue);
    });
  });

  test('only what the key could not remove is left', () async {
    final stripe = FakeStripe()..allow(key);
    for (final id in ['plink_tip', 'plink_song']) {
      stripe.links[id] = {'account': 'A', 'active': true};
    }
    final left = await StripeCleanUp(
      requests: StripeRequests(StripeClient(key, httpClient: stripe.client())),
      all: full,
      linkIds: const ['plink_tip', 'plink_song'],
    ).run();
    expect(left.isEmpty, isTrue);
    expect(stripe.links.values.map((link) => link['active']), [false, false]);

    stripe.allow(key, denied: {'payment_links:write'});
    final stays = await StripeCleanUp(
      requests: StripeRequests(StripeClient(key, httpClient: stripe.client())),
      all: full,
      linkIds: const ['plink_tip', 'plink_song'],
    ).run();
    expect(stays.linkList, hasLength(2));
    expect(stays.songs, 1);
    expect(stays.webhook, isNull);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pump(const Duration(seconds: 1));
    }
  }

  /// The whole app on a phone.
  Future<void> start(WidgetTester tester, StripeDevice device) async {
    tester.view.physicalSize = const Size(700, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => readAllNews(device.local));
    await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container, child: const LiveTipsApp()));
    await settle(tester);
  }

  Future<StripeDevice> restart(
      WidgetTester tester, StripeWorld w, StripeDevice device,
      {String id = 'tablet', bool signedIn = true}) async {
    await tester.pumpWidget(const SizedBox());
    late StripeDevice again;
    await tester.runAsync(() async =>
        again = await w.device(id: id, restarts: device, signedIn: signedIn));
    await start(tester, again);
    return again;
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await settle(tester);
  }

  /// The phone connected the band with two song links. The tablet has no key.
  Future<(StripeWorld, StripeDevice, StripeDevice)> connected(
      WidgetTester tester) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice phone;
    late StripeDevice tablet;
    await tester.runAsync(() async {
      await w.addBand(
          settings: _songs({'plink_a': 'Lost Song', 'plink_b': 'Hey Jude'}));
      for (final id in ['plink_a', 'plink_b']) {
        w.stripe.links[id] = {'account': 'A', 'active': true};
      }
      phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
      tablet = await w.device(id: 'tablet', also: [
        accountServiceProvider.overrideWithValue(_Account()),
      ]);
    });
    return (w, phone, tablet);
  }

  Future<void> push(WidgetTester tester, Widget page) async {
    unawaited(tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => page)));
    await settle(tester);
  }

  Future<void> disconnect(WidgetTester tester) async {
    await push(tester, const StripeKeyScreen());
    await tap(tester, find.byType(LtDangerButton));
    await tap(tester, find.text('Disconnect anyway'));
  }

  /// "Later", the phone's back button and a restart keep the list.
  /// "Everything is done" removes it.
  Future<void> expectKept(
      WidgetTester tester, StripeWorld w, StripeDevice device,
      {bool signedIn = true}) async {
    await tap(tester, later);
    tester.state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((route) => route.isFirst);
    await settle(tester);
    expect(done, findsNothing);
    expect(open, findsOneWidget);

    await tap(tester, open);
    expect(done, findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(done, findsNothing);
    expect(open, findsOneWidget);

    var again = await restart(tester, w, device, signedIn: signedIn);
    expect(done, findsNothing, reason: 'it opens by itself only once');
    await tap(tester, open);
    expect(title, findsNWidgets(2), reason: 'the card and the list');
    await tap(tester, done);
    expect(open, findsNothing);
    expect(again.local.readStripeLeftovers(), isEmpty);

    again = await restart(tester, w, again, signedIn: signedIn);
    expect(open, findsNothing);
    expect(done, findsNothing);
  }

  testWidgets('after a disconnect it names every link, and stays on Home until '
      'everything is done', (tester) async {
    final urls = <String>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') {
        urls.add((call.arguments as Map)['url'] as String);
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final (w, phone, tablet) = await connected(tester);
    final link = phone.app.tipJar!.paymentLinkId;
    final hook = phone.app.stripeConnection!.endpointId!;
    await start(tester, tablet);
    expect(open, findsNothing);
    await disconnect(tester);
    expect(disconnected, findsOneWidget);
    for (final text in [
      'Tips — Neon Foxes',
      'Request — Lost Song',
      'Request — Hey Jude',
      "Stripe's reports to live.tips",
    ]) {
      await tap(tester, find.text(text));
    }
    expect(urls, [
      for (final id in [link, 'plink_a', 'plink_b'])
        paymentLinkDashboardUrl(id, livemode: false),
      webhookDashboardUrl(hook, livemode: false),
    ]);
    expect(find.textContaining('Opened'), findsNWidgets(4));
    await expectKept(tester, w, tablet);
  });

  testWidgets('after the account is deleted it stays on the start screen',
      (tester) async {
    final (w, _, tablet) = await connected(tester);
    tester.view.physicalSize = const Size(700, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: tablet.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const SecurityScreen(),
      ),
    ));
    await settle(tester);
    await tap(tester, find.widgetWithText(OutlinedButton, 'Delete account'));
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tap(tester, find.widgetWithText(FilledButton, 'Delete forever'));
    final kept = tablet.local.readStripeLeftovers().single;
    expect(kept.uid, isNull);

    // The app is closed before the artist has read it.
    final again = await restart(tester, w, tablet, signedIn: false);
    expect(find.byType(WelcomeScreen, skipOffstage: false), findsOneWidget);
    expect(done, findsOneWidget);
    expect(find.text('Request — Lost Song'), findsOneWidget);
    await expectKept(tester, w, again, signedIn: false);
  });

  testWidgets('the list of a deleted account is on Home for whoever signs in',
      (tester) async {
    final w = StripeWorld();
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device();
      await phone.local.keepStripeLeftovers(
          const KeptLeftovers('plink_tip', full, uid: null, later: true));
    });
    await start(tester, phone);
    expect(done, findsNothing);
    expect(find.descendant(of: card, matching: open), findsOneWidget);
  });

  testWidgets('without any profile it is on the screen that asks for one',
      (tester) async {
    final w = StripeWorld();
    late StripeDevice phone;
    await tester.runAsync(() async {
      phone = await w.device();
      await phone.local.keepStripeLeftovers(const KeptLeftovers(
          'plink_tip', full,
          uid: StripeWorld.uid, later: true));
      // The server's word that there is no profile.
      await w.addBand();
      await pumpEventQueue();
      await w.bandDoc().delete();
      await pumpEventQueue();
    });
    await start(tester, phone);
    expect(find.byType(ProfilePickScreen), findsOneWidget);
    expect(open, findsOneWidget);
  });

  testWidgets('a link that is used again is not in the list, on both devices',
      (tester) async {
    final (w, phone, tablet) = await connected(tester);
    final link = phone.app.tipJar!.paymentLinkId;
    final used = (await tester.runAsync(w.bandData))!;
    await start(tester, tablet);
    await disconnect(tester);
    await tap(tester, later);
    await tester.runAsync(() async {
      for (final kept in tablet.local.readStripeLeftovers()) {
        await phone.local.keepStripeLeftovers(kept);
      }
      await phone.container.read(stripeLeftoversProvider.notifier).show();
    });
    List<String> links(StripeDevice device) => [
          for (final kept in listed(device))
            for (final left in kept.left.linkList) left.id,
        ];
    for (final device in [phone, tablet]) {
      expect(links(device), [link, 'plink_a', 'plink_b']);
    }

    // The phone connects the band again: first with one song link.
    Future<void> save(Map<String, dynamic> data) async {
      await tester
          .runAsync(() => w.bandDoc().set(data, SetOptions(merge: true)));
      await settle(tester);
    }

    await save({'bandSettings': _songs({'plink_a': 'Lost Song'})});
    for (final device in [phone, tablet]) {
      expect(links(device), [link, 'plink_b']);
    }
    tester.state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((route) => route.isFirst);
    await settle(tester);
    await tap(tester, open);
    expect(find.text('Tips — Neon Foxes'), findsOneWidget);
    // The list is open while the other device goes on.
    await save({'tipJar': used['tipJar']});
    expect(find.text('Tips — Neon Foxes'), findsNothing);
    expect(find.text('Request — Hey Jude'), findsOneWidget);
    await save(
        {'bandSettings': used['bandSettings'], 'stripeConnection': used['stripeConnection']});
    for (final device in [phone, tablet]) {
      expect(links(device), isEmpty);
      expect(listed(device), isEmpty);
    }
    expect(done, findsNothing, reason: 'nothing is left to do');
    expect(open, findsNothing);
  });

  group('the list itself:', () {
    Future<void> show(WidgetTester tester, List<KeptLeftovers> left) async {
      final w = StripeWorld();
      late StripeDevice phone;
      await tester.runAsync(() async {
        await w.addBand();
        phone = await w.device();
      });
      await start(tester, phone);
      unawaited(showStripeLeftovers(
          tester.element(find.byType(Scaffold).first), left,
          deleted: true));
      await settle(tester);
    }

    testWidgets('five songs of thirty, then all of them', (tester) async {
      await show(tester, [
        KeptLeftovers(
            'plink_tip',
            StripeLeftovers.listing(bandName: 'A', linkList: [
              const StripeLeftLink('plink_tip'),
              for (var i = 0; i < 30; i++)
                StripeLeftLink('plink_$i', song: 'No. $i'),
            ]),
            uid: null),
      ]);
      expect(find.textContaining('Request —'), findsNWidgets(5));
      expect(find.textContaining('tells live.tips'), findsNothing);
      await tap(tester, find.text('Show all (30)'));
      expect(find.textContaining('Request —', skipOffstage: false),
          findsNWidgets(30));
      expect(find.text('Show all (30)'), findsNothing);
    });

    testWidgets('only the reports, from a list that has no id: the right one of '
        'several', (tester) async {
      await show(tester, const [
        KeptLeftovers(
            'x',
            StripeLeftovers(
                bandName: 'A',
                webhook: 'https://tip.live.tips/stripe/webhook/conn_12345678'),
            uid: null),
      ]);
      expect(find.textContaining('QR codes'), findsNothing);
      expect(
          find.textContaining('delete only the one that ends in 12345678.'),
          findsOneWidget);
      expect(find.text('In Stripe: https://tip.live.tips/…12345678'),
          findsOneWidget);
    });

    testWidgets('two profiles have their names on top', (tester) async {
      await show(tester, const [
        KeptLeftovers('plink_1', StripeLeftovers(bandName: 'One', links: true),
            uid: null),
        KeptLeftovers('plink_2', StripeLeftovers(bandName: 'Two', links: true),
            uid: null),
      ]);
      expect(find.text('ONE'), findsOneWidget);
      expect(find.text('TWO'), findsOneWidget);
    });
  });
}
