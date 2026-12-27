import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/news.dart';
import 'package:live_tips/domain/news_entries.g.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/account/terms_notice_gate.dart';
import 'package:live_tips/features/news/news_gate.dart';
import 'package:live_tips/features/news/news_screen.dart';
import 'package:live_tips/features/news/news_widgets.dart';
import 'package:live_tips/features/onboarding/welcome_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/news.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/terms_notice.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// "What's new": complete in every language, shown once and at a moment that
/// interrupts nothing, to the artist it concerns. The entries here are made up;
/// the first group checks the ones the app ships.
const _uid = 'uid_test'; // FakeAuthService's default user

NewsEntry _entry(
  String id, {
  bool important = false,
  Set<NewsAudience> audience = const {},
  NewsAction? action,
}) =>
    NewsEntry(
      id: id,
      date: '2026-08-06',
      important: important,
      audience: audience,
      action: action,
      text: {
        'en': NewsText(
          title: '$id title',
          summary: important ? '$id summary' : null,
          button: action == null ? null : '$id button',
          body: ['$id body'],
        ),
      },
    );

final _plain = _entry('plain');
final _other = _entry('other');
final _big =
    _entry('big', important: true, action: NewsAction.songRequests);

class _Live extends LiveSessionController {
  @override
  LiveState? build() => null;

  // ignore: use_setters_to_change_properties
  void put(LiveState? next) => state = next;
}

final _session = LiveSession(
  id: 'ses_1',
  startedAt: DateTime(2026),
  currency: 'eur',
  goalMinor: 1000,
);

/// An artist's device from before the news existed: one profile, no account,
/// no marks.
Future<LocalStore> _artist({
  bool termsAccepted = true,
  Map<String, Object> accountValues = const {},
}) =>
    seededStore(
      bandName: 'Solo Act',
      termsAccepted: termsAccepted,
      newsRead: false,
      accountValues: {
        LocalStore.kRelayJarBase: jsonEncode(const RelayJar(
          jarId: 'jar_1',
          tipUrl: 'https://live.tips/t/jar_1',
          artistName: 'Solo Act',
          currency: 'eur',
          revolutUsername: 'solo',
          createdAtMs: 0,
        ).toJson()),
        ...accountValues,
      },
    );

/// The same with an account, and what its Firestore holds.
Future<(LocalStore, FakeFirebaseFirestore)> _account() async {
  final local = await _artist();
  await local.saveAccountsDirectory(AccountsDirectory.initial()
      .withAccount(
          const AppAccount(id: _uid, name: 'Casey', kind: AccountKind.google))
      .withActive(_uid));
  final db = FakeFirebaseFirestore();
  await db.doc('users/$_uid').set({
    'termsAcceptance': {'version': '2999-01-01'},
  });
  await db.doc('users/$_uid/bands/acc_a').set({'name': 'Foxes', 'createdAtMs': 1});
  return (local, db);
}

/// One start of the app. The previous one, if any, is gone with its memory.
Future<ProviderContainer> _start(
  WidgetTester tester,
  LocalStore local, {
  required List<NewsEntry> news,
  FakeFirebaseFirestore? db,
  String? apiKey,
  Size size = const Size(700, 1600),
  Future<TermsNoticeTarget?>? terms,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(local),
    secureStoreProvider.overrideWithValue(FakeSecureStore()),
    initialApiKeyProvider.overrideWithValue(apiKey),
    newsEntriesProvider.overrideWithValue(news),
    liveSessionProvider.overrideWith(() => _Live()),
    tipSourceFactoryProvider.overrideWithValue(
        ({required demo, required apiKey, required jar}) => NullTipSource()),
    relayChannelFactoryProvider.overrideWithValue(
        ({required demo, required jar, required secret}) => null),
    if (terms != null) termsNoticeProvider.overrideWith((ref) => terms),
    if (db != null) ...[
      firestoreProvider.overrideWithValue(db),
      authServiceProvider.overrideWithValue(FakeAuthService(
        user: const AuthUser(
            uid: _uid, kind: AccountKind.google, displayName: 'Casey'),
      )),
    ],
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
      container: container, child: const LiveTipsApp()));
  await tester.pumpAndSettle();
  return container;
}

final _dialog = find.byType(NewsDialog);
final _card = find.byType(UnreadNewsCard);

/// The dot on the Settings tab.
final _dot = find.byWidgetPredicate((w) =>
    w is LtUnreadDot &&
    w.unread &&
    w.child is Icon &&
    {Icons.settings_outlined, Icons.settings_rounded}
        .contains((w.child as Icon).icon));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) =>
    _tap(tester, find.text('Settings').last);

Future<void> _openList(WidgetTester tester) async {
  await _openSettings(tester);
  await _tap(tester, find.text("What's new"));
}

/// The app's own fonts: the test font is so wide that the side rail and a small
/// phone overflow where the real app does not.
Future<void> _loadFonts() async {
  for (final (family, files) in [
    ('Outfit', ['Outfit-500', 'Outfit-600', 'Outfit-700', 'Outfit-800']),
    ('Noto Sans', ['NotoSans-Regular', 'NotoSans-600', 'NotoSans-Bold']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(File('assets/fonts/$file.ttf')
          .readAsBytes()
          .then((bytes) => ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  group('the shipped list', () {
    Map<String, dynamic> json(String path) =>
        jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final source =
        jsonDecode(File('assets/news.json').readAsStringSync()) as List;
    final codes = [for (final l in kAppLocales) l.code];

    test('every entry is complete in every language', () {
      expect(kNews, isNotEmpty);
      for (final entry in kNews) {
        expect(entry.text.keys, unorderedEquals(codes), reason: entry.id);
        for (final MapEntry(key: code, value: text) in entry.text.entries) {
          final where = '${entry.id} in $code';
          expect(text.title.trim(), isNotEmpty, reason: where);
          expect(text.body, isNotEmpty, reason: where);
          expect(text.body.every((p) => p.trim().isNotEmpty), isTrue,
              reason: where);
          expect(text.summary?.trim().isNotEmpty ?? false, entry.important,
              reason: '$where: a summary, for important entries only');
          expect(text.button?.trim().isNotEmpty ?? false, entry.action != null,
              reason: '$where: a button text, if there is a button');
        }
      }
    });

    test('ids are unique, dates are days, the newest comes first', () {
      expect({for (final e in kNews) e.id}, hasLength(kNews.length));
      final dates = [for (final e in kNews) e.date];
      for (final date in dates) {
        expect(DateFormat('yyyy-MM-dd').format(DateTime.parse(date)), date);
      }
      expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
    });

    test('is what assets/news.json says: run tool/gen_news.py', () {
      expect([
        for (final e in kNews)
          {
            'id': e.id,
            'date': e.date,
            if (e.important) 'important': true,
            if (e.audience.isNotEmpty)
              'for': [for (final a in e.audience) a.name],
            if (e.action != null) 'opens': e.action!.name,
            'text': {
              for (final MapEntry(key: code, value: t) in e.text.entries)
                code: {
                  'title': t.title,
                  if (t.summary != null) 'summary': t.summary,
                  if (t.button != null) 'button': t.button,
                  'body': t.body,
                },
            },
          },
      ], source);
    });

    test('names rows and buttons as the app shows them in that language', () {
      final english = json('assets/i18n/en.json');
      for (final code in codes) {
        final names = {...english, ...json('assets/i18n/$code.json')};
        for (final entry in kNews) {
          final text = entry.text[code]!;
          for (final part in [text.title, ...text.body]) {
            final shown = resolveNewsNames(part, (key) {
              expect(names, contains(key), reason: '${entry.id} in $code');
              return names[key] as String;
            });
            expect(shown, isNot(contains('{')), reason: '${entry.id} in $code');
          }
        }
      }
    });

    test('the texts around it exist in every language', () {
      final keys = [
        for (final key in json('assets/i18n/en.json').keys)
          if (key.startsWith('news.')) key,
        'stage.got_it',
        'terms_notice.later',
      ];
      expect(keys, hasLength(9));
      for (final code in codes) {
        expect(json('assets/i18n/$code.json').keys, containsAll(keys),
            reason: code);
      }
    });

    test('the website writes a day like the language does', () async {
      await initializeDateFormatting();
      final day = DateTime(2026, 8, 6);
      for (final code in codes) {
        final site = json('../website/i18n/strings/$code.json');
        final months = (site['date_months'] as String).split(' ');
        expect(months, hasLength(12), reason: code);
        for (var m = 1; m <= 12; m++) {
          expect(DateFormat.yMMMMd(code).format(DateTime(2026, m, 6)),
              contains(months[m - 1]),
              reason: code);
        }
        if (code == 'en') continue; // The site writes 6 August, the app August 6.
        expect(
            (site['date_long'] as String)
                .replaceAll('{d}', '${day.day}')
                .replaceAll('{m}', months[7])
                .replaceAll('{y}', '${day.year}'),
            DateFormat.yMMMMd(code)
                .format(day)
                .replaceAll(RegExp('[\u00a0\u202f]'), ' '),
            reason: code);
      }
    });
  });

  group('who', () {
    testWidgets('an artist from before the feature sees all news once, in one '
        'view', (tester) async {
      final local = await _artist();
      await _start(tester, local, news: [_plain, _other]);
      expect(_dialog, findsOneWidget);
      expect(find.text('plain body'), findsOneWidget);
      expect(find.text('other body'), findsOneWidget);
      expect(find.text('Not now'), findsNothing);

      await _tap(tester, find.text('Got it'));
      expect(_dialog, findsNothing);
      expect(_dot, findsNothing);

      await _start(tester, local, news: [_plain, _other]);
      expect(_dialog, findsNothing);
    });

    testWidgets('a later update shows only what it brings', (tester) async {
      final local = await _artist();
      await local.saveNewsMarks({'plain': NewsMark.read});
      await _start(tester, local, news: [_other, _plain]);
      expect(find.text('other body'), findsOneWidget);
      expect(find.text('plain body'), findsNothing);
    });

    testWidgets('a new artist gets no past news, but finds it in the list',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final local = LocalStore(await SharedPreferences.getInstance());
      await acceptCurrentTerms(local);
      await _start(tester, local, news: [_big, _plain]);
      expect(find.byType(WelcomeScreen), findsOneWidget);

      // The profile is made, and the app starts again: now it has one.
      await local.saveAccountsRegistry(const AccountsRegistry(
        accounts: [BandAccount(id: 'acc_n', name: 'New', createdAtMs: 0)],
        activeId: 'acc_n',
      ));
      await local.saveTipJar('acc_n', TipJar.demo);
      await _start(tester, local,
          news: [_big, _plain], apiKey: 'rk_test_0123456789abcdef');
      expect(find.byType(AppShell), findsOneWidget);
      expect(_dialog, findsNothing);
      expect(_dot, findsNothing);
      expect(local.readNewsMarks().values, everyElement(NewsMark.skipped));

      // An update after that is news.
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(local),
        initialApiKeyProvider.overrideWithValue('rk_test_0123456789abcdef'),
        newsEntriesProvider.overrideWithValue([_other, _big, _plain]),
      ]);
      addTearDown(container.dispose);
      expect(container.read(dueNewsProvider), [_other]);
      expect(container.read(unreadImportantNewsProvider), isEmpty);
      expect(container.read(newsListProvider), [_other, _big, _plain]);
    });

    testWidgets('wiping the device makes the next artist a new one',
        (tester) async {
      final local = await _artist();
      final container = await _start(tester, local, news: [_plain]);
      await _tap(tester, find.text('Got it'));
      await container.read(deviceKindProvider.notifier).wipeDevice();
      await tester.pumpAndSettle();
      expect(container.read(newsMarksProvider), {'plain': NewsMark.skipped});
      expect(local.readNewsMarks(), {'plain': NewsMark.skipped});
    });

    testWidgets('an entry that does not concern the artist stays away, '
        'everywhere', (tester) async {
      final forStripe =
          _entry('stripe', important: true, audience: {NewsAudience.stripe});
      final forAccount = _entry('account', audience: {NewsAudience.account});
      await _start(tester, await _artist(),
          news: [forStripe, forAccount, _plain]);
      expect(find.text('plain body'), findsOneWidget);
      expect(find.textContaining('stripe'), findsNothing);
      expect(find.textContaining('account body'), findsNothing);
      await _tap(tester, find.text('Got it'));
      expect(_dot, findsNothing);
      await _openList(tester);
      expect(find.text('plain body'), findsOneWidget);
      expect(find.text('stripe title'), findsNothing);
      expect(find.text('account title'), findsNothing);
    });

    testWidgets('an entry for Stripe reaches the artist who has it',
        (tester) async {
      final both = _entry('both',
          audience: {NewsAudience.stripe, NewsAudience.account});
      final local = await _artist();
      await local.saveTipJar(kTestAccountId, TipJar.demo);
      await _start(tester, local,
          news: [_entry('stripe', audience: {NewsAudience.stripe}), both],
          apiKey: 'rk_test_0123456789abcdef');
      expect(find.text('stripe body'), findsOneWidget);
      expect(find.text('both body'), findsNothing,
          reason: 'it asks for an account too');
    });

    testWidgets('an entry for accounts reaches a signed-in artist',
        (tester) async {
      final (local, db) = await _account();
      await _start(tester, local,
          db: db, news: [_entry('account', audience: {NewsAudience.account})]);
      expect(find.text('account body'), findsOneWidget);
    });

    testWidgets('an entry the artist has read stays listed when it no longer '
        'concerns them, without its button', (tester) async {
      final entry = _entry('stripe',
          important: true,
          audience: {NewsAudience.stripe},
          action: NewsAction.songRequests);
      final local = await _artist();
      await local.saveNewsMarks({'stripe': NewsMark.read});
      await _start(tester, local, news: [entry]);
      await _openList(tester);
      await _tap(tester, find.text('stripe title'));
      expect(find.text('stripe body'), findsOneWidget);
      expect(find.text('stripe button'), findsNothing);
    });

    test('a shared device and the demo: no dialog, no dot', () async {
      ProviderContainer container(LocalStore local) {
        final c = ProviderContainer(overrides: [
          localStoreProvider.overrideWithValue(local),
          initialApiKeyProvider.overrideWithValue(null),
          newsEntriesProvider.overrideWithValue([_big, _plain]),
        ]);
        addTearDown(c.dispose);
        return c;
      }

      void silent(ProviderContainer c) {
        expect(c.read(dueNewsProvider), isEmpty);
        expect(c.read(unreadImportantNewsProvider), isEmpty);
        expect(c.read(newsListProvider), [_big, _plain]);
      }

      final own = container(await _artist());
      expect(own.read(dueNewsProvider), [_big, _plain]);
      own.read(appStateProvider.notifier).enterDemo();
      silent(own);

      for (final kind in [DeviceKind.venue, DeviceKind.demo]) {
        final local = await _artist();
        await local.saveDeviceKind(kind);
        silent(container(local));
      }
    });
  });

  group('when', () {
    testWidgets('waits for the end of a running set', (tester) async {
      final local = await _artist();
      final container = await _start(tester, local, news: [_plain]);
      expect(_dialog, findsOneWidget);
      final live = container.read(liveSessionProvider.notifier) as _Live;

      // A set that starts under the dialog takes it down; nothing is read.
      live.put(LiveState(session: _session, health: PollHealth.ok));
      await tester.pumpAndSettle();
      expect(_dialog, findsNothing);
      expect(local.readNewsMarks(), isEmpty);

      live.put(null);
      await tester.pumpAndSettle();
      expect(_dialog, findsOneWidget);
    });

    testWidgets('waits while a set is left unfinished on this device',
        (tester) async {
      final local = await _artist(accountValues: {
        LocalStore.kActiveSessionBase: jsonEncode(_session.toJson()),
      });
      final container = await _start(tester, local, news: [_plain]);
      expect(container.read(storedSessionProvider), isNotNull);
      expect(_dialog, findsNothing);
      expect(local.readNewsMarks(), isEmpty);

      await local.clearActiveSession(kTestAccountId);
      container.read(storedSessionProvider.notifier).refresh();
      await tester.pumpAndSettle();
      expect(_dialog, findsOneWidget);
    });

    testWidgets('waits while the account plays on another device',
        (tester) async {
      final (local, db) = await _account();
      final session = {
        'active': true,
        'bandId': 'acc_a',
        'sessionId': 'ses_1',
        'leaderDeviceId': 'device_a',
        'leaderLeaseUntilMs':
            DateTime.now().add(const Duration(minutes: 1)).millisecondsSinceEpoch,
      };
      await db.doc('users/$_uid/live/current').set(session);
      await _start(tester, local, db: db, news: [_plain]);
      expect(find.byType(AppShell), findsOneWidget);
      expect(_dialog, findsNothing);

      await db.doc('users/$_uid/live/current').set({...session, 'active': false});
      await tester.pumpAndSettle();
      expect(_dialog, findsOneWidget);
    });

    testWidgets('a set that crashed on another device does not hold it back',
        (tester) async {
      final (local, db) = await _account();
      // Nobody cleared the flag; only the lease ran out.
      await db.doc('users/$_uid/live/current').set({
        'active': true,
        'bandId': 'acc_a',
        'sessionId': 'ses_1',
        'leaderDeviceId': 'device_a',
        'leaderLeaseUntilMs':
            DateTime.now().subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
      });
      final container = await _start(tester, local, db: db, news: [_plain]);
      expect(container.read(activeSessionProvider).value?.active, isTrue);
      expect(_dialog, findsOneWidget);
    });

    testWidgets('never on top of another screen', (tester) async {
      final container = await _start(tester, await _artist(), news: [_plain]);
      final live = container.read(liveSessionProvider.notifier) as _Live;
      live.put(LiveState(session: _session, health: PollHealth.ok));
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(navigator.push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('a step')))));
      await tester.pumpAndSettle();
      live.put(null);
      await tester.pumpAndSettle();
      expect(_dialog, findsNothing);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(_dialog, findsOneWidget);
    });

    testWidgets('a due terms notice goes first, the news waits for the next '
        'start', (tester) async {
      final local = await _artist(termsAccepted: false);
      await _start(tester, local, news: [_plain]);
      expect(find.byType(TermsNoticeDialog), findsOneWidget);
      expect(_dialog, findsNothing);
      await _tap(tester, find.text('Accept'));
      expect(find.byType(TermsNoticeDialog), findsNothing);
      expect(_dialog, findsNothing);

      await _start(tester, local, news: [_plain]);
      expect(find.byType(TermsNoticeDialog), findsNothing);
      expect(_dialog, findsOneWidget);
    });

    testWidgets('waits until it is known whether a terms notice is due',
        (tester) async {
      final answer = Completer<TermsNoticeTarget?>();
      await _start(tester, await _artist(),
          news: [_plain], terms: answer.future);
      expect(_dialog, findsNothing);
      answer.complete(null);
      await tester.pumpAndSettle();
      expect(_dialog, findsOneWidget);
    });

    testWidgets('leaving the account takes its news down unread',
        (tester) async {
      final (local, db) = await _account();
      final container = await _start(tester, local,
          db: db, news: [_entry('account', audience: {NewsAudience.account})]);
      expect(_dialog, findsOneWidget);
      await container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
      await tester.pumpAndSettle();
      expect(_dialog, findsNothing);
      expect(local.readNewsMarks(), isEmpty);
    });
  });

  group('important news', () {
    testWidgets('comes first; "Not now" reads the rest and leaves it unread',
        (tester) async {
      final local = await _artist();
      await _start(tester, local, news: [_plain, _big]);
      expect(find.text('big summary'), findsOneWidget);
      expect(find.text('big body'), findsNothing);
      expect(find.text('Got it'), findsNothing);
      expect(tester.getTopLeft(find.text('big title')).dy,
          lessThan(tester.getTopLeft(find.text('plain title')).dy));

      await _tap(tester, find.text('Not now'));
      expect(local.readNewsMarks(),
          {'plain': NewsMark.read, 'big': NewsMark.shown});
      expect(_dot, findsOneWidget);

      // The next start does not ask again, and still remembers.
      await _start(tester, local, news: [_plain, _big]);
      expect(_dialog, findsNothing);
      expect(_dot, findsOneWidget);

      // The list alone does not read it.
      await _openSettings(tester);
      expect(_card, findsOneWidget);
      await _tap(tester, find.text("What's new"));
      expect(find.byKey(const ValueKey('unread-news-big')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(_card, findsOneWidget);

      // Its page does.
      await _tap(tester, find.text('Read more'));
      expect(find.byType(NewsEntryScreen), findsOneWidget);
      expect(find.text('big body'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      expect(_dot, findsNothing);
      expect(local.readNewsMarks()['big'], NewsMark.read);
    });

    for (final (name, close) in [
      ('the X', (WidgetTester t) => t.tap(find.byIcon(Icons.close_rounded))),
      ('a tap outside', (WidgetTester t) => t.tapAt(const Offset(5, 5))),
      ('back', (WidgetTester t) => t.binding.handlePopRoute()),
    ]) {
      testWidgets('$name does the same as "Not now"', (tester) async {
        final local = await _artist();
        await _start(tester, local, news: [_big, _plain]);
        await close(tester);
        await tester.pumpAndSettle();
        expect(_dialog, findsNothing);
        expect(local.readNewsMarks(),
            {'plain': NewsMark.read, 'big': NewsMark.shown});
      });
    }

    testWidgets('"Read more" opens its page and reads it; the button leads on',
        (tester) async {
      final local = await _artist();
      final second = _entry('second', important: true);
      await _start(tester, local, news: [_big, second, _plain]);
      await _tap(tester, find.text('Read more').first);
      expect(_dialog, findsNothing);
      expect(find.text('big body'), findsOneWidget);
      expect(local.readNewsMarks(), {
        'big': NewsMark.read,
        'second': NewsMark.shown,
        'plain': NewsMark.read,
      });
      await _tap(tester, find.text('big button'));
      expect(find.byType(SongRequestsScreen), findsOneWidget);
    });

    testWidgets('carries its dot on the side rail too', (tester) async {
      final local = await _artist();
      await local.saveNewsMarks({'big': NewsMark.shown});
      await _start(tester, local, news: [_big], size: const Size(1200, 900));
      expect(_dot, findsOneWidget);
    });
  });

  testWidgets('a screen reader meets each entry on its own, and hears which '
      'one is unread', (tester) async {
    final handle = tester.ensureSemantics();
    await _start(tester, await _artist(), news: [_big, _plain, _other]);
    await _tap(tester, find.text('Not now'));
    await _openList(tester);

    SemanticsNode node(String title) =>
        tester.getSemantics(find.textContaining('$title title'));
    expect({node('big').id, node('plain').id, node('other').id}, hasLength(3));
    expect(node('plain').label, 'plain title\nplain body\nAugust 6, 2026');
    expect(node('plain'), isNot(isSemantics(hasTapAction: true)));
    expect(node('big').label, stringContainsInOrder(['Important', 'big title']));
    expect(node('big').label, contains('Unread'));
    expect(node('big').label, isNot(contains('plain')));
    expect(node('big'), isSemantics(hasTapAction: true));

    await _tap(tester, find.textContaining('big title'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(node('big').label, isNot(contains('Unread')));
    handle.dispose();
  });

  testWidgets('without any entry the list says so', (tester) async {
    await _start(tester, await _artist(), news: const []);
    expect(_dialog, findsNothing);
    await _openList(tester);
    expect(find.text('No news yet'), findsOneWidget);
  });

  testWidgets('long German fits a small phone', (tester) async {
    final local = await _artist();
    await local.saveSettings(local.readSettings().copyWith(localeCode: 'de'));
    // An asset over 50 KB is decoded in an isolate, which the fake clock of a
    // widget test does not wait for: load it before, hand it over after.
    await tester.runAsync(() => AppLocalizations.load(const Locale('de')));
    await _start(tester, local, news: kNews, size: const Size(360, 640));
    await tester.runAsync(() async {});
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Neuigkeiten'), findsOneWidget);
    expect(find.text('Verstanden').hitTestable(), findsOneWidget);
    expect(find.textContaining('„Bühnen-Look“'), findsWidgets);

    // Only the text moves: the title stays, and nothing runs under the X.
    final title = tester.getRect(find.text('Neuigkeiten'));
    final scroll = find.descendant(
        of: _dialog, matching: find.byType(SingleChildScrollView));
    await tester.drag(scroll, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Neuigkeiten')), title);
    expect(find.text('Neuigkeiten').hitTestable(), findsOneWidget);
    expect(tester.getRect(scroll).top,
        greaterThanOrEqualTo(tester.getRect(find.byIcon(Icons.close_rounded)).bottom));
  });
}
