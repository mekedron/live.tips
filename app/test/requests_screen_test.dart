import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/tip_channel.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/first_start/qr_ready_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/requests/requests_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';

import 'helpers.dart';

/// A transport-less coordinator: the tests below hand tips straight to the
/// controller through the captured [SessionEvents] — exactly what a real
/// feed does, minus the timers a widget test must not leave pending.
/// publishesRequests is false, so the (irrelevant here) fan-page publisher
/// stays silent and schedules nothing.
class _FakeCoordinator implements SessionCoordinator {
  @override
  RelayHealth? get relayHealthSeed => null;

  @override
  bool get replaysTips => false;

  @override
  Future<void> start(LiveSession session,
      {String? resumeCursor,
      SessionStartMode mode = SessionStartMode.fresh}) async {}

  @override
  void onTipsIngested(LiveSession session, List<Tip> fresh) {}

  @override
  void onGoalEdited(LiveSession session) {}

  @override
  void matchCapacity(SizeInSet sizeFor) {}
  @override
  void onCapacityEdited(LiveSession session) {}

  @override
  void onRequestsEdited(LiveSession session) {}

  @override
  void onTipVerified(LiveSession session, Tip tip) {}

  @override
  bool get publishesRequests => false;

  @override
  bool get passesOnTips => false;

  @override
  Future<bool> get endReached async => true;

  @override
  bool get serverComputesRequestTotals => false;

  @override
  Future<void> stop(LiveSession session, {bool durable = false}) async {}

  @override
  void reconnectNow() {}

  @override
  Future<void> dispose() async {}
}

Tip request(String id, int amount,
        {String songId = 'sng_1',
        String songTitle = 'Wonderwall',
        String currency = 'usd',
        TipMethod method = TipMethod.stripe,
        bool verified = true,
        String? name,
        String? message}) =>
    Tip(
      id: id,
      amountMinor: amount,
      currency: currency,
      method: method,
      message: message,
      createdAt: DateTime(2026, 7, 3, 21),
      livemode: false,
      verified: verified,
      songId: songId,
      songTitle: songTitle,
      name: name,
    );

class _Loaded extends LocalizationsDelegate<AppLocalizations> {
  const _Loaded(this.texts);

  final AppLocalizations texts;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(texts);

  @override
  bool shouldReload(_Loaded old) => old.texts != texts;
}

void main() {
  late ProviderContainer container;
  late SessionEvents events;

  Future<void> pumpRequests(WidgetTester tester,
      {ActiveSessionInfo? activeInfo, AppLocalizations? texts}) async {
    final store = await seededStore();
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      sessionCoordinatorFactoryProvider.overrideWithValue((e) {
        events = e;
        return _FakeCoordinator();
      }),
      // The account's live/current doc, as the Join banner would see it —
      // a session running on another device that this one hasn't joined.
      if (activeInfo != null)
        activeSessionProvider.overrideWith((ref) => Stream.value(activeInfo)),
    ]);
    addTearDown(container.dispose);
    container.read(appStateProvider.notifier).enterDemo();
    // The feature on, with a library entry so the card can name the artist.
    final app = container.read(appStateProvider);
    await container.read(appStateProvider.notifier).saveSongRequests(
        container.read(accountDataRepositoryProvider),
        app.storageId,
        const SongRequestSettings(enabled: true, songs: [
          SongEntry(id: 'sng_1', title: 'Wonderwall', artist: 'Oasis'),
        ]));

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: [
          if (texts != null) _Loaded(texts),
          ...kTestL10nDelegates,
        ],
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const Scaffold(body: RequestsScreen()),
      ),
    ));
    await tester.pump();
  }

  final texts = <String, AppLocalizations>{};
  setUpAll(() async {
    await loadAppFonts();
    for (final language in ['en', 'de', 'fi']) {
      texts[language] = await AppLocalizations.load(Locale(language));
    }
  });

  // Upright, sideways, and from 600 on tablets.
  const screens = [
    Size(320, 693),
    Size(360, 740),
    Size(390, 844),
    Size(430, 932),
    Size(844, 390),
    Size(600, 960),
    Size(744, 1133),
  ];
  for (final language in ['en', 'de', 'fi']) {
    for (final (currency, amount) in [('eur', 1500), ('huf', 12000000)]) {
      testWidgets('all of a request can be read on every phone: '
          '$language, $currency', (tester) async {
        const song = 'Midnight Train to Budapest and Back Again';
        const fan = 'Maximiliane von Hohenstein-Rautenberg';
        const wish = 'Please play this one for my sister, it is her birthday '
            'tonight and she loves you!';
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final cut = <String>[];
        for (final screen in screens) {
          await tester.pumpWidget(const SizedBox());
          tester.view.physicalSize = screen;
          await pumpRequests(tester, texts: texts[language]);
          await container
              .read(liveSessionProvider.notifier)
              .start(goalMinor: 10000);
          for (final verified in [false, true]) {
            events.onTips([
              request('$verified', amount,
                  songId: 'sng_$verified',
                  currency: currency,
                  songTitle: '$song $verified',
                  method: TipMethod.revolut,
                  verified: verified,
                  name: '$fan $verified',
                  message: '$wish $verified'),
            ]);
          }
          await tester.pump();
          for (final verified in [false, true]) {
            await tester.ensureVisible(find.text('$song $verified'));
            await tester.pump();
            await tester.tap(find.text('$song $verified'));
            await tester.pump();
          }

          final phone = screen.shortestSide < 600;
          for (final verified in [false, true]) {
            for (final text in [song, fan, wish]) {
              final box = tester.renderObject<RenderParagraph>(find.descendant(
                  of: find.text('$text $verified'),
                  matching: find.byType(RichText)));
              if (box.didExceedMaxLines) cut.add('$screen $text $verified');
              expect(box.maxLines, phone ? null : 1, reason: '$screen $text');
            }
          }
          for (final badge in find.text('Revolut').evaluate()) {
            if (badge.size!.height > 26) cut.add('$screen Revolut');
          }
          expect(tester.getRect(find.byType(Switch)).right,
              lessThanOrEqualTo(screen.width));
          final button = tester.getRect(
              find.text(texts[language]!.t('requests.mark_verified')));
          expect(
              button.top >= tester.getRect(find.text('$wish false')).bottom,
              phone,
              reason: '$screen: tablets keep the button next to the tip');
          expect(tester.takeException(), isNull, reason: '$screen');
        }
        expect(cut.where((c) => !c.contains('(600') && !c.contains('(744')),
            isEmpty);
      });
    }
  }

  testWidgets('no live session → the explain-yourself empty state',
      (tester) async {
    await pumpRequests(tester);

    expect(find.text('No set right now'), findsOneWidget);
    expect(find.textContaining('appear here during a set'), findsOneWidget);
    expect(find.byType(Switch), findsNothing,
        reason: 'nothing to pause without a session');
  });

  testWidgets(
      'account live on ANOTHER device → inline Join, never the "no live set" '
      'lie — and joining fills the tab in place', (tester) async {
    // The owner's device B: the session runs elsewhere, this device never
    // tapped the banner. The tab must say so and offer the way in — a blank
    // 'No set right now' while the account IS live is fiction.
    final info = ActiveSessionInfo(
      active: true,
      bandId: kTestAccountId,
      sessionId: 'ses_remote',
      startedAtMs: DateTime.now().millisecondsSinceEpoch,
      currency: 'usd',
      goalMinor: 10000,
      capacityMinor: 10000,
      goalUpdatedAtMs: 0,
      leaderDeviceId: 'dev_a',
      leaderLeaseUntilMs:
          DateTime.now().millisecondsSinceEpoch + 45000,
    );
    await pumpRequests(tester, activeInfo: info);

    expect(find.text('No set right now'), findsNothing,
        reason: 'the account IS live — saying otherwise is a lie');
    expect(find.text('Join the set'), findsOneWidget);

    await tester.tap(find.text('Join the set'));
    await tester.pump();
    await tester.pump();

    // Joined as a follower: the session exists here now, and the tab shows
    // the session surface (paused, until the doc listener says otherwise).
    expect(container.read(liveSessionProvider), isNotNull);
    expect(container.read(liveSessionProvider)!.session.id, 'ses_remote');
    expect(find.text('Join the set'), findsNothing);
  });

  testWidgets('live with requests off → paused state, and Resume reopens',
      (tester) async {
    await pumpRequests(tester);
    await container
        .read(liveSessionProvider.notifier)
        .start(goalMinor: 10000, requestsOpen: false);
    await tester.pump();

    expect(find.text('Requests are paused'), findsOneWidget);
    await tester.tap(find.text('Resume requests'));
    await tester.pump();

    expect(find.text('Requests are paused'), findsNothing);
    expect(container.read(liveSessionProvider)!.session.requestsOpen, isTrue);
    expect(find.text('No requests yet'), findsOneWidget,
        reason: 'open with an empty queue is the waiting state');
  });

  testWidgets('open session ranks the queue and the header switch pauses it',
      (tester) async {
    await pumpRequests(tester);
    await container.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    events.onTips([
      request('a', 500),
      request('b', 300, name: 'Maya'),
      request('c', 700, songId: 'sng_2', songTitle: 'Hey Jude'),
    ]);
    await tester.pump();

    // Wonderwall ($8, 2 requests) outranks Hey Jude ($7, 1 request).
    expect(
      tester.getTopLeft(find.text('Wonderwall')).dy <
          tester.getTopLeft(find.text('Hey Jude')).dy,
      isTrue,
    );
    expect(find.text(r'$8'), findsOneWidget);
    expect(find.text(r'$7'), findsOneWidget);
    expect(find.textContaining('Oasis'), findsOneWidget,
        reason: 'the artist line comes from the library');
    expect(find.textContaining('2 requests'), findsOneWidget);
    expect(find.textContaining('1 request'), findsWidgets);

    // The header switch is the same pause lever as the paused state's.
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('Requests are paused'), findsOneWidget);
    expect(
        container.read(liveSessionProvider)!.session.requestsOpen, isFalse);
  });

  testWidgets('expanding shows the tips; Mark verified flips the relay tip',
      (tester) async {
    await pumpRequests(tester);
    await container.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    events.onTips([
      request('relay_1', 500, verified: false, name: 'Maya'),
      request('b', 300),
    ]);
    await tester.pump();

    expect(find.text('1 to check'), findsOneWidget);
    expect(find.text('Money arrived'), findsNothing,
        reason: 'per-tip actions live behind the expand');

    await tester.tap(find.text('Wonderwall'));
    await tester.pump();
    expect(find.text('Maya'), findsOneWidget);
    expect(find.text('Money arrived'), findsOneWidget);

    await tester.tap(find.text('Money arrived'));
    await tester.pump();

    final session = container.read(liveSessionProvider)!.session;
    expect(
        session.tips.firstWhere((t) => t.id == 'relay_1').verified, isTrue);
    expect(find.text('Money arrived'), findsNothing);
    expect(find.text('1 to check'), findsNothing);
  });

  testWidgets('Played sinks the card below the queue; Restore lifts it back',
      (tester) async {
    await pumpRequests(tester);
    await container.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    events.onTips([
      request('a', 900),
      request('c', 200, songId: 'sng_2', songTitle: 'Hey Jude'),
    ]);
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('Wonderwall')).dy <
          tester.getTopLeft(find.text('Hey Jude')).dy,
      isTrue,
      reason: 'the bigger total starts on top',
    );

    await tester.tap(find.text('Wonderwall'));
    await tester.pump();
    await tester.tap(find.text('Played'));
    await tester.pump();

    expect(container.read(liveSessionProvider)!.session.songStatuses,
        {'sng_1': LiveSession.statusPlayed});
    expect(
      tester.getTopLeft(find.text('Wonderwall')).dy >
          tester.getTopLeft(find.text('Hey Jude')).dy,
      isTrue,
      reason: 'played sinks below every active entry',
    );
    expect(find.text('Played'), findsWidgets); // the sunk card's chip

    // The way back: the expanded sunk card offers Restore.
    await tester.tap(find.text('Restore'));
    await tester.pump();
    expect(
        container.read(liveSessionProvider)!.session.songStatuses, isEmpty);
    expect(
      tester.getTopLeft(find.text('Wonderwall')).dy <
          tester.getTopLeft(find.text('Hey Jude')).dy,
      isTrue,
    );
  });

  group('the tab', () {
    /// The app of a band with cards, and with Revolut when [page].
    Future<void> open(WidgetTester tester,
        {required bool page, NewFlow flow = NewFlow.everyone}) async {
      final store = await seededStore(accountValues: {
        LocalStore.kTipJarBase: jsonEncode(const TipJar(
          productId: 'prod_1',
          priceId: 'price_1',
          paymentLinkId: 'plink_1',
          url: 'https://buy.stripe.com/test_tippage',
          currency: 'eur',
          displayName: 'The Midnight Foxes',
          livemode: false,
        ).toJson()),
        if (page)
          LocalStore.kRelayJarBase: jsonEncode(const RelayJar(
            jarId: 'jar_1',
            tipUrl: 'https://tip.live.tips/t/jar_1',
            artistName: 'The Midnight Foxes',
            currency: 'eur',
            revolutUsername: 'foxy',
            createdAtMs: 1,
          ).toJson()),
      });
      await store.saveBandSettings(
          kTestAccountId,
          const BandSettings(
              songRequests: SongRequestSettings(
                  enabled: true,
                  currency: 'eur',
                  methods: ['revolut', 'stripe'],
                  songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')])));
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        relayClientProvider
            .overrideWithValue(fakeRelayClient(FakeCallables({}))),
        if (page) initialRelaySecretProvider.overrideWithValue('sec'),
        initialApiKeyProvider.overrideWithValue('rk_${'test'}_0123456789abcd'),
        newFlowReleaseProvider.overrideWithValue(flow),
        stageCapabilityProvider.overrideWithValue(false),
        sessionCoordinatorFactoryProvider.overrideWithValue((e) {
          events = e;
          return _FakeCoordinator();
        }),
      ]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          locale: const Locale('en'),
          theme: buildLightTheme(),
          home: const AppShell(),
        ),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> removeRevolut(WidgetTester tester) async {
      await container.read(appStateProvider.notifier).clearRelayJar(
          container.read(accountDataRepositoryProvider), kTestAccountId);
      await tester.pumpAndSettle();
      expect(container.read(appStateProvider).relayJar, isNull);
    }

    final live = liveSessionProvider;
    final tab = find.text('Requests');

    for (final paused in [false, true]) {
      testWidgets(
          'stays when Revolut goes in a set${paused ? ' that is paused' : ''}',
          (tester) async {
        await open(tester, page: true);
        await container.read(live.notifier).start(goalMinor: 10000);
        events.onTips([request('1', 500, currency: 'eur')]);
        if (paused) container.read(live.notifier).setRequestsOpen(false);
        await tester.pumpAndSettle();
        await removeRevolut(tester);
        expect(tab, findsOneWidget);
        if (!paused) {
          await tester.tap(tab);
          await tester.pumpAndSettle();
          expect(find.text('Wonderwall'), findsOneWidget);
        }

        await container.read(live.notifier).stop();
        await tester.pumpAndSettle();
        expect(tab, findsNothing);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('stays with a paid song when song requests are switched off',
        (tester) async {
      await open(tester, page: true);
      await container.read(live.notifier).start(goalMinor: 10000);
      events.onTips([request('1', 500, currency: 'eur')]);
      container.read(live.notifier).setRequestsOpen(false);
      await container.read(appStateProvider.notifier).saveSongRequests(
          container.read(accountDataRepositoryProvider),
          kTestAccountId,
          container
              .read(appStateProvider)
              .band
              .songRequests
              .copyWith(enabled: false));
      await tester.pumpAndSettle();
      expect(container.read(appStateProvider).takesSongRequests, isFalse);
      expect(tab, findsOneWidget);

      await container.read(live.notifier).stop();
      await tester.pumpAndSettle();
      expect(tab, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('goes with Revolut when no set is running', (tester) async {
      await open(tester, page: true);
      expect(tab, findsOneWidget);
      await removeRevolut(tester);
      expect(tab, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('does not come with a set from Home with only Stripe',
        (tester) async {
      await open(tester, page: false);
      expect(tab, findsNothing);
      await tester.tap(find.text('Go live'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(container.read(live)!.session.requestsOpen, isFalse);
      Navigator.of(tester.element(find.byType(AppShell, skipOffstage: false)))
          .popUntil((route) => route.isFirst);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tab, findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    for (final page in [true, false]) {
      testWidgets(
          'a set from the new QR code takes songs '
          '${page ? 'with a page for them' : 'not with only Stripe'}',
          (tester) async {
        await open(tester, page: page);
        unawaited(Navigator.of(tester.element(find.byType(AppShell))).push(
            MaterialPageRoute<void>(builder: (_) => const QrReadyScreen())));
        await tester.pumpAndSettle();
        final button = find.descendant(
            of: find.byType(QrReadyScreen), matching: find.text('Go live'));
        await tester.ensureVisible(button);
        await tester.tap(button);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(container.read(live)!.session.requestsOpen, page);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });
    }

    testWidgets('is there for artists of today, as before', (tester) async {
      await open(tester, page: false, flow: NewFlow.off);
      expect(tab, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
