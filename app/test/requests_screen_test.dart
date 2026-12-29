import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/tip_channel.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/requests/requests_screen.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/live_session_controller.dart';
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
    await container.read(appStateProvider.notifier).updateBand(app.band
        .copyWith(
            songRequests: const SongRequestSettings(enabled: true, songs: [
      SongEntry(id: 'sng_1', title: 'Wonderwall', artist: 'Oasis'),
    ])));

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

  testWidgets('long texts of a request take more lines on a phone of 320',
      (tester) async {
    const song = 'Midnight Train to Budapest and Back Again';
    const fan = 'Anna from the front row';
    const wish = 'Please play this one for my sister, it is her birthday!';
    for (final verified in [false, true]) {
      for (final width in [320.0, 360.0]) {
        await tester.pumpWidget(const SizedBox());
        await tester.binding.setSurfaceSize(Size(width, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await pumpRequests(tester, texts: texts['en']);
        await container
            .read(liveSessionProvider.notifier)
            .start(goalMinor: 10000);
        events.onTips([
          request('r', 1200000,
              currency: 'huf',
              songTitle: song,
              verified: verified,
              name: fan,
              message: wish),
        ]);
        await tester.pump();
        await tester.tap(find.text(song));
        await tester.pump();
        for (final text in [song, fan, wish]) {
          final box = tester.renderObject<RenderParagraph>(find.descendant(
              of: find.text(text), matching: find.byType(RichText)));
          expect(box.maxLines, width == 320 ? null : 1,
              reason: '$width $text, as before from 360 on');
          expect(box.didExceedMaxLines && width == 320, isFalse);
        }
      }
    }
  });

  for (final language in ['en', 'de', 'fi']) {
    for (final (currency, amount) in [('eur', 1500), ('huf', 1200000)]) {
      testWidgets('all of a request can be read on a phone of 320: '
          '$language, $currency', (tester) async {
        for (final width in [320.0, 360.0]) {
          await tester.pumpWidget(const SizedBox());
          await tester.binding.setSurfaceSize(Size(width, 900));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await pumpRequests(tester, texts: texts[language]);
          await container
              .read(liveSessionProvider.notifier)
              .start(goalMinor: 10000);
          events.onTips([
            request('r', amount,
                currency: currency,
                method: TipMethod.revolut,
                verified: false,
                name: 'Maya',
                message: 'For Anna'),
          ]);
          await tester.pump();
          await tester.tap(find.text('Wonderwall'));
          await tester.pump();

          final screen = Offset.zero & Size(width, 900);
          for (final text in [
            if (width == 320) ...['Wonderwall', 'Maya', 'For Anna', 'Revolut'],
          ]) {
            final box = tester.renderObject<RenderParagraph>(find.descendant(
                of: find.text(text), matching: find.byType(RichText)));
            expect(box.didExceedMaxLines, isFalse, reason: '$width $text');
            expect(box.size.height, lessThan(26), reason: '$width $text');
            expect(box.size.width, greaterThan(20), reason: '$width $text');
          }
          expect(screen.contains(tester.getBottomRight(find.byType(Switch))),
              isTrue);
          final button = tester.getRect(find.byType(TextButton).first);
          final message = tester.getRect(find.text('For Anna'));
          expect(button.top >= message.bottom, width == 320,
              reason: 'as before from 360 on');
        }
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
}
