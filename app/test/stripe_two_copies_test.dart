import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_requests.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/profile_save.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/profile_save.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/seen_ping.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

String _t(String key) => kEnStrings[key]!;

FirebaseException _refusal(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

StripeSongLink _priced(String link, int priceMinor, String currency) =>
    StripeSongLink(
        productId: 'prod_s',
        priceId: 'price_s',
        paymentLinkId: link,
        url: 'https://buy.stripe.com/$link',
        priceMinor: priceMinor,
        title: 'Song',
        currency: currency);

/// A cloud that takes no profile and answers with [code].
class _Refuses extends Fake implements FirebaseFirestore {
  _Refuses(this.code);

  final String code;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _RefusesIn(code);
}

// ignore: subtype_of_sealed_class
class _RefusesIn extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _RefusesIn(this.code);

  final String code;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _RefusesAt(code);
}

// ignore: subtype_of_sealed_class
class _RefusesAt extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _RefusesAt(this.code);

  final String code;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _RefusesIn(code);

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
          [GetOptions? options]) async =>
      throw _refusal(code);

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async =>
      throw _refusal(code);
}

/// The move of a profile into an account was cut off, so this device has the
/// band twice, and both copies use the same links at Stripe and the same
/// live.tips page. What is done in one copy must not leave the other one with a
/// QR code that does not work.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const band = StripeWorld.band;
  const uid = StripeWorld.uid;
  final key = fakeKey('aaaa');
  final other = fakeKey('bbbb');
  final cleanUp = find.text('Clean up in Stripe');

  const page = RelayJar(
      jarId: 'jar_1',
      tipUrl: 'https://tip.live.tips/t/jar_1',
      artistName: 'Neon Foxes',
      currency: 'eur',
      revolutUsername: 'foxes',
      createdAtMs: 1);

  late StripeWorld w;
  late StripeDevice phone;

  /// The tip link and the song link both copies have, and the tip pages that
  /// are still there. [shown] is the tip link on the page, which is [fans].
  late String tip;
  late String song;
  late Set<String> pages;
  late FakeTipPage fans;
  late FakeCallables relay;
  String? shown() => fans.card?.split('/').last;

  LocalStoreRepository without() =>
      LocalStoreRepository(phone.local, () => phone.secure);
  AppStateNotifier notifier() =>
      phone.container.read(appStateProvider.notifier);
  AccountDataRepository open() =>
      phone.container.read(accountDataRepositoryProvider);
  bool on(String link) => w.stripe.links[link]!['active'] as bool;

  SongRequestSettings songs(String link) => SongRequestSettings(
          enabled: true,
          defaultPriceMinor: 500,
          currency: 'eur',
          methods: const ['stripe'],
          songs: [
            SongEntry(
              id: 'sng_1',
              title: 'Wonderwall',
              stripe: StripeSongLink(
                productId: 'prod_s',
                priceId: 'price_s',
                paymentLinkId: link,
                url: 'https://buy.stripe.com/$link',
                priceMinor: 500,
                title: 'Wonderwall',
                currency: 'eur',
              ),
            ),
          ]);

  Future<void> restart() async {
    phone = await w.device(restarts: phone, also: [
      relayClientProvider.overrideWithValue(
          fakeRelayClient(relay, read: fans.read)),
    ]);
    await pumpEventQueue(times: 60);
  }

  Future<void> move({FirebaseFirestore? through, int arrive = 1}) =>
      expectLater(
          CloudMigrator(
                  local: phone.local,
                  secure: phone.secure,
                  db: through ?? w.db)
              .uploadLocalBands(uid,
                  onProgress: (_, done, _) =>
                      done == arrive ? throw _refusal('unavailable') : null),
          throwsA(isA<CloudUploadException>()));

  /// The profile without an account has a tip link, a song link and a page, and
  /// its move into the account stops: after this band, or before it when it
  /// does not [arrive].
  Future<void> cutOff({bool arrives = true, FirebaseFirestore? through}) async {
    w = StripeWorld()
      ..stripe.allow(key)
      ..stripe.allow(other, account: 'B');
    tip = w.stripe.addLink();
    song = w.stripe.addLink();
    pages = {'jar_1'};
    fans = FakeTipPage(card: w.jar(tip).url, revolut: page.revolutUsername)
      ..requestsConfig = requestsConfigWire(songs(song), page: page);
    relay = FakeCallables({
      'deleteJar': (args) {
        pages.remove(args['jarId']);
        return const {'ok': true};
      },
      ...fans.routes,
    });
    phone = await w.device();
    await phone.local.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: band, name: 'Neon Foxes', createdAtMs: 1),
      BandAccount(id: 'acc_second', name: 'Second', createdAtMs: 2),
    ], activeId: band));
    await phone.local.saveTipJar(band, w.jar(tip));
    await phone.local
        .saveBandSettings(band, BandSettings(songRequests: songs(song)));
    await phone.local.saveRelayJar(band, page);
    await phone.local.appendRelayHistory(band, [
      Tip(
          id: 'tip_1',
          amountMinor: 500,
          currency: 'eur',
          createdAt: DateTime(2026, 12, 1)),
    ]);
    await phone.secure.writeRelaySecret(band, 'secret');
    await phone.secure.writeApiKey(band, key);
    await move(through: through, arrive: arrives ? 1 : 0);
    if (arrives && through == null) {
      await w.bandDoc().update({
        'stripeConnection': {
          'custody': 'device',
          'connectionId': 'conn_1',
          'endpointId': 'we_1',
          'livemode': false,
          'keyHint': 'rk_test_…aaaa',
        },
      });
    }
    // Later the artist opens the app again, and the move does not go on.
    await restart();
  }

  Future<void> openWithout() async {
    await phone.container
        .read(accountsDirectoryProvider.notifier)
        .setActive(kLocalAccountId);
    await pumpEventQueue();
    await notifier().switchAccount(band);
    await pumpEventQueue(times: 60);
    expect(open(), isA<LocalStoreRepository>());
  }

  Future<void> signOut() async {
    await phone.container.read(signOutProvider)();
    await pumpEventQueue();
    await notifier().switchAccount(band);
    await pumpEventQueue(times: 60);
    expect(open(), isA<LocalStoreRepository>());
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 60));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const StripeLeftoversHost(child: Scaffold()),
      ),
    ));
    await settle(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await settle(tester);
  }

  Future<void> askToDisconnect(WidgetTester tester) async {
    await show(tester, const StripeKeyScreen());
    await tester.tap(find.byType(LtDangerButton));
    await settle(tester);
  }

  Future<void> disconnectHere(WidgetTester tester) async {
    await askToDisconnect(tester);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
    await settle(tester);
    expect(phone.app.tipJar, isNull);
  }

  Future<void> askToDelete(WidgetTester tester) async {
    await show(tester, const AccountDetailsScreen());
    await tester.tap(find.text('Delete this profile'));
    await settle(tester);
  }

  Future<void> deleteHere(WidgetTester tester) async {
    await askToDelete(tester);
    // Asked for when the artist may count on a copy that nobody has confirmed.
    final typed = find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextField));
    if (typed.evaluate().isNotEmpty) {
      await tester.enterText(typed, 'delete');
      await settle(tester);
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
    expect(phone.local.readAccountsRegistry()!.contains(band), isFalse);
  }

  /// The profile without an account has made a tip link and a song link of its
  /// own since.
  Future<({String tip, String song})> ownLinks() async {
    final own = (tip: w.stripe.addLink(), song: w.stripe.addLink());
    await phone.local.saveTipJar(band, w.jar(own.tip));
    await phone.local
        .saveBandSettings(band, BandSettings(songRequests: songs(own.song)));
    phone.container.invalidate(appStateProvider);
    phone.container.read(appStateProvider);
    await pumpEventQueue();
    await notifier().refreshStripe();
    return own;
  }

  /// The list says that the account may use both links, and not to switch them
  /// off then.
  void expectMaybeListed() {
    expect(find.text(_t('stripe.warn.left_maybe_title')), findsOneWidget);
    expect(find.textContaining('Neon Foxes may also be in your account'),
        findsOneWidget);
    expect(
        find.text(
            'Is it there? Leave the links on and tap "Everything is done".'),
        findsOneWidget);
    expect(find.text(_t('stripe.warn.left_body_links')), findsNothing);
    expect(find.text('Tips — Neon Foxes'), findsOneWidget);
    expect(find.text('Request — Wonderwall'), findsOneWidget);
  }

  Future<void> expectAccountWorks() async {
    final data = await w.bandData();
    expect((data['tipJar'] as Map)['paymentLinkId'], tip);
    expect(on(tip), isTrue);
    expect(on(song), isTrue);
    expect(pages, contains('jar_1'));
    expect(shown(), tip, reason: 'the card button of the page');
    expect(fans.songs['sng_1'], 'https://buy.stripe.com/$song');
  }

  for (final (how, leave) in <(String, Future<void> Function())>[
    ('with the account still signed in', openWithout),
    ('after a sign-out', signOut),
  ]) {
    group('the profile without an account, $how:', () {
      testWidgets('a disconnect leaves what the account uses on',
          (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          await leave();
        });
        await disconnectHere(tester);
        await expectAccountWorks();
        expect(cleanUp, findsNothing);
      });

      testWidgets('a deletion leaves what the account uses on, the live.tips '
          'page included', (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          await leave();
        });
        await deleteHere(tester);
        await expectAccountWorks();
        expect(cleanUp, findsNothing);
      });

      testWidgets('its own links go off with a deletion', (tester) async {
        late ({String tip, String song}) own;
        await tester.runAsync(() async {
          await cutOff();
          await leave();
          own = await ownLinks();
          fans.show(w.jar(own.tip).url);
        });
        await deleteHere(tester);
        expect([on(own.tip), on(own.song)], [false, false]);
        await expectAccountWorks();
        expect(cleanUp, findsNothing);
      });

      for (final (what, act) in [
        ('a deletion', deleteHere),
        ('a disconnect', disconnectHere),
      ]) {
        testWidgets('its own links are in the list when $what cannot switch '
            'them off, and no other', (tester) async {
          late ({String tip, String song}) own;
          await tester.runAsync(() async {
            await cutOff();
            await leave();
            own = await ownLinks();
          });
          w.stripe.offline = true;
          await act(tester);
          expect(cleanUp, findsOneWidget);
          final left =
              phone.container.read(stripeLeftoversProvider).single.left;
          expect({for (final link in left.linkList) link.id},
              {own.tip, own.song});
          expect(find.text(_t('stripe.warn.left_maybe_title')),
              findsNothing);
        });
      }

      testWidgets('the last method leaves the page of the account online',
          (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          await leave();
          await phone.container.read(stripeKeyProvider.notifier).changeTipPage(
              without(), band, (_, _, _) async {});
        });
        await show(tester, const RelayMethodScreen(method: TipMethod.revolut));
        await tester.tap(find.byType(LtDangerButton));
        await settle(tester);
        final confirm = find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(FilledButton));
        if (confirm.evaluate().isNotEmpty) {
          await tester.tap(confirm);
          await settle(tester);
        }
        expect(phone.local.readRelayJar(band), isNull);
        expect(pages, {'jar_1'});
      });
    });
  }

  group('the account:', () {
    testWidgets('a disconnect switches the links off, and the profile without '
        'an account shows them no more', (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        expect(phone.app.tipJar?.paymentLinkId, tip);
        await phone.stripe.disconnect(band);
        await pumpEventQueue(times: 60);
      });
      expect([on(tip), on(song)], [false, false]);
      expect(phone.local.readTipJar(band), isNull);
      final requests = phone.local.readBandSettings(band).songRequests;
      expect(requests.stripeLinkTargets, isEmpty);
      expect(requests.songs, hasLength(1));
      expect(phone.local.readRelayJar(band), isNotNull,
          reason: 'the account goes on with the page');
      await tester.runAsync(signOut);
      expect(phone.app.tipJar, isNull);
    });

    testWidgets('a disconnect does not touch a link that only the profile '
        'without an account has', (tester) async {
      late String own;
      await tester.runAsync(() async {
        await cutOff();
        own = w.stripe.addLink();
        await phone.local.saveTipJar(band, w.jar(own));
        // This device noted it when it was made.
        await phone.local.saveStripeDeviceState(
            band,
            phone.local
                .readStripeDeviceState(band)
                .copyWith(replacedLinks: [own]));
        await phone.stripe.check();
        await pumpEventQueue(times: 60);
        expect(on(own), isTrue);
        await phone.stripe.disconnect(band);
        await pumpEventQueue(times: 60);
      });
      expect([on(tip), on(own)], [false, true]);
      expect(phone.local.readTipJar(band)?.paymentLinkId, own);
    });

    testWidgets('a deletion switches the links off and removes the page, and '
        'the profile without an account shows neither', (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        final cleanUp = await phone.stripe.cleanUpFor(band);
        expect(await notifier().removeAccount(band), isTrue);
        await cleanUp.runAfterwards();
        await pumpEventQueue(times: 60);
      });
      expect([on(tip), on(song)], [false, false]);
      expect(pages, isEmpty);
      expect(phone.local.readAccountsRegistry()!.contains(band), isTrue);
      expect(phone.local.readTipJar(band), isNull);
      expect(phone.local.readRelayJar(band), isNull);
      expect(
          phone.local.readBandSettings(band).songRequests.stripeLinkTargets,
          isEmpty);
      expect(phone.local.readAccountsRegistry()!.accounts.first.currency, 'eur',
          reason: 'the prices of the songs are in it');
    });

    test('another device disconnects it while this one watches', () async {
      await cutOff();
      await w.bandDoc().update({
        'tipJar': FieldValue.delete(),
        'stripeConnection': FieldValue.delete(),
      });
      await pumpEventQueue(times: 60);
      expect(phone.local.readTipJar(band), isNull);
    });

    test('another device deletes it while this one watches', () async {
      await cutOff();
      await w.bandDoc().delete();
      await pumpEventQueue(times: 60);
      expect(phone.local.readTipJar(band), isNull);
      expect(phone.local.readRelayJar(band), isNull);
    });

    test('a deleted account leaves nothing that is switched off', () async {
      await cutOff();
      await phone.stripe.leaveAccount(uid);
      await pumpEventQueue(times: 60);
      expect(phone.local.readTipJar(band), isNull);
      expect(phone.local.readRelayJar(band), isNull);
    });

    test('a sign-out from another device takes nothing', () async {
      await cutOff();
      await phone.stripe.leaveAccount(uid, deleted: false);
      await pumpEventQueue(times: 60);
      expect(phone.local.readTipJar(band)?.paymentLinkId, tip);
      expect(phone.local.readRelayJar(band), isNotNull);
    });
  });

  group('a new link in the profile without an account:', () {
    /// A new link of the account that its database has not got.
    Future<void> neverArrived({String? here}) async {
      await cutOff();
      final fresh = w.stripe.addLink();
      await phone.local.saveStripeDeviceState(
          band,
          phone.local
              .readStripeDeviceState(band)
              .copyWith(replacedLinks: [tip, fresh]));
      if (here == null) {
        await phone.local.clearTipJar(band);
      } else {
        await phone.local.saveTipJar(band, w.jar(here));
      }
      // The account had no link to give back.
      await phone.local.saveBandSettings(band, const BandSettings());
      await signOut();
      if (here == null) await phone.local.clearTipJar(band);
      await phone.stripe.check();
      await pumpEventQueue(times: 200);
    }

    /// The artist makes a new link in the open profile.
    Future<String> makesNewLink() async {
      final requests = phone.container.read(stripeRequestsFactoryProvider)()!;
      final jar = await requests.createTipJar(
          currency: 'eur', displayName: 'Neon Foxes', thankYouMessage: 'T');
      final done = await phone.stripe.giveTipLink(requests, open(), band, jar,
          replaces: phone.local.readTipJar(band));
      expect(await done.given, isTrue);
      await pumpEventQueue(times: 200);
      done.requests!.close();
      await phone.stripe.check();
      await pumpEventQueue(times: 200);
      return jar.paymentLinkId;
    }

    test('A: it never reached the account, and the profile has none', () async {
      await neverArrived();
      expect(on(tip), isTrue);
    });

    test('B: it never reached the account, and the profile has the old one',
        () async {
      await neverArrived(here: tip);
      expect(on(tip), isTrue);
    });

    test('C: the profile had the link of the account from before the move',
        () async {
      await cutOff();
      await signOut();
      final fresh = await makesNewLink();
      expect(phone.local.readTipJar(band)?.paymentLinkId, fresh);
      expect([on(tip), on(fresh)], [true, true]);
    });

    test('D: the link came back to the profile with the sign-out', () async {
      await cutOff();
      await phone.local.clearTipJar(band);
      await signOut();
      expect(phone.local.readTipJar(band)?.paymentLinkId, tip);
      final fresh = await makesNewLink();
      expect([on(tip), on(fresh)], [true, true]);
    });

    test('a link of its own that it replaces goes off', () async {
      await cutOff();
      await signOut();
      final first = await makesNewLink();
      final second = await makesNewLink();
      expect([on(tip), on(first), on(second)], [true, false, true]);
    });

    test('a key of another Stripe account leaves the links of the account on',
        () async {
      await cutOff();
      await signOut();
      final attempt = await phone.stripe.connectWithoutAccount(
          StripeRequests(StripeClient(other, httpClient: w.stripe.client())),
          open(),
          band,
          other,
          draft: StripeDevice.draft);
      await pumpEventQueue(times: 200);
      expect(attempt, isNull, reason: 'there is nothing to list');
      expect([on(tip), on(song)], [true, true]);
      expect(phone.local.readTipJar(band)?.paymentLinkId, isNot(tip));
    });
  });

  group('nobody knows what the account has:', () {
    /// As a version left it that did not note what the account's copy uses.
    Future<void> olderNotes() async {
      await cutOff();
      await signOut();
      await phone.local.forgetInAccount(uid, band);
      await phone.local.noteInAccount(uid, band);
    }

    for (final (what, act) in [
      ('a deletion', deleteHere),
      ('a disconnect', disconnectHere),
    ]) {
      testWidgets('$what leaves everything on, and the list says why',
          (tester) async {
        await tester.runAsync(olderNotes);
        await act(tester);
        await expectAccountWorks();
        expectMaybeListed();
      });
    }
  });

  group('the move sent nothing of the band:', () {
    testWidgets('a deletion switches everything off', (tester) async {
      await tester.runAsync(() async {
        await cutOff(arrives: false);
        await openWithout();
      });
      await deleteHere(tester);
      expect([on(tip), on(song)], [false, false]);
      expect(pages, isEmpty);
      expect(cleanUp, findsNothing);
    });

    testWidgets('the account refused it', (tester) async {
      await tester.runAsync(() async {
        await cutOff(through: _Refuses('permission-denied'));
        await openWithout();
      });
      await deleteHere(tester);
      expect([on(tip), on(song)], [false, false]);
      expect(pages, isEmpty);
    });

    testWidgets('it may still be on its way: the list says so',
        (tester) async {
      await tester.runAsync(() async {
        await cutOff(through: _Refuses('unavailable'));
        await openWithout();
      });
      await deleteHere(tester);
      expect([on(tip), on(song)], [true, true]);
      expect(pages, {'jar_1'});
      expectMaybeListed();
    });

    testWidgets('and the account says so later', (tester) async {
      await tester.runAsync(() async {
        await cutOff(through: _Refuses('unavailable'));
        // The move has been given up.
        await phone.local.clearCloudUploadPending();
        await restart();
        await openWithout();
      });
      await deleteHere(tester);
      expect([on(tip), on(song)], [false, false]);
      expect(cleanUp, findsNothing);
    });
  });

  group('the copy in the account was deleted later on another device:', () {
    Future<void> deletedThere({bool older = false}) async {
      await cutOff();
      if (older) {
        // As a version left it that did not note what the account's copy uses.
        await phone.local.clearCloudUploadPending();
        await phone.local.forgetInAccount(uid, band);
        await phone.local.noteInAccount(uid, band);
      }
      await phone.local.noteStripeKeyBand(uid, band);
      await openWithout();
      await w.bandDoc().delete();
    }

    for (final (what, act) in [
      ('a deletion', deleteHere),
      ('a disconnect', disconnectHere),
    ]) {
      for (final older in [false, true]) {
        testWidgets('$what switches everything off'
            '${older ? ', also after a move of an older version' : ''}',
            (tester) async {
          await tester.runAsync(() => deletedThere(older: older));
          await act(tester);
          expect([on(tip), on(song)], [false, false]);
          if (act == deleteHere) expect(pages, isEmpty);
          expect(cleanUp, findsNothing);
        });
      }
    }

    for (final (what, act) in [
      ('a deletion', deleteHere),
      ('a disconnect', disconnectHere),
    ]) {
      testWidgets('$what without internet at Stripe puts the links into the '
          'list', (tester) async {
        await tester.runAsync(deletedThere);
        w.stripe.offline = true;
        await act(tester);
        expect(cleanUp, findsOneWidget);
        expect(find.text(_t('stripe.warn.left_body_links')), findsOneWidget);
        expect(find.text('Tips — Neon Foxes'), findsOneWidget);
        expect(find.text('Request — Wonderwall'), findsOneWidget);
      });

      // The account opens, sees that the band is gone, and takes its links off
      // the copy here. The other device may have had no key to switch them off.
      testWidgets('$what after the account was open again switches them off',
          (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          // As the sign-out leaves it: the move does not go on.
          await phone.local.clearCloudUploadPending();
          await w.bandDoc().delete();
          await pumpEventQueue(times: 60);
          await openWithout();
        });
        expect(phone.local.readTipJar(band), isNull);
        await act(tester);
        expect([on(tip), on(song)], [false, false]);
        expect(cleanUp, findsNothing);
      });

      testWidgets('$what after the account was open again, without internet at '
          'Stripe, puts them into the list', (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          await phone.local.clearCloudUploadPending();
          w.stripe.offline = true;
          await w.bandDoc().delete();
          await pumpEventQueue(times: 60);
          await openWithout();
        });
        await act(tester);
        expect([on(tip), on(song)], [true, true]);
        expect(cleanUp, findsOneWidget);
      });

      testWidgets('$what when nobody can ask the account leaves the links on, '
          'and the list says why', (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          await signOut();
          await w.bandDoc().delete();
        });
        await act(tester);
        expect([on(tip), on(song)], [true, true]);
        expect(pages, {'jar_1'});
        expectMaybeListed();
      });
    }
  });

  group('the copy in the account was deleted on another device, and the artist '
      'taps "Cancel" here:', () {
    for (final (what, ask) in [
      ('Delete this profile', askToDelete),
      ('Disconnect Stripe', askToDisconnect),
    ]) {
      testWidgets('after "$what" the next look into the account takes the link '
          'and the page off', (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          // As the sign-out leaves it: the move does not go on.
          await phone.local.clearCloudUploadPending();
          await openWithout();
          await w.bandDoc().delete();
        });
        await ask(tester);
        await tester.tap(find.descendant(
            of: find.byType(AlertDialog), matching: find.text('Cancel')));
        await settle(tester);
        expect(find.byType(AlertDialog), findsNothing);
        expect(phone.local.accountsWithCopy(band), {uid});
        expect(phone.app.tipJar?.paymentLinkId, tip);
        expect([on(tip), on(song)], [true, true]);

        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() async {
          await restart();
          await phone.container
              .read(accountsDirectoryProvider.notifier)
              .setActive(uid);
          await pumpEventQueue(times: 60);
          await openWithout();
        });
        expect(phone.app.tipJar, isNull);
        expect(phone.app.relayJar, isNull);
        expect(phone.local.readStripeDeviceState(band).replacedLinks,
            containsAll([tip, song]),
            reason: 'its own now, to be switched off');
        expect(phone.container.read(oldQrNoticeProvider), isTrue);
      });
    }
  });

  group('the QR code of the profile went with the copy in the account:', () {
    final card = find.text(_t('home.reprint.no_link'));

    Future<void> goneWithAccount(
        {QrMode qr = QrMode.connected, bool stripeAnswers = true}) async {
      await cutOff();
      w.stripe.offline = !stripeAnswers;
      await phone.local.clearCloudUploadPending();
      await phone.local.saveBandSettings(
          band,
          phone.local.readBandSettings(band).copyWith(qrMode: qr));
      await w.bandDoc().delete();
      await pumpEventQueue(times: 60);
      await openWithout();
    }

    Future<void> showRoot(WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: phone.container, child: const LiveTipsApp()));
      await settle(tester);
    }

    testWidgets('"Create your tip jar" says so until it is dismissed, and Home '
        'as well', (tester) async {
      await tester.runAsync(goneWithAccount);
      await showRoot(tester);
      expect(find.byType(JarSetupScreen), findsOneWidget);
      expect(card, findsOneWidget);
      // Nothing was made in its place.
      expect(find.text(_t('home.reprint.title')), findsNothing);
      expect(find.text(_t('home.reprint.body')), findsNothing);
      expect(find.text(_t('home.reprint.show_qr')), findsNothing);

      await tester.runAsync(notifier().leaveStripeSetup);
      await settle(tester);
      expect(find.byType(JarSetupScreen), findsNothing);
      expect(card, findsOneWidget);

      await tester.tap(find.text('Dismiss'));
      await settle(tester);
      expect(card, findsNothing);
      expect(phone.local.readOldQr(band, inAccount: false), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a profile without a Stripe key reads it on its empty Home',
        (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        await phone.local.clearCloudUploadPending();
        await phone.secure.deleteApiKey(band);
        await w.bandDoc().delete();
        await pumpEventQueue(times: 60);
        await openWithout();
      });
      await showRoot(tester);
      expect(find.byType(SetupHomeScreen), findsOneWidget);
      expect(card, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    // Nobody could switch the old link off, so neither text may say that it is
    // dead.
    testWidgets('while the old link is still on, both texts are true',
        (tester) async {
      await tester.runAsync(() async {
        await goneWithAccount(qr: QrMode.stripe, stripeAnswers: false);
      });
      expect(on(tip), isTrue);
      await showRoot(tester);
      expect(card, findsOneWidget);
      expect(find.textContaining('no longer'), findsNothing);

      w.stripe.offline = false;
      await tester.runAsync(ownLinks);
      w.stripe.links[tip]!['active'] = true;
      await settle(tester);
      expect(card, findsNothing);
      expect(find.text(_t('home.reprint.new_link')), findsOneWidget);
      expect(find.text(_t('home.reprint.show_qr')), findsOneWidget);
      // Only where the app itself replaced a dead page.
      expect(find.text(_t('home.reprint.title')), findsNothing);
      expect(find.text(_t('home.reprint.body')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    for (final (how, confirmed) in [
      ('uses', true),
      ('may use', false),
    ]) {
      for (final (what, qr) in [
        ('link', QrMode.stripe),
        ('page', QrMode.connected),
      ]) {
        test('no word while a second account $how the $what, and its own Home '
            'says nothing either', () async {
          await cutOff();
          await phone.local.clearCloudUploadPending();
          await phone.local.saveBandSettings(
              band, phone.local.readBandSettings(band).copyWith(qrMode: qr));
          await phone.local.noteAccountCopy('uid_second', band,
              tipJar: w.jar(tip),
              links: [tip, song],
              page: 'jar_1',
              confirmed: confirmed);
          await w.bandDoc().delete();
          await pumpEventQueue(times: 60);
          await openWithout();
          await phone.stripe.check();
          await pumpEventQueue(times: 60);
          expect(phone.app.activeQrUrl, isNull);
          expect(on(tip), isTrue);
          expect(pages, contains('jar_1'));
          expect(phone.container.read(oldQrNoticeProvider), isFalse);
          expect(phone.local.readOldQr(band, inAccount: true), isNull);

          // The second account deletes its copy, too: now the code is old.
          await phone.local.letGoInAccount('uid_second', band);
          phone.container.invalidate(oldQrNoticeProvider);
          expect(phone.container.read(oldQrNoticeProvider), isTrue);
          expect(phone.local.readOldQr(band, inAccount: true), isNull,
              reason: 'an account with a copy of its own');
        });
      }
    }

    test('the QR code led to the tip link', () async {
      await goneWithAccount(qr: QrMode.stripe);
      expect(phone.container.read(oldQrNoticeProvider), isTrue);
      expect(phone.local.readOldQr(band, inAccount: false), w.jar(tip).url);
    });

    test('no word when the QR code leads to a page of its own', () async {
      await cutOff();
      await phone.local.clearCloudUploadPending();
      await phone.local.saveRelayJar(
          band,
          const RelayJar(
              jarId: 'jar_own',
              tipUrl: 'https://tip.live.tips/t/jar_own',
              artistName: 'Neon Foxes',
              currency: 'eur',
              revolutUsername: 'foxes',
              createdAtMs: 1));
      await w.bandDoc().delete();
      await pumpEventQueue(times: 60);
      await openWithout();
      expect(phone.app.tipJar, isNull, reason: 'the link of the account');
      expect(phone.app.relayJar?.jarId, 'jar_own');
      expect(phone.container.read(oldQrNoticeProvider), isFalse);
    });

    test('also when the whole account is deleted', () async {
      await cutOff();
      await openWithout();
      expect(phone.container.read(oldQrNoticeProvider), isFalse);
      expect(phone.app.activeQrUrl, isNotNull);
      await phone.container.read(stripeKeyProvider.notifier).leaveAccount(uid);
      await pumpEventQueue(times: 60);
      expect(phone.app.accountId, band);
      expect(phone.app.activeQrUrl, isNull);
      expect(phone.container.read(oldQrNoticeProvider), isTrue);
    });

    group('"Move profiles" takes the reminders along:', () {
      /// The profile moves into Maya's account, which has a copy of it again.
      Future<void> moves() async {
        await CloudMigrator(
                local: phone.local, secure: phone.secure, db: w.db)
            .uploadLocalBands(uid);
        expect(phone.local.hasBand(band), isFalse);
        await phone.container
            .read(accountsDirectoryProvider.notifier)
            .setActive(uid);
        await pumpEventQueue(times: 60);
        await notifier().switchAccount(band);
        await pumpEventQueue(times: 60);
        expect(open(), isA<FirestoreRepository>());
        expect(phone.app.accountId, band);
      }

      test('the printed QR code is out of date', () async {
        await goneWithAccount();
        await moves();
        expect(phone.container.read(oldQrNoticeProvider), isTrue);
        await notifier().dismissRelayLinkNotice();
        expect(phone.container.read(oldQrNoticeProvider), isFalse);
      });

      test('the tip page got another link', () async {
        await goneWithAccount();
        await phone.local.writeRelayLinkReplaced(
            band, 'https://tip.live.tips/t/jar_gone');
        await moves();
        expect(phone.container.read(relayLinkNoticeProvider),
            'https://tip.live.tips/t/jar_gone');
      });

      test('no word while a second account uses the code', () async {
        await cutOff();
        await phone.local.clearCloudUploadPending();
        await phone.local.noteAccountCopy('uid_second', band,
            tipJar: w.jar(tip),
            links: [tip, song],
            page: 'jar_1',
            confirmed: true);
        await w.bandDoc().delete();
        await pumpEventQueue(times: 60);
        await openWithout();
        await moves();
        expect(phone.container.read(oldQrNoticeProvider), isFalse);
      });

      test('the app was closed while the profile left the device', () async {
        await goneWithAccount();
        await phone.local.saveCloudUploadPending(uid, [band]);
        final registry = phone.local.readAccountsRegistry()!;
        await phone.local.saveAccountsRegistry(registry.withoutBand(band));
        await CloudMigrator(
                local: phone.local, secure: phone.secure, db: w.db)
            .uploadLocalBands(uid);
        expect(phone.local.readRelayJar(band), isNull);
        expect(phone.local.readOldQr(band, inAccount: true),
            'https://tip.live.tips/t/jar_1');
      });

      test('the account is open when the move comes through', () async {
        await goneWithAccount();
        await phone.container
            .read(accountsDirectoryProvider.notifier)
            .setActive(uid);
        await w.bandDoc().set({'name': 'Neon Foxes', 'createdAtMs': 1});
        await pumpEventQueue(times: 60);
        await notifier().switchAccount(band);
        await pumpEventQueue(times: 60);
        final notices = <bool>[];
        final heard = phone.container
            .listen(oldQrNoticeProvider, (_, now) => notices.add(now));
        expect(heard.read(), isFalse);
        await CloudMigrator(
                local: phone.local, secure: phone.secure, db: w.db)
            .uploadLocalBands(uid);
        await pumpEventQueue(times: 60);
        expect(phone.local.hasBand(band), isFalse);
        expect(notices.last, isTrue);
        heard.close();
      });
    });

    test('the whole account is deleted during a set: after it', () async {
      await cutOff();
      await openWithout();
      final set = phone.container.read(liveSessionProvider.notifier);
      await set.start(goalMinor: 10000);
      final before = phone.app.activeQrUrl;
      expect(before, isNotNull);
      await phone.container.read(stripeKeyProvider.notifier).leaveAccount(uid);
      await pumpEventQueue(times: 60);
      expect(phone.container.read(liveSessionProvider), isNotNull);
      expect(phone.app.activeQrUrl, before);
      await set.stop();
      await pumpEventQueue(times: 60);
      expect(phone.app.accountId, band);
      expect(phone.app.activeQrUrl, isNull);
      expect(phone.container.read(oldQrNoticeProvider), isTrue);
    });
  });

  testWidgets('the app closes during a disconnect that nobody could check: the '
      'list stays, and so do the links', (tester) async {
    await tester.runAsync(() async {
      await cutOff();
      await signOut();
      final (:copy, :unsure, gone: _) = await phone.container
          .read(profileSaveProvider.notifier)
          .copyOfEarlierMove(band);
      expect((copy, unsure), (AccountCopy.unknown, true));
      final cleanUp = await phone.stripe.cleanUpFor(band, unsure: unsure);
      await phone.container
          .read(stripeLeftoversProvider.notifier)
          .begin(StripeLeaving.disconnect, [cleanUp]);
      cleanUp.requests?.close();
      await restart();
    });
    await show(tester, const Scaffold());
    await tester.runAsync(
        () => phone.container.read(stripeLeftoversProvider.notifier).show());
    await settle(tester);
    expect(phone.local.readTipJar(band), isNull);
    expect([on(tip), on(song)], [true, true]);
    final left = phone.container.read(stripeLeftoversProvider).single.left;
    expect({for (final link in left.linkList) (link.id, link.inAccount)},
        {(tip, true), (song, true)});
  });

  // The profile is in the account through "Save your profile", which carries
  // every later change there, too. Nobody notes what of it has arrived.
  testWidgets('a link the profile got after "Save your profile" may be the '
      "account's once it is signed out", (tester) async {
    late ({String tip, String song}) own;
    await tester.runAsync(() async {
      await cutOff();
      await phone.local.saveSentProfile(band, const SentProfile(uid: uid));
      await signOut();
      own = await ownLinks();
    });
    expect(phone.local.accountCopy(band).inDoubt(own.tip), isTrue);
    await disconnectHere(tester);
    expect([on(own.tip), on(own.song)], [true, true]);
    final left = phone.container.read(stripeLeftoversProvider).single.left;
    expect({for (final link in left.linkList) if (link.inAccount) link.id},
        containsAll([own.tip, own.song]));
  });

  group('the questions say no more than what happens:', () {
    testWidgets('the account has all of it', (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        await openWithout();
      });
      await askToDelete(tester);
      expect(find.textContaining('stays there'), findsOneWidget);
      expect(find.textContaining('page stops working'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await askToDisconnect(tester);
      expect(find.text(_t('settings.stripe_key.disconnect_body_in_account')),
          findsOneWidget);
    });

    testWidgets('nobody can ask the account', (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        await signOut();
      });
      await askToDisconnect(tester);
      expect(
          find.text(_t('settings.stripe_key.disconnect_body_not_checked')
              .replaceAll('{name}', 'Neon Foxes')),
          findsOneWidget);
      expect(find.textContaining('stays as it is'), findsNothing);
    });

    testWidgets('the account may have only a part', (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        await openWithout();
        await phone.local.appendRelayHistory(band, [
          Tip(
              id: 'tip_2',
              amountMinor: 700,
              currency: 'eur',
              createdAt: DateTime(2026, 12, 2)),
        ]);
      });
      await askToDelete(tester);
      expect(find.textContaining('only on this device'), findsNothing);
      expect(
          find.textContaining(_t('settings.main.delete_body_part_in_account')),
          findsOneWidget);
    });

    testWidgets('no account has it', (tester) async {
      await tester.runAsync(() async {
        await cutOff(arrives: false);
        await openWithout();
      });
      await askToDelete(tester);
      expect(find.textContaining('only on this device'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await askToDisconnect(tester);
      expect(find.text(_t('settings.stripe_key.disconnect_body')),
          findsOneWidget);
    });
  });
  /// Another device has given the account the tip link, and told the page.
  Future<String> newLinkElsewhere({String currency = 'eur'}) async {
    final fresh = w.stripe.addLink();
    w.stripe.links[tip]!['active'] = false;
    fans.show(w.jar(fresh).url, currency: currency);
    return fresh;
  }

  /// The profile has [links] by song, and nothing else of its own.
  Future<void> haveSongs(Map<String, String?> links) async {
    final one = songs(song).songs.single;
    await phone.local.saveBandSettings(
        band,
        BandSettings(
            songRequests: songs(song).copyWith(songs: [
          for (final MapEntry(key: id, value: link) in links.entries)
            SongEntry(
                id: id,
                title: id,
                stripe: link == null
                    ? null
                    : StripeSongLink(
                        productId: one.stripe!.productId,
                        priceId: one.stripe!.priceId,
                        paymentLinkId: link,
                        url: 'https://buy.stripe.com/$link',
                        priceMinor: 500,
                        title: id,
                        currency: 'eur')),
        ])));
    phone.container.invalidate(appStateProvider);
    phone.container.read(appStateProvider);
    await pumpEventQueue();
    await notifier().refreshStripe();
  }

  /// Its [ownLinks] are on the live.tips page, too.
  Future<({String tip, String song})> showOwnLinks() async {
    final own = await ownLinks();
    await phone.stripe.followTipLink(open(), band);
    await phone.stripe.publishSongs(open(), band);
    expect(shown(), own.tip);
    expect(fans.songs['sng_1'], 'https://buy.stripe.com/${own.song}');
    return own;
  }

  /// The band came into the account before it was on Stripe.
  Future<void> accountHasNoLinks() async {
    await w.bandDoc().update({
      'tipJar': FieldValue.delete(),
      'bandSettings': FieldValue.delete(),
      'stripeConnection': FieldValue.delete(),
    });
    await phone.local.noteAccountCopy(uid, band,
        tipJar: null, links: const [], page: 'jar_1', confirmed: true);
    await pumpEventQueue(times: 60);
  }

  group('the live.tips page that the account uses, too:', () {
    testWidgets('a disconnect after another device gave the account a new link '
        'leaves that one on it', (tester) async {
      late String fresh;
      late String own;
      await tester.runAsync(() async {
        await cutOff();
        await signOut();
        fresh = await newLinkElsewhere();
        own = w.stripe.addLink();
        await haveSongs({'sng_1': song, 'sng_2': own});
      });
      await disconnectHere(tester);
      expect(shown(), fresh);
      expect(fans.songs['sng_1'], 'https://buy.stripe.com/$song');
      expect(on(own), isFalse);
    });

    for (final (what, act) in [
      ('a deletion', deleteHere),
      // Nobody can pay for the song any more.
      ('a disconnect', disconnectHere),
    ]) {
      testWidgets('$what takes only its own song off it',
          (tester) async {
        late String own;
        await tester.runAsync(() async {
          await cutOff();
          await signOut();
          own = w.stripe.addLink();
          await haveSongs({'sng_1': song, 'sng_2': own});
          await phone.stripe.publishSongs(open(), band);
          expect(fans.songs, {
            'sng_1': 'https://buy.stripe.com/$song',
            'sng_2': 'https://buy.stripe.com/$own',
          });
        });
        await act(tester);
        expect(shown(), tip);
        expect(fans.songs, {'sng_1': 'https://buy.stripe.com/$song'});
        expect([on(song), on(own)], [true, false]);
      });
    }

    test('a profile without a tip link changes neither the card button nor the '
        'currency', () async {
      await cutOff();
      final fresh = await newLinkElsewhere(currency: 'sek');
      await phone.local.saveStripeDeviceState(
          band,
          phone.local
              .readStripeDeviceState(band)
              .copyWith(replacedLinks: [tip, fresh]));
      await signOut();
      await phone.local.clearTipJar(band);
      await phone.local.saveBandSettings(band, const BandSettings());
      final songsBefore = fans.songs;
      await restart();
      await phone.stripe.check();
      await phone.stripe.publishSongs(open(), band);
      await pumpEventQueue(times: 200);
      expect(shown(), fresh);
      expect(fans.profile['currency'], 'sek');
      expect(fans.songs, songsBefore);
      expect(on(fresh), isTrue);
    });

    test('the daily refresh of the profile puts no old link on it', () async {
      await cutOff();
      await signOut();
      final fresh = await newLinkElsewhere(currency: 'sek');
      await phone.local.clearRelaySeenAt(band);
      await SeenPingService().maybePing(
        store: phone.local,
        accountId: band,
        jar: page,
        secret: 'secret',
        client: phone.stripe.pageClient(open(), band),
        songs: open().readBandSettings(band).songRequests,
        stripeLink: open().readTipJar(band),
      );
      expect(phone.local.readRelaySeenAt(band), isNotNull);
      expect(shown(), fresh);
      expect(fans.profile['currency'], 'sek');
      expect(fans.songs['sng_1'], 'https://buy.stripe.com/$song');
    });

    testWidgets('its own links come off it later when live.tips does not answer '
        'now', (tester) async {
      late ({String tip, String song}) own;
      await tester.runAsync(() async {
        await cutOff();
        await signOut();
        own = await ownLinks();
        await phone.stripe.followTipLink(open(), band);
        await phone.stripe.publishSongs(open(), band);
        expect(shown(), own.tip);
        expect(fans.songs['sng_1'], 'https://buy.stripe.com/${own.song}');
        fans.offline = true;
      });
      await disconnectHere(tester);
      expect(shown(), own.tip);
      await tester.runAsync(() async {
        fans.offline = false;
        await restart();
        await phone.stripe.followTipLink(open(), band, gone: [own.tip]);
      });
      expect(shown(), tip);
      expect(fans.songs['sng_1'], 'https://buy.stripe.com/$song');
    });

    for (final (what, act, silent) in [
      ('a disconnect, Stripe unreachable', disconnectHere,
          () async => w.stripe.offline = true),
      ('a deletion, Stripe unreachable', deleteHere,
          () async => w.stripe.offline = true),
      ('a deletion without a key', deleteHere,
          () async {
        await phone.secure.deleteApiKey(band);
        await restart();
      }),
    ]) {
      testWidgets('$what: the links of the account come back in place of its own',
          (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          await signOut();
          await showOwnLinks();
          await silent();
        });
        await act(tester);
        expect(shown(), tip);
        expect(fans.songs['sng_1'], 'https://buy.stripe.com/$song');
      });
    }

    group('the profile is in another currency than the account:', () {
      /// Every price and card link that the page showed in another currency than
      /// its own. Not for a moment, or a lost message would leave it there. An
      /// amount in kronor is 70 kr or more, one in euros less than 10 €.
      late List<String> wrong;
      void watch([void Function()? then]) {
        wrong = [];
        fans.changed = () {
          final currency = fans.profile['currency'];
          for (final MapEntry(key: id, value: price) in fans.prices.entries) {
            final link = fans.songs[id]?.split('/').last;
            if (currency != (price < 1000 ? 'eur' : 'sek') ||
                link != null && w.stripe.links[link]!['currency'] != currency) {
              wrong.add('$id for $price with $link on a page in $currency');
            }
          }
          then?.call();
        };
      }

      /// The profile went to kronor: its own tip link, its own link for the
      /// account's song, and [extra], which only the profile has, for 80 kr.
      /// The page shows that. The profile is open, or the account with [inside].
      Future<void> inKronor(SongEntry Function(String link) extra,
          {bool inside = false}) async {
        await cutOff();
        if (!inside) await signOut();
        final own = (
          tip: w.stripe.addLink(currency: 'sek'),
          song: w.stripe.addLink(currency: 'sek')
        );
        final base = songs(own.song);
        await phone.local
            .saveTipJar(band, w.jar(own.tip).copyWith(currency: 'sek'));
        await phone.local.saveRelayJar(band, page.copyWith(currency: 'sek'));
        await phone.local.saveBandSettings(
            band,
            BandSettings(
                songRequests: base.copyWith(
                    currency: 'sek',
                    defaultPriceMinor: 7000,
                    methods: const [
                  'stripe',
                  'revolut'
                ],
                    songs: [
                  SongEntry(
                      id: 'sng_1',
                      title: 'Wonderwall',
                      stripe: _priced(own.song, 7000, 'sek')),
                  extra(w.stripe.addLink(currency: 'sek')),
                ])));
        if (inside) {
          fans.show(w.jar(own.tip).url, currency: 'sek');
          fans.requestsConfig = requestsConfigWire(
              without().readBandSettings(band).songRequests,
              page: page.copyWith(currency: 'sek'));
        } else {
          phone.container.invalidate(appStateProvider);
          phone.container.read(appStateProvider);
          await pumpEventQueue();
          await notifier().refreshStripe();
          await phone.stripe.followTipLink(open(), band);
          await phone.stripe.publishSongs(open(), band);
        }
        expect(fans.profile['currency'], 'sek');
        expect(fans.prices, {'sng_1': 7000, 'sng_own': 8000});
        watch();
      }

      void expectAccountsPrices() {
        expect(shown(), tip);
        expect(fans.profile['currency'], 'eur');
        expect(fans.songs, {'sng_1': 'https://buy.stripe.com/$song'});
        expect(fans.prices, {'sng_1': 500});
        expect(fans.requestsConfig!['defaultPriceMinor'], 500);
        expect(wrong, isEmpty);
      }

      Future<void> refresh() async {
        await phone.local.clearRelaySeenAt(band);
        await SeenPingService().maybePing(
          store: phone.local,
          accountId: band,
          jar: open().readRelayJar(band)!,
          secret: 'secret',
          client: phone.stripe.pageClient(open(), band),
          songs: open().readBandSettings(band).songRequests,
          stripeLink: open().readTipJar(band),
        );
      }

      /// The account told the page from another device.
      void accountsPage() {
        fans.show(w.jar(tip).url);
        fans.requestsConfig =
            requestsConfigWire(songs(song), page: page);
      }

      Future<void> profileSells(SongRequestSettings requests) async {
        await phone.local
            .saveBandSettings(band, BandSettings(songRequests: requests));
        phone.container.invalidate(appStateProvider);
        phone.container.read(appStateProvider);
        await pumpEventQueue();
        await notifier().refreshStripe();
      }

      Future<void> takesCurrency(String currency) =>
          phone.stripe.saveDetails(
              name: 'Neon Foxes', currency: currency, thankYouMessage: 'Thanks');

      Future<void> connectAgain() async {
        await phone.stripe.connectWithoutAccount(
            StripeRequests(StripeClient(key, httpClient: w.stripe.client())),
            open(),
            band,
            key,
            draft: (
              currency: 'sek',
              displayName: 'Neon Foxes',
              thankYouMessage: 'Thanks',
            ));
        await pumpEventQueue(times: 200);
      }

      SongEntry withLink(String link) => SongEntry(
          id: 'sng_own',
          title: 'Own Song',
          priceMinor: 8000,
          stripe: _priced(link, 8000, 'sek'));
      SongEntry withoutLink(String _) =>
          const SongEntry(id: 'sng_own', title: 'Own Song', priceMinor: 8000);

      for (final (what, act) in [
        ('a disconnect', disconnectHere),
        ('a deletion', deleteHere),
      ]) {
        testWidgets('$what, Stripe unreachable: a song with its own card link '
            'comes off', (tester) async {
          await tester.runAsync(() async {
            await inKronor(withLink);
            w.stripe.offline = true;
          });
          await act(tester);
          expectAccountsPrices();
        });

        testWidgets('$what: a song without a card link comes off',
            (tester) async {
          await tester.runAsync(() => inKronor(withoutLink));
          await act(tester);
          expectAccountsPrices();
        });
      }

      testWidgets('a set, a save of the songs and the daily refresh do not bring '
          'the price back', (tester) async {
        await tester.runAsync(() async {
          await inKronor(withLink);
          w.stripe.offline = true;
        });
        await disconnectHere(tester);
        final set = phone.container.read(liveSessionProvider.notifier);
        unawaited(set.start(goalMinor: 10000, requestsOpen: true));
        await settle(tester);
        expect(phone.container.read(liveSessionProvider), isNotNull);
        expectAccountsPrices();
        await tester.runAsync(() async {
          await phone.stripe.publishSongs(open(), band);
          expectAccountsPrices();
          await phone.local.clearRelaySeenAt(band);
          await SeenPingService().maybePing(
            store: phone.local,
            accountId: band,
            jar: open().readRelayJar(band)!,
            secret: 'secret',
            client: phone.stripe.pageClient(open(), band),
            songs: open().readBandSettings(band).songRequests,
            stripeLink: open().readTipJar(band),
          );
          expect(phone.local.readRelaySeenAt(band), isNotNull);
          expectAccountsPrices();
        });
        unawaited(set.stop());
        await settle(tester);
        expect(phone.container.read(liveSessionProvider), isNull);
        expectAccountsPrices();
      });

      test('a new tip link in kronor takes the song of the account off, when '
          'the profile has deleted its songs', () async {
        await cutOff();
        await signOut();
        await profileSells(const SongRequestSettings());
        expect(fans.prices, {'sng_1': 500});
        watch();
        await takesCurrency('sek');
        await pumpEventQueue(times: 200);
        expect(fans.profile['currency'], 'sek');
        expect(fans.prices, isEmpty);
        expect(wrong, isEmpty);
      });

      for (final (what, keeps) in [
        ('has deleted', false),
        ('still has', true),
      ]) {
        testWidgets('Stripe is connected again, and the profile $what the song '
            'of the account', (tester) async {
          await tester.runAsync(() async {
            await inKronor(withLink);
            if (!keeps) {
              final now = open().readBandSettings(band).songRequests;
              await profileSells(now.copyWith(songs: [now.songs.last]));
            }
          });
          await disconnectHere(tester);
          expectAccountsPrices();
          unawaited(connectAgain());
          await settle(tester);
          await settle(tester);
          expect(fans.profile['currency'], 'sek');
          expect(fans.prices.containsKey('sng_1'), keeps);
          expect(fans.prices['sng_own'], 8000);
          expect(wrong, isEmpty);
        });
      }

      test('the daily refresh of the profile, after the account had the page',
          () async {
        await inKronor(withLink);
        final now = open().readBandSettings(band).songRequests;
        await profileSells(now.copyWith(songs: [now.songs.last]));
        accountsPage();
        await refresh();
        expect(phone.local.readRelaySeenAt(band), isNotNull);
        expect(fans.profile['currency'], 'sek');
        expect(fans.prices, {'sng_own': 8000});
        expect(wrong, isEmpty);
      });

      for (final (what, answers) in [
        ('stays off while Stripe does not answer', false),
        ('stays when Stripe names it', true),
      ]) {
        test('a song whose link has no known currency $what', () async {
          await inKronor(withLink);
          final now = open().readBandSettings(band).songRequests;
          await profileSells(now.copyWith(songs: [
            now.songs.first,
            SongEntry(
                id: 'sng_own',
                title: 'Own Song',
                priceMinor: 8000,
                stripe: StripeSongLink(
                    productId: 'prod_s',
                    priceId: 'price_s',
                    paymentLinkId: now.songs.last.stripe!.paymentLinkId,
                    url: now.songs.last.stripe!.url,
                    priceMinor: 8000,
                    title: 'Song')),
          ]));
          accountsPage();
          w.stripe.offline = !answers;
          await refresh();
          expect(fans.prices, {'sng_1': 7000, if (answers) 'sng_own': 8000});
          expect(wrong, isEmpty);
        });
      }

      for (final (what, charges, stays) in [
        ('stays when Stripe names the currency', 'eur', true),
        ('goes when that is another one', 'sek', false),
      ]) {
        test('the page and the account are in euros, and a song of the account '
            'has a link from before currencies were noted: it $what', () async {
          await inKronor(withLink, inside: true);
          await phone.container
              .read(accountsDirectoryProvider.notifier)
              .setActive(uid);
          await pumpEventQueue(times: 60);
          final data = await w.bandData();
          final link = ((data['bandSettings'] as Map)['songRequests']['songs']
              as List).single['stripe'] as Map;
          link.remove('currency');
          await w.bandDoc().set({'bandSettings': data['bandSettings']},
              SetOptions(merge: true));
          await w.bandDoc().update({'bandSettings': data['bandSettings']});
          w.stripe.links[song]!['currency'] = charges;
          await pumpEventQueue(times: 60);
          final accounts = open().readBandSettings(band).songRequests;
          expect(accounts.songs.single.stripe!.currency, isNull);
          accountsPage();
          await phone.stripe.publishSongs(open(), band);
          expect(fans.profile['currency'], 'eur');
          expect(fans.prices, stays ? {'sng_1': 500} : isEmpty);
        });
      }

      test('the profile has no song left: its own come off the page', () async {
        await inKronor(withoutLink);
        final now = open().readBandSettings(band).songRequests;
        await profileSells(now.copyWith(songs: []));
        await phone.stripe.publishSongs(open(), band);
        expect(fans.profile['currency'], 'sek');
        expect(fans.prices, isEmpty);
        expect(wrong, isEmpty);
      });

      test('the profile takes the currency of the account: the song of the '
          'account comes back', () async {
        await inKronor(withLink);
        await takesCurrency('eur');
        await pumpEventQueue(times: 200);
        expect(fans.profile['currency'], 'eur');
        expect(fans.songs, {'sng_1': 'https://buy.stripe.com/$song'});
        expect(fans.prices, {'sng_1': 500});
        expect(wrong, isEmpty);
      });

      group('no message leaves a wrong price when the connection breaks after '
          'it:', () {
        Future<void> amounts() async {
          try {
            await phone.stripe.pageClient(open(), band).updateJar(
                jar: open().readRelayJar(band)!,
                secret: 'secret',
                artistName: 'Neon Foxes',
                stripeLink: open().readTipJar(band));
          } on RelayNetworkException {
            // The artist reads it, and tries again.
          }
        }

        Future<void> follow() => phone.stripe.followTipLink(open(), band);
        Future<void> publish() async {
          try {
            await phone.stripe.publishSongs(open(), band);
          } on RelayNetworkException {
            // As above.
          }
        }

        Future<void> takes(String currency) async {
          try {
            await takesCurrency(currency);
          } on RelayNetworkException {
            // As above.
          }
        }

        Future<void> leave() {
          final app = open();
          return phone.stripe.leavePage(app, band, gone: [
            app.readTipJar(band)!.paymentLinkId,
            ...app.readBandSettings(band).songRequests.stripeLinkTargets.keys,
          ]);
        }

        Future<void> kronorOnEuros() async {
          await inKronor(withLink);
          accountsPage();
        }

        Future<void> kronorOnEurosWithoutTheSong() async {
          await kronorOnEuros();
          final now = open().readBandSettings(band).songRequests;
          await profileSells(now.copyWith(songs: [now.songs.last]));
        }

        Future<void> eurosOnEuros() async {
          await cutOff();
          await signOut();
        }

        Future<void> profileInKronor() => inKronor(withLink);
        Future<void> accountOnKronor() => inKronor(withLink, inside: true);

        for (final (what, to, start, act) in [
          for (final (which, start) in [
            ('', kronorOnEuros),
            (', the song deleted', kronorOnEurosWithoutTheSong),
          ]) ...[
            ('the profile, its tip link$which', 'sek', start, follow),
            ('the profile, its songs$which', 'sek', start, publish),
            ('the profile, the daily refresh$which', 'sek', start, refresh),
            ('the profile, amounts and methods$which', 'sek', start, amounts),
          ],
          ('the profile, a new currency', 'sek', eurosOnEuros,
              () => takes('sek')),
          ('the profile, the old currency', 'eur', profileInKronor,
              () => takes('eur')),
          ('the profile, a disconnect', 'eur', profileInKronor, leave),
          ('the account, its tip link', 'eur', accountOnKronor, follow),
          ('the account, its songs', 'eur', accountOnKronor, publish),
          ('the account, the daily refresh', 'eur', accountOnKronor, refresh),
          ('the account, amounts and methods', 'eur', accountOnKronor, amounts),
        ]) {
          for (final answered in [true, false]) {
            test('$what${answered ? '' : ', the answer lost'}', () async {
              // Until it runs through without a break.
              for (var last = 1;; last++) {
                expect(last, lessThan(12));
                await start();
                var sent = 0;
                watch(() {
                  if (++sent != last) return;
                  fans.offline = true;
                  if (!answered) throw const RelayNetworkException('lost');
                });
                await act();
                await pumpEventQueue(times: 200);
                expect(wrong, isEmpty, reason: 'message $last');
                if (sent < last) {
                  expect(fans.profile['currency'], to);
                  expect(last, greaterThan(2));
                  break;
                }
                fans.offline = false;
                await refresh();
                await pumpEventQueue(times: 200);
                expect(wrong, isEmpty, reason: 'after message $last');
              }
            });
          }
        }
      });
    });

    testWidgets('a link of the account that Stripe says is off does not come '
        'back', (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        await signOut();
        await showOwnLinks();
        w.stripe.links[tip]!['active'] = false;
        w.stripe.links[song]!['active'] = false;
      });
      await disconnectHere(tester);
      expect(shown(), isNull);
      expect(fans.songs['sng_1'], isNull);
    });

    for (final knows in [true, false]) {
      testWidgets('the profile is on another Stripe account, '
          '${knows ? 'and the key of the account is here: its link that is off '
              'does not come back' : 'and nobody can say whether the link of '
              'the account is on: it comes back'}', (tester) async {
        await tester.runAsync(() async {
          await cutOff();
          await signOut();
          await phone.secure.writeApiKey(band, other);
          if (knows) await phone.secure.writeDeviceKey(band, key);
          await phone.local.saveTipJar(
              band, w.jar(w.stripe.addLink(account: 'B')));
          await phone.local.saveBandSettings(
              band,
              BandSettings(
                  songRequests: songs(w.stripe.addLink(account: 'B'))));
          phone.container.invalidate(appStateProvider);
          phone.container.read(appStateProvider);
          await pumpEventQueue();
          await notifier().refreshStripe();
          await phone.stripe.followTipLink(open(), band);
          await phone.stripe.publishSongs(open(), band);
          expect(shown(), isNot(tip));
          w.stripe.links[tip]!['active'] = false;
          w.stripe.links[song]!['active'] = false;
        });
        await disconnectHere(tester);
        expect(shown(), knows ? isNull : tip);
        expect(fans.songs['sng_1'],
            knows ? isNull : 'https://buy.stripe.com/$song');
      });
    }

    testWidgets('live.tips does not answer during a disconnect: a link of the '
        'account that Stripe said is off does not come back later',
        (tester) async {
      late ({String tip, String song}) own;
      await tester.runAsync(() async {
        await cutOff();
        await signOut();
        own = await showOwnLinks();
        w.stripe.links[tip]!['active'] = false;
        w.stripe.links[song]!['active'] = false;
        fans.offline = true;
      });
      await disconnectHere(tester);
      expect(shown(), own.tip);
      await tester.runAsync(() async {
        fans.offline = false;
        await restart();
        await phone.stripe.followTipLink(open(), band, gone: [own.tip]);
      });
      expect(shown(), isNull);
      expect(fans.songs['sng_1'], isNull);
    });

    testWidgets('the account has no link: its own stay on the page until they '
        'are off', (tester) async {
      late ({String tip, String song}) own;
      Future<void> refresh() async {
        await phone.local.clearRelaySeenAt(band);
        await SeenPingService().maybePing(
          store: phone.local,
          accountId: band,
          jar: page,
          secret: 'secret',
          client: phone.stripe.pageClient(open(), band),
          songs: open().readBandSettings(band).songRequests,
          stripeLink: open().readTipJar(band),
        );
      }

      await tester.runAsync(() async {
        await cutOff();
        await accountHasNoLinks();
        await signOut();
        own = await showOwnLinks();
        w.stripe.offline = true;
      });
      await disconnectHere(tester);
      await tester.runAsync(refresh);
      expect(shown(), own.tip);
      expect(fans.songs['sng_1'], 'https://buy.stripe.com/${own.song}');

      // The artist has switched them off in Stripe.
      await tester.runAsync(() async {
        w.stripe.offline = false;
        w.stripe.links[own.tip]!['active'] = false;
        w.stripe.links[own.song]!['active'] = false;
      });
      await tester.tap(find.text('Everything is done'));
      await settle(tester);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      expect(shown(), isNull);
      expect(fans.songs['sng_1'], isNull);
    });

    testWidgets('the account has no link, and Stripe answers: its own leave the '
        'page', (tester) async {
      late ({String tip, String song}) own;
      await tester.runAsync(() async {
        await cutOff();
        await accountHasNoLinks();
        await signOut();
        own = await showOwnLinks();
      });
      await disconnectHere(tester);
      expect([on(own.tip), on(own.song)], [false, false]);
      expect(shown(), isNull);
      expect(fans.songs['sng_1'], isNull);
    });
  });

  group('the profile without an account has nothing left to sell, and the page '
      'keeps only the song of the account:', () {
    /// The profile sells a song of its own for 7 € by Revolut, the account one
    /// by card.
    Future<void> start(WidgetTester tester) async {
      await tester.runAsync(() async {
        await cutOff();
        await signOut();
        await phone.local.saveBandSettings(
            band,
            const BandSettings(
                songRequests: SongRequestSettings(
                    enabled: true,
                    defaultPriceMinor: 700,
                    currency: 'eur',
                    methods: ['revolut'],
                    songs: [SongEntry(id: 'sng_own', title: 'Mine')])));
        phone.container.invalidate(appStateProvider);
        phone.container.read(appStateProvider);
        await pumpEventQueue();
        await phone.stripe.publishSongs(open(), band);
      });
      expect(fans.prices, {'sng_1': 500, 'sng_own': 700});
      expect(fans.requestsConfig!['methods'], ['revolut', 'stripe']);
      await show(tester, const SongRequestsScreen());
    }

    void expectOnlyTheAccounts() {
      expect(fans.requestsConfig!['enabled'], isTrue);
      expect(fans.requestsConfig!['methods'], ['stripe']);
      expect(fans.songs, {'sng_1': 'https://buy.stripe.com/$song'});
      expect(fans.prices, {'sng_1': 500});
    }

    testWidgets('its only song is deleted', (tester) async {
      await start(tester);
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await settle(tester);
      expect(phone.app.band.songRequests.songs, isEmpty);
      // The method is still ticked, and has nothing to pay for.
      expect(fans.songs, {'sng_1': 'https://buy.stripe.com/$song'});
      expect(fans.prices, {'sng_1': 500});
      expect(fans.requestsConfig!['enabled'], isTrue);
      expect(fans.requestsConfig!['methods'], contains('stripe'));
    });

    testWidgets('its only method is unticked', (tester) async {
      await start(tester);
      await tester.tap(find.byWidgetPredicate(
          (widget) => widget is Checkbox && widget.value == true));
      await settle(tester);
      expect(phone.app.band.songRequests.methods, isEmpty);
      expectOnlyTheAccounts();
    });

    testWidgets('a higher price, and no method is ticked', (tester) async {
      await start(tester);
      await tester.runAsync(() async {
        final app = phone.container.read(appStateProvider.notifier);
        await app.saveSongRequests(
            open(),
            band,
            phone.app.band.songRequests
                .copyWith(defaultPriceMinor: 900, methods: []));
        await phone.stripe.publishSongs(open(), band);
      });
      expectOnlyTheAccounts();
    });
  });

  group('each copy changes only its own songs and ways to pay:', () {
    late String own;

    SongEntry linked(String id, String link, [int price = 500]) => SongEntry(
        id: id,
        title: id,
        priceMinor: price,
        stripe: _priced(link, price, 'eur'));

    Future<void> sells(List<SongEntry> songs, List<String> methods) async {
      await phone.local.saveBandSettings(
          band,
          BandSettings(
              songRequests: SongRequestSettings(
                  enabled: true,
                  defaultPriceMinor: 700,
                  currency: 'eur',
                  methods: methods,
                  songs: songs)));
      phone.container.invalidate(appStateProvider);
      phone.container.read(appStateProvider);
      await pumpEventQueue();
      await notifier().refreshStripe();
    }

    /// The account sells "Wonderwall" by card for 5 €, and "Creep" without a card
    /// link for 9 €, by Revolut. The profile has a song of its own for 7 €.
    Future<void> both([Future<void> Function()? leave]) async {
      await cutOff();
      final offer = songs(song);
      final accounts = offer.copyWith(methods: [
        'stripe',
        'revolut'
      ], songs: [
        ...offer.songs,
        const SongEntry(id: 'sng_creep', title: 'Creep', priceMinor: 900),
      ]);
      await w.bandDoc().update(
          {'bandSettings': BandSettings(songRequests: accounts).toJson()});
      await pumpEventQueue(times: 60);
      fans.requestsConfig = requestsConfigWire(accounts, page: page);
      await (leave ?? signOut)();
      own = w.stripe.addLink();
      await sells([linked('sng_own', own, 700)], ['stripe', 'revolut']);
      await phone.stripe.publishSongs(open(), band);
    }

    const accounts = {'sng_1': 500, 'sng_creep': 900};
    void expectAccounts() {
      expect(fans.requestsConfig!['enabled'], isTrue);
      expect({...fans.prices}..remove('sng_own'), accounts);
      expect(fans.songs['sng_1'], 'https://buy.stripe.com/$song');
      expect(fans.requestsConfig!['methods'],
          unorderedEquals(['stripe', 'revolut']));
    }

    testWidgets('the profile saves its songs, and those of the account without '
        'a card link stay', (tester) async {
      await tester.runAsync(both);
      expectAccounts();
      expect(fans.prices['sng_own'], 700);
    });

    testWidgets('the profile sells by card alone, and Revolut stays for the '
        'account', (tester) async {
      await tester.runAsync(() async {
        await both();
        await sells([linked('sng_own', own, 700)], ['stripe']);
        await phone.stripe.publishSongs(open(), band);
      });
      expectAccounts();
    });

    testWidgets('Card goes from the profile: its own song has no card button, '
        'and follows a new price', (tester) async {
      await tester.runAsync(() async {
        await both();
        await sells([linked('sng_own', own, 700)], ['revolut']);
        await phone.stripe.publishSongs(open(), band);
      });
      expectAccounts();
      expect(fans.prices['sng_own'], 700);
      expect(fans.songs['sng_own'], isNull);
      await tester.runAsync(() async {
        await sells(
            [linked('sng_own', own, 700).copyWith(priceMinor: 800)],
            ['revolut']);
        await phone.stripe.publishSongs(open(), band);
      });
      expect(fans.prices['sng_own'], 800);
      expectAccounts();
    });

    testWidgets('the account saves its songs on this device, and the one of the '
        'profile stays', (tester) async {
      await tester.runAsync(() async {
        await both(openWithout);
        await phone.container
            .read(accountsDirectoryProvider.notifier)
            .setActive(uid);
        await pumpEventQueue(times: 60);
        await phone.stripe.publishSongs(open(), band);
      });
      expect(open(), isA<FirestoreRepository>());
      expectAccounts();
      expect(fans.prices['sng_own'], 700);
      expect(fans.songs['sng_own'], 'https://buy.stripe.com/$own');
    });

    testWidgets('requests are switched off in the profile: its own song leaves '
        'the page', (tester) async {
      await tester.runAsync(both);
      await show(tester, const SongRequestsScreen());
      await tester.tap(find.byType(Switch).first);
      await settle(tester);
      expect(phone.app.band.songRequests.enabled, isFalse);
      expect(fans.prices, accounts);
      expectAccounts();
    });

    for (final (what, unreachable) in [
      ('', false),
      (' while Stripe is out of reach', true),
    ]) {
      testWidgets('the profile is deleted$what: its own song leaves the page',
          (tester) async {
        await tester.runAsync(both);
        w.stripe.offline = unreachable;
        await deleteHere(tester);
        expect(fans.prices, accounts);
        expectAccounts();
      });
    }

    for (final playing in [false, true]) {
      testWidgets('the profile gets a new page${playing ? ' during a set' : ''}: '
          'its own song leaves the old one', (tester) async {
        await tester.runAsync(both);
        expect(fans.prices['sng_own'], 700);
        final set = phone.container.read(liveSessionProvider.notifier);
        if (playing) {
          unawaited(set.start(goalMinor: 10000, requestsOpen: true));
          await settle(tester);
        }
        await tester.runAsync(() async {
          // `fans` is the old page alone.
          for (final MapEntry(key: name, value: change)
              in fans.routes.entries.toList()) {
            relay.routes[name] = (args) =>
                args['jarId'] == 'jar_1' ? change(args) : const {'ok': true};
          }
          relay.routes['createJar'] = (_) {
            pages.add('jar_2');
            return const {
              'jarId': 'jar_2',
              'secret': 'secret',
              'tipUrl': 'https://tip.live.tips/t/jar_2',
            };
          };
          await phone.stripe.replaceTipPage(open(), band,
              phone.container.read(relayClientProvider));
          await pumpEventQueue(times: 200);
        });
        await settle(tester);
        expect(open().readRelayJar(band)!.jarId, 'jar_2');
        expect(pages, {'jar_1', 'jar_2'});
        expect(fans.prices, accounts);
        expectAccounts();
        if (playing) {
          unawaited(set.stop());
          await settle(tester);
        }
      });
    }

    testWidgets('the old page is out of reach until the profile is deleted: its '
        'own song leaves that one, too', (tester) async {
      await tester.runAsync(both);
      final set = phone.container.read(liveSessionProvider.notifier);
      unawaited(set.start(goalMinor: 10000, requestsOpen: true));
      await settle(tester);
      var down = true;
      await tester.runAsync(() async {
        // `fans` is the old page alone.
        for (final MapEntry(key: name, value: change)
            in fans.routes.entries.toList()) {
          relay.routes[name] = (args) {
            if (args['jarId'] != 'jar_1') return const {'ok': true};
            if (down) throw const RelayNetworkException('down');
            return change(args);
          };
        }
        relay.routes['createJar'] = (_) => const {
              'jarId': 'jar_2',
              'secret': 'secret',
              'tipUrl': 'https://tip.live.tips/t/jar_2',
            };
        await phone.stripe.replaceTipPage(
            open(), band, phone.container.read(relayClientProvider));
        await pumpEventQueue(times: 200);
      });
      await settle(tester);
      unawaited(set.stop());
      await settle(tester);
      expect(phone.local.readOldTipPages().single.jarId, 'jar_1');
      expect(fans.prices['sng_own'], 700);
      down = false;
      await deleteHere(tester);
      expect(fans.prices, accounts);
      expectAccounts();
      expect(pages, contains('jar_1'));
      expect(phone.local.readOldTipPages(), isEmpty);
    });

    for (final (what, giveUp) in <(String, Future<void> Function(WidgetRef))>[
      (
        'its last way to pay is removed',
        (ref) async {
          await changeRelayMethod(ref, phone.app, open(),
              method: TipMethod.revolut,
              value: null,
              language: 'en',
              retires: true);
        }
      ),
      (
        '"Delete tip page"',
        (ref) async {
          await phone.local
              .saveRelayJar(band, page.copyWith(revolutUsername: ''));
          expect(await deleteTipPage(ref, phone.app, open()), isTrue);
        }
      ),
    ]) {
      testWidgets('the profile gives up its page, $what: its own song leaves the '
          'page', (tester) async {
        await tester.runAsync(both);
        late WidgetRef ref;
        await show(tester, Consumer(builder: (_, it, _) {
          ref = it;
          return const SizedBox();
        }));
        await tester.runAsync(() => giveUp(ref));
        await settle(tester);
        expect(open().readRelayJar(band), isNull);
        expect(pages, {'jar_1'});
        expect(fans.prices, accounts);
        expectAccounts();
      });
    }

    testWidgets('a profile that was never on Stripe is deleted: its own song '
        'leaves the page', (tester) async {
      await tester.runAsync(() async {
        await both();
        await phone.local.clearTipJar(band);
        await phone.secure.deleteApiKey(band);
        await sells(
            const [SongEntry(id: 'sng_own', title: 'Mine')], ['revolut']);
        await phone.stripe.publishSongs(open(), band);
      });
      expect(fans.prices['sng_own'], 700);
      await deleteHere(tester);
      expect(fans.prices, accounts);
      expectAccounts();
    });
  });

  /// Which copy sells a song, how fans pay in each copy, which copy changes, and
  /// what an older version of the app noted. After every step the page is
  /// compared with what the two copies sell.
  group('whatever a copy changes, the page has the songs of both, and each can be '
      'paid for:', () {
    const x = 'sng_x', accounts = 'sng_accounts', profiles = 'sng_profiles';
    const ways = [
      ['stripe'],
      ['revolut'],
      ['stripe', 'revolut'],
    ];

    SongRequestSettings sells(Map<String, (int, String)> songs, List<String> by,
            {bool on = true}) =>
        SongRequestSettings(
            enabled: on,
            defaultPriceMinor: 600,
            currency: 'eur',
            methods: by,
            songs: [
              for (final MapEntry(key: id, value: (price, link))
                  in songs.entries)
                SongEntry(
                    id: id,
                    title: id,
                    priceMinor: price,
                    stripe: _priced(link, price, 'eur')),
            ]);

    /// What a page shows for [requests]: the price and the card link of each song.
    Map<String, (int, String?)> shownFor(SongRequestSettings requests) {
      final config = requestsConfigWire(requests, page: page);
      return {
        if (config['enabled'] == true)
          for (final song in (config['songs'] as List).cast<Map>())
            song['id'] as String: (
              song['priceMinor'] as int,
              (config['methods'] as List).contains('stripe')
                  ? song['stripeUrl'] as String?
                  : null
            ),
      };
    }

    late SongRequestSettings account;

    /// [missing] are songs that may not be there, although a copy sells them.
    void check(String step, {Set<String> missing = const {}}) {
      final config = fans.requestsConfig!;
      final methods = (config['methods'] as List).cast<String>();
      final reason = '$step: $config';
      // Without the links that the account does not use any more.
      final profile = without().readBandSettings(band).songRequests;
      final sold = [shownFor(account), shownFor(profile)];
      final shows = config['enabled'] == true ? fans.prices : const {};
      for (final MapEntry(key: id, value: price) in shows.entries) {
        final link = methods.contains('stripe') ? fans.songs[id] : null;
        expect(
            methods.any((method) => method != 'stripe') ||
                link != null,
            isTrue,
            reason: 'nobody can pay for $id. $reason');
        expect(
            sold.any((songs) =>
                songs[id]?.$1 == price &&
                (link == null || songs[id]!.$2 == link)),
            isTrue,
            reason: 'nobody sells $id like that. $reason');
        if (link != null) {
          expect(on(link.split('/').last), isTrue, reason: '$id $reason');
        }
      }
      for (final id in {for (final songs in sold) ...songs.keys}) {
        if (missing.contains(id)) continue;
        expect(shows.keys, contains(id), reason: 'missing: $id. $reason');
      }
    }

    Future<void> save(SongRequestSettings requests) async {
      await phone.local
          .saveBandSettings(band, BandSettings(songRequests: requests));
      phone.container.invalidate(appStateProvider);
      phone.container.read(appStateProvider);
      await pumpEventQueue();
    }

    Future<void> saveInAccount(SongRequestSettings requests) async {
      account = requests;
      await w.bandDoc().update(
          {'bandSettings': BandSettings(songRequests: requests).toJson()});
      await pumpEventQueue();
    }

    Future<void> openAccount() async {
      await phone.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(uid);
      await pumpEventQueue();
      expect(open(), isA<FirestoreRepository>());
    }

    Future<void> publish() => phone.stripe.publishSongs(open(), band);

    /// An older version told the page and noted neither its songs nor what else
    /// than links the account sells. This one is started for the first time.
    Future<void> updated() async {
      final configs = [
        for (final requests in [
          without().readBandSettings(band).songRequests,
          account,
        ])
          requestsConfigWire(requests, page: page),
      ];
      fans.requestsConfig = {
        ...configs.last,
        'methods': {
          for (final config in configs) ...config['methods'] as List,
        }.toList(),
        'songs': {
          for (final config in configs)
            for (final song in (config['songs'] as List).cast<Map>())
              song['id']: {
                ...song,
                if (!(config['methods'] as List).contains('stripe'))
                  'stripeUrl': null,
              }..removeWhere((_, value) => value == null),
        }.values.toList(),
      };
      const key = 'account_copy_v1_$band';
      final copies = jsonDecode(phone.local.prefs.getString(key)!) as Map;
      for (final copy in copies.values) {
        (copy as Map).remove('offer');
      }
      await phone.local.prefs.setString(key, jsonEncode(copies));
      await phone.local.prefs.remove('own_page_songs_v1_$band');
      await phone.local.noteOldCopies();
      await restart();
      await notifier().switchAccount(band);
      await pumpEventQueue();
    }

    /// Both sell by Revolut, and the page has the songs of both.
    Future<void> byRevolut(Map<String, (int, String)> inAccount,
        Map<String, (int, String)> inProfile,
        {bool signedIn = false}) async {
      await cutOff();
      await saveInAccount(sells(inAccount, ['revolut']));
      fans.requestsConfig = requestsConfigWire(account, page: page);
      signedIn ? await openWithout() : await signOut();
      await save(sells(inProfile, ['revolut']));
      await publish();
      check('start');
    }

    /// Another device saves the songs of the account.
    Future<void> elsewhere(SongRequestSettings requests) async {
      await saveInAccount(requests);
      fans.requestsConfig = requestsConfigWire(requests, page: page);
    }

    test('the account goes off, and the song of the profile can still be paid '
        'for', () async {
      await byRevolut({accounts: (900, 'a')}, {profiles: (700, 'b')},
          signedIn: true);
      await openAccount();
      await saveInAccount(account.copyWith(enabled: false));
      await publish();
      expect(fans.prices, {profiles: 700});
      expect(fans.requestsConfig!['methods'], ['revolut']);
    });

    test('the profile sold the song first, then the account, too: it stays when '
        'the profile goes off', () async {
      await byRevolut({}, {x: (900, 'a')}, signedIn: true);
      await openAccount();
      await saveInAccount(sells({x: (900, 'b')}, ['revolut']));
      await publish();
      await openWithout();
      await save(sells({x: (900, 'a')}, ['revolut'], on: false));
      await publish();
      expect(fans.prices, {x: 900});
      expect(fans.requestsConfig!['methods'], ['revolut']);
      check('off');
    });

    test('another device gave the account Revolut and a song: they stay when the '
        'profile goes off', () async {
      await byRevolut({}, {profiles: (700, 'b')});
      await elsewhere(sells({accounts: (900, 'a')}, ['revolut']));
      await save(sells({}, ['revolut'], on: false));
      await publish();
      expect(fans.prices, {accounts: 900});
      expect(fans.requestsConfig!['methods'], ['revolut']);
    });

    for (final (what, now, left) in [
      ('has a new price for the song', 1200, {x: 1200}),
      ('has deleted the song', null, {accounts: 900}),
    ]) {
      test('the account $what since: the old one does not come back after the '
          "profile's", () async {
        await byRevolut({x: (900, 'a'), accounts: (900, 'c')}, {});
        await elsewhere(sells(
            now == null ? {accounts: (900, 'c')} : {x: (now, 'a')},
            ['revolut']));
        final mine = sells({x: (700, w.stripe.addLink())}, ['stripe']);
        await save(mine);
        await publish();
        expect(fans.prices[x], 700);
        await save(mine.copyWith(enabled: false));
        await publish();
        expect(fans.prices, left);
        check('off');
      });
    }

    for (final (what, arrives) in [('message', false), ('answer', true)]) {
      test('the $what about a new price is lost, and the account raises its own, '
          'too: the old one does not come back after the profile', () async {
        await byRevolut({x: (900, 'a'), accounts: (900, 'c')}, {x: (900, 'b')});
        await save(sells({x: (1200, 'b')}, ['revolut']));
        final change = fans.routes['setJarRequests']!;
        relay.routes['setJarRequests'] = (args) {
          if (arrives) change(args);
          throw const RelayNetworkException('lost');
        };
        await expectLater(publish(), throwsA(isA<RelayNetworkException>()));
        relay.routes['setJarRequests'] = change;
        await elsewhere(sells(
            {accounts: (900, 'c'), x: (1200, 'a')}, ['revolut']));
        await save(sells({x: (1200, 'b')}, ['revolut'], on: false));
        await publish();
        expect(fans.prices, {x: 1200, accounts: 900});
        check('off');
      });
    }

    /// The artist takes Revolut off the page in the copy that is open.
    Future<void> withoutRevolut() async {
      await phone.stripe.changeTipPage(open(), band, (now, secret, link) async {
        final bare = RelayJar(
            jarId: now!.jarId,
            tipUrl: now.tipUrl,
            artistName: now.artistName,
            currency: now.currency,
            createdAtMs: now.createdAtMs);
        await phone.stripe.pageClient(open(), band).updateJar(
            jar: bare,
            secret: secret,
            artistName: now.artistName,
            stripeLink: link);
        await notifier().updateRelayJarLocal(open(), band, bare);
      });
      await pumpEventQueue();
      expect(fans.profile['methods'], isNot(contains('revolutUsername')));
    }

    for (final on in [true, false]) {
      test('the account, requests ${on ? 'on' : 'off'}, takes Revolut off the '
          "page: the profile's song that has only that goes", () async {
        await byRevolut({}, {profiles: (700, 'b')}, signedIn: true);
        await openAccount();
        await saveInAccount(
            sells({accounts: (900, song)}, ['stripe', 'revolut'], on: on));
        await publish();
        expect(fans.prices[profiles], 700);
        await withoutRevolut();
        expect(fans.requestsConfig!['enabled'], on);
        if (!on) return;
        expect(fans.requestsConfig!['methods'], ['stripe']);
        expect(fans.prices, {accounts: 900});
      });

      test('the profile, requests ${on ? 'on' : 'off'}, takes Revolut off the '
          "page: the account's song that has only that goes", () async {
        await byRevolut({accounts: (900, 'a')},
            {profiles: (700, w.stripe.addLink())});
        await save(sells({profiles: (700, w.stripe.addLink())},
            ['stripe', 'revolut'], on: on));
        await publish();
        expect(fans.prices[accounts], 900);
        await withoutRevolut();
        expect(fans.requestsConfig!['enabled'], on);
        if (!on) return;
        expect(fans.requestsConfig!['methods'], ['stripe']);
        expect(fans.prices, {profiles: 700});
      });
    }

    test('the profile goes off, and has no Revolut itself: the account sells by '
        'it as before', () async {
      await byRevolut({accounts: (900, 'a')}, {profiles: (700, 'b')});
      await phone.local.saveRelayJar(
          band,
          const RelayJar(
              jarId: 'jar_1',
              tipUrl: 'https://tip.live.tips/t/jar_1',
              artistName: 'Neon Foxes',
              currency: 'eur',
              monzoUsername: 'foxes',
              createdAtMs: 1));
      await save(sells({}, ['revolut'], on: false));
      await publish();
      expect(fans.prices, {accounts: 900});
      check('off');
    });

    test('right after the update the profile deletes a song of its own: it goes',
        () async {
      await byRevolut({accounts: (900, 'a')}, {profiles: (700, 'b')});
      await updated();
      expect(fans.prices, {profiles: 700, accounts: 900});
      await save(sells({}, ['revolut']));
      await publish();
      expect(fans.prices, {accounts: 900});
    });

    test('right after the update nobody can know that the account sells the song '
        'of the profile, too: it goes, and comes back with the account',
        () async {
      await byRevolut({x: (900, 'a'), accounts: (900, 'c')}, {x: (900, 'b')});
      await updated();
      await save(sells({x: (900, 'b')}, ['revolut'], on: false));
      await publish();
      expect(fans.prices, {accounts: 900});
      await elsewhere(account);
      expect(fans.prices, {x: 900, accounts: 900});
      await publish();
      expect(fans.prices, {x: 900, accounts: 900});
    });

    for (final signedIn in [true, false]) {
      test('the two copies change in turns, the account is signed '
          '${signedIn ? 'in' : 'out'}', () async {
        for (var seed = 0; seed < 40; seed++) {
          final chance = Random(seed);
          await cutOff();
          final links = <String, String>{};
          SongRequestSettings any(bool ofAccount) => sells({
                for (final id in [x, 'sng_y', ofAccount ? accounts : profiles])
                  if (chance.nextInt(3) > 0)
                    if (500 + 200 * chance.nextInt(2) case final price)
                      id: (
                        price,
                        // The profile can have one that the account uses.
                        (chance.nextInt(3) == 0 &&
                                    phone.local.accountCopy(band).spares(
                                        links['$id $price true'] ?? '')
                                ? links['$id $price true']
                                : null) ??
                            (links['$id $price $ofAccount'] ??=
                                w.stripe.addLink()),
                      ),
              }, ways[chance.nextInt(3)],
                  on: chance.nextInt(5) > 0);
          await saveInAccount(any(true));
          fans.requestsConfig = requestsConfigWire(account, page: page);
          signedIn ? await openWithout() : await signOut();
          await save(any(false));
          await publish();
          final steps = StringBuffer('seed $seed');
          check('$steps');
          // The profile's songs, once another device has written the page.
          var away = false;
          for (var step = 0; step < 8; step++) {
            final who = chance.nextInt(signedIn ? 3 : 2);
            if (who == 0) {
              if (open() is FirestoreRepository) await openWithout();
              await save(any(false));
              await publish();
              away = false;
              steps.write('; profile');
            } else if (who == 1) {
              await saveInAccount(any(true));
              final config = requestsConfigWire(account, page: page);
              fans.requestsConfig = shownFor(account).isEmpty
                  ? kNoSongsWire
                  : config;
              away = true;
              steps.write('; elsewhere');
            } else {
              await openAccount();
              await saveInAccount(any(true));
              await publish();
              steps.write('; account');
            }
            steps.write(' ${fans.requestsConfig}');
            check('$steps', missing: {
              if (away)
                ...shownFor(without().readBandSettings(band).songRequests).keys,
            });
          }
        }
      });
    }

    for (final (who, inAccount, here) in [
      ('the profile', false, true),
      ('the account on this device', true, true),
      ('the account on another device', true, false),
    ]) {
      for (final old in [false, true]) {
        for (final (what, both, same, shared) in [
          ('only the account sells the song', null, false, false),
          ('only the profile sells the song', false, false, false),
          ('both sell the song for one price', true, true, false),
          ('both sell the song for two prices', true, false, false),
          ('both sell the song with one link', true, true, true),
        ]) {
          test('$who changes, $what${old ? ', notes of an older version' : ''}',
              () async {
            for (final by in ways) {
              for (final profileBy in ways) {
                if (shared &&
                    !(by.contains('stripe') && profileBy.contains('stripe'))) {
                  continue;
                }
                await cutOff();
                String link() => w.stripe.addLink();
                final forX = link();
                final all = sells({
                  accounts: (900, link()),
                  if (both != false) x: (500, forX),
                }, by);
                final mine = sells({
                  profiles: (700, link()),
                  if (both != null)
                    x: (same ? 500 : 800, shared ? forX : link()),
                }, profileBy);
                await saveInAccount(all);
                fans.requestsConfig = requestsConfigWire(all, page: page);
                here && inAccount ? await openWithout() : await signOut();
                await save(mine);
                final run = 'account by $by, profile by $profileBy';
                if (old) {
                  await updated();
                } else {
                  await publish();
                }
                check('$run, start');
                if (here && inAccount) await openAccount();
                for (final (change, to) in <(
                  String,
                  SongRequestSettings Function(SongRequestSettings)
                )>[
                  ('without card', (all) => all.copyWith(
                      methods: [...all.methods]..remove('stripe'))),
                  ('as before', (all) => all),
                  ('without Revolut', (all) => all.copyWith(
                      methods: [...all.methods]..remove('revolut'))),
                  ('as before', (all) => all),
                  ('without the song', (all) => all.copyWith(songs: [
                        for (final song in all.songs)
                          if (song.id != x) song,
                      ])),
                  ('as before', (all) => all),
                  ('off', (all) => all.copyWith(enabled: false)),
                  ('as before', (all) => all),
                ]) {
                  final step = '$run, $change';
                  if (!inAccount) {
                    await save(to(mine));
                    await publish();
                    // Nobody can know whether the account sells it, too.
                    check(step, missing: {
                      if (old && both == true && !by.contains('stripe')) x,
                    });
                    continue;
                  }
                  await saveInAccount(to(all));
                  if (here) {
                    await publish();
                    check(step);
                    continue;
                  }
                  fans.requestsConfig =
                      requestsConfigWire(account, page: page);
                  if (account.enabled == false) {
                    fans.requestsConfig = kNoSongsWire;
                  }
                  check('$step, before the profile was opened',
                      missing: shownFor(mine).keys.toSet());
                  await publish();
                  check('$step, then the profile');
                }
              }
            }
          });
        }
      }
    }
  });

  group('the page gets the same messages as ever:', () {
    Future<List<String>> messages() async {
      relay.calls.clear();
      await phone.stripe.followTipLink(open(), band);
      await phone.stripe.publishSongs(open(), band);
      await phone.local.clearRelaySeenAt(band);
      await SeenPingService().maybePing(
        store: phone.local,
        accountId: band,
        jar: open().readRelayJar(band)!,
        secret: 'secret',
        client: phone.stripe.pageClient(open(), band),
        songs: open().readBandSettings(band).songRequests,
        stripeLink: open().readTipJar(band),
      );
      await pumpEventQueue(times: 200);
      return [
        for (final call in relay.calls)
          if (call.name == 'updateJarProfile')
            '${(call.args['profile'] as Map)['currency']} '
                '${((call.args['profile'] as Map)['methods'] as Map)['stripeUrl']}'
          else if (call.name == 'setJarRequests')
            jsonEncode(call.args['config']),
      ];
    }

    /// The song of the account stays as it is on the page, [priced] on its own.
    List<String> expected({bool priced = false}) {
      final link = 'eur ${w.jar(tip).url}';
      final config = requestsConfigWire(songs(song), page: page);
      final offer = jsonEncode({
        ...config,
        'songs': [
          for (final song in config['songs'] as List)
            {...song as Map, if (priced) 'priceMinor': 500},
        ],
      });
      return [link, link, offer, link, offer];
    }

    test('one currency on both sides', () async {
      await cutOff();
      expect(await messages(), expected());
      await signOut();
      expect(await messages(), expected(priced: true));
    });

    test('one currency on both sides, then the profile changes its own',
        () async {
      await cutOff();
      await signOut();
      relay.calls.clear();
      await phone.stripe.saveDetails(
          name: 'Neon Foxes', currency: 'sek', thankYouMessage: 'Thanks');
      await pumpEventQueue(times: 200);
      final first = relay.calls
          .where((call) => call.name != 'claimJar')
          .take(2)
          .toList();
      expect([for (final call in first) call.name],
          ['setJarRequests', 'updateJarProfile']);
      expect(first.first.args['config'], kNoSongsWire);
    });

    test('an ordinary band', () async {
      await cutOff();
      await signOut();
      await phone.local.forgetInAccount(uid, band);
      await phone.local.clearCloudUploadPending();
      expect(phone.stripe.pageClient(open(), band).runtimeType, RelayClient);
      expect(await messages(), expected());
    });
  });

  group('the move goes on after a disconnect in the profile without an account:',
      () {
    /// As the next start of the app does it.
    Future<void> moveGoesOn() async {
      await CloudMigrator(local: phone.local, secure: phone.secure, db: w.db)
          .uploadLocalBands(uid);
      expect(phone.local.readAccountsRegistry()!.accounts, isEmpty);
      await phone.local.saveAccountsDirectory(
          phone.local.readAccountsDirectory()!.withActive(uid));
      await restart();
      await pumpEventQueue(times: 60);
    }

    Future<void> expectAccountKept() async {
      expect(await phone.secure.readDeviceKey(band), key);
      final data = await w.bandData();
      expect((data['tipJar'] as Map)['paymentLinkId'], tip);
      final kept = BandSettings.fromJson(
              (data['bandSettings'] as Map).cast<String, dynamic>())
          .songRequests;
      expect(kept.songs.single.stripe?.paymentLinkId, song);
      expect([on(tip), on(song)], [true, true]);
    }

    testWidgets('the account keeps its key and the links of its songs',
        (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        await openWithout();
      });
      await disconnectHere(tester);
      expect(await tester.runAsync(() => phone.secure.readApiKey(band)), isNull);
      await tester.runAsync(moveGoesOn);
      await tester.runAsync(expectAccountKept);
    });

    test('the account keeps the links that another device gave it', () async {
      await cutOff();
      await openWithout();
      final fresh = (tip: w.stripe.addLink(), song: w.stripe.addLink());
      final before = (await w.bandData())['bandSettings'] as Map;
      expect(before, isNotEmpty);
      // While this device was not listening.
      await phone.container.read(signOutProvider)();
      await w.bandDoc().update({
        'tipJar': w.jar(fresh.tip).toJson(),
        'bandSettings':
            BandSettings(songRequests: songs(fresh.song)).toJson(),
      });
      await phone.local.saveCloudUploadPending(uid, [band, 'acc_second']);
      expect(phone.local.readTipJar(band)?.paymentLinkId, tip);
      await CloudMigrator(local: phone.local, secure: phone.secure, db: w.db)
          .uploadLocalBands(uid);
      final data = await w.bandData();
      expect((data['tipJar'] as Map)['paymentLinkId'], fresh.tip);
      expect(
          BandSettings.fromJson(
                  (data['bandSettings'] as Map).cast<String, dynamic>())
              .songRequests
              .songs
              .single
              .stripe
              ?.paymentLinkId,
          fresh.song);
    });

    test('also when the app was closed during the disconnect', () async {
      await cutOff();
      await openWithout();
      final own = w.stripe.addLink();
      await phone.local.saveTipJar(band, w.jar(own));
      phone.container.invalidate(appStateProvider);
      final cleanUp = await phone.stripe.cleanUpFor(band, data: without());
      await phone.container
          .read(stripeLeftoversProvider.notifier)
          .begin(StripeLeaving.disconnect, [cleanUp]);
      cleanUp.requests?.close();
      await restart();
      await phone.container.read(stripeLeftoversProvider.notifier).show();
      await pumpEventQueue(times: 200);
      expect(phone.local.readTipJar(band), isNull);
      expect(on(own), isFalse);
      await moveGoesOn();
      await expectAccountKept();
    });
  });

  group('links made in the profile after the move stopped go into the account:',
      () {
    for (final (how, stops) in <(String, Future<void> Function())>[
      (
        'it stops once more right before the band is sent',
        () => phone.local.noteSending(uid, band),
      ),
      (
        'an older version began the move',
        () async {
          await phone.local.forgetInAccount(uid, band);
          await phone.local.noteInAccount(uid, band);
          await phone.local.noteOldCopies();
        },
      ),
    ]) {
      test(how, () async {
        await cutOff();
        await accountHasNoLinks();
        await openWithout();
        final own = await ownLinks();
        await stops();
        expect(phone.local.accountCopy(band).inDoubt(own.tip), isTrue);
        await CloudMigrator(local: phone.local, secure: phone.secure, db: w.db)
            .uploadLocalBands(uid);
        final data = await w.bandData();
        expect((data['tipJar'] as Map?)?['paymentLinkId'], own.tip);
        expect(
            BandSettings.fromJson(
                    (data['bandSettings'] as Map).cast<String, dynamic>())
                .songRequests
                .songs
                .single
                .stripe
                ?.paymentLinkId,
            own.song);
      });
    }

    test('not one that the account has let go of', () async {
      await cutOff();
      await openWithout();
      await phone.container.read(signOutProvider)();
      await w.bandDoc().update({'tipJar': FieldValue.delete()});
      expect(phone.local.accountCopy(band).uses, contains(tip));
      expect(phone.local.readTipJar(band)?.paymentLinkId, tip);
      await CloudMigrator(local: phone.local, secure: phone.secure, db: w.db)
          .uploadLocalBands(uid);
      expect((await w.bandData())['tipJar'], isNull);
    });

    test('and the note of the account names the links it has, not those that '
        'stayed behind', () async {
      await cutOff();
      await openWithout();
      await phone.container.read(signOutProvider)();
      final fresh = (tip: w.stripe.addLink(), song: w.stripe.addLink());
      await w.bandDoc().update({
        'tipJar': w.jar(fresh.tip).toJson(),
        'bandSettings': BandSettings(songRequests: songs(fresh.song)).toJson(),
      });
      await move();
      final copy = phone.local.accountCopy(band);
      expect(copy.tipJar?.paymentLinkId, fresh.tip);
      expect(copy.songLinks['sng_1']?.paymentLinkId, fresh.song);
      expect([copy.spares(fresh.tip), copy.spares(fresh.song)], [true, true]);
    });
  });

  group('an older version began the move, and another device disconnected '
      'Stripe in the account since:', () {
    Future<void> start({bool off = true}) async {
      await cutOff();
      await openWithout();
      // An older version did not note what it had sent.
      for (final base in const ['account_copy_v1', 'sent_details_v1']) {
        await phone.local.prefs.remove('${base}_$band');
      }
      final data = await w.bandData();
      final settings = data['bandSettings'] as Map;
      ((settings['songRequests'] as Map)['songs'] as List)
          .cast<Map>()
          .single
          .remove('stripe');
      await w.bandDoc().update({
        'tipJar': FieldValue.delete(),
        'stripeConnection': FieldValue.delete(),
        'bandSettings': settings,
      });
      if (off) {
        w.stripe.links[tip]!['active'] = false;
        w.stripe.links[song]!['active'] = false;
      }
      await phone.local.prefs.setString(
          'cloud_upload_pending_v1',
          jsonEncode({
            'uid': uid,
            'bandIds': [band],
          }));
    }

    CloudMigrator migrator() => CloudMigrator(
        local: phone.local,
        secure: phone.secure,
        db: w.db,
        linkOn: phone.stripe.linkOn);

    Future<void> expectLinks({required bool there}) async {
      expect(phone.local.hasBand(band), isFalse);
      final data = await w.bandData();
      expect((data['tipJar'] as Map?)?['paymentLinkId'], there ? tip : isNull);
      expect(
          BandSettings.fromJson(
                  (data['bandSettings'] as Map).cast<String, dynamic>())
              .songRequests
              .songs
              .single
              .stripe
              ?.paymentLinkId,
          there ? song : isNull);
    }

    test('the account does not get the links that are off', () async {
      await start();
      await migrator().uploadLocalBands(uid);
      await expectLinks(there: false);
    });

    test('it gets them while they are on', () async {
      await start(off: false);
      await migrator().uploadLocalBands(uid);
      await expectLinks(there: true);
    });

    test('it gets them when Stripe does not answer', () async {
      await start();
      w.stripe.offline = true;
      await migrator().uploadLocalBands(uid);
      await expectLinks(there: true);
    });

    test('"Save your profile" does not bring them back either', () async {
      await start();
      await phone.local.noteOldCopies();
      await phone.local.endCloudUpload(uid);
      const save = ProfileSaveRecord(uid: uid, step: SaveStep.move);
      await phone.local.saveProfileSave(save);
      await migrator().saveProfiles(save,
          ready: () async => true, signedIn: () => true, open: (_) async {});
      await expectLinks(there: false);
    });
  });

  testWidgets('a disconnect in the account leaves the list of the profile '
      'without an account', (tester) async {
    late String own;
    await tester.runAsync(() async {
      await cutOff();
      await openWithout();
      own = w.stripe.addLink();
      await haveSongs({'sng_1': song, 'sng_2': own});
      await openWithout();
      w.stripe.offline = true;
    });
    await disconnectHere(tester);
    expect(cleanUp, findsOneWidget);
    List<String> listed() => [
          for (final kept in phone.local.readStripeLeftovers())
            for (final link in kept.left.linkList) link.id,
        ];
    expect(listed(), [own]);
    await tester.runAsync(() async {
      w.stripe.offline = false;
      await phone.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(uid);
      await pumpEventQueue(times: 60);
      final cleanUp = await phone.stripe.cleanUpFor(band);
      final leftovers = phone.container.read(stripeLeftoversProvider.notifier);
      final attempt =
          await leftovers.begin(StripeLeaving.disconnect, [cleanUp]);
      expect(listed(), containsAll([own, tip]));
      await leftovers.narrow(attempt, await cleanUp.runAfterwards());
      await leftovers.confirm(attempt);
      await leftovers.unclear(attempt, ask: false);
    });
    expect([on(tip), on(own)], [false, true]);
    expect(listed(), [own]);
  });

  testWidgets('a list with old links and links the account may use says which '
      'are which', (tester) async {
    late String own;
    await tester.runAsync(() async {
      await cutOff(through: _Refuses('unavailable'));
      await openWithout();
      own = w.stripe.addLink();
      await haveSongs({'sng_1': song, 'sng_2': own});
      await openWithout();
      w.stripe.offline = true;
    });
    await disconnectHere(tester);
    expect(cleanUp, findsOneWidget);
    expect(find.text(_t('stripe.warn.left_maybe_title')), findsOneWidget);
    expect(find.text(_t('stripe.warn.left_maybe_there_mixed')), findsOneWidget);
    expect(find.text('Is it there? Leave the links on and tap "Everything is '
        'done".'), findsNothing);
    double at(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(at(_t('stripe.warn.left_body_links')), lessThan(at('Request — sng_2')));
    expect(at('Request — sng_2'), lessThan(at(_t('stripe.warn.left_maybe_title'))));
    expect(at(_t('stripe.warn.left_maybe_title')), lessThan(at('Request — sng_1')));
  });

  testWidgets('a list in doubt goes once the account is known to use the links',
      (tester) async {
    await tester.runAsync(() async {
      await cutOff();
      await signOut();
      await phone.local.keepStripeLeftovers(KeptLeftovers(
          tip,
          StripeLeftovers.listing(bandName: 'Neon Foxes', linkList: [
            StripeLeftLink(tip, inAccount: true),
            StripeLeftLink(song, song: 'Wonderwall', inAccount: true),
          ]),
          uid: null));
      await phone.local.noteAccountCopy(uid, band,
          tipJar: w.jar(tip),
          links: [tip, song],
          page: 'jar_1',
          confirmed: true);
    });
    expect(phone.local.readStripeLeftovers(), isEmpty);
  });

  test('a move that an older version began: every band of it is in doubt '
      'before any is sent', () async {
    await cutOff(arrives: false);
    final secondTip = w.stripe.addLink();
    final replaced = w.stripe.addLink();
    await phone.local.saveTipJar('acc_second', w.jar(secondTip));
    await phone.local.saveStripeDeviceState(
        'acc_second',
        phone.local
            .readStripeDeviceState('acc_second')
            .copyWith(replacedLinks: [replaced]));
    for (final id in [band, 'acc_second']) {
      await phone.local.forgetInAccount(uid, id);
    }
    await phone.local.prefs.setString(
        'cloud_upload_pending_v1',
        jsonEncode({
          'uid': uid,
          'bandIds': [band, 'acc_second'],
        }));
    // It stops again before it gets to the second one.
    await move(through: _Refuses('unavailable'));
    final copy = phone.local.accountCopy('acc_second');
    expect(copy.exists, isTrue);
    expect([copy.inDoubt(secondTip), copy.inDoubt(replaced)], [true, true]);
    expect(copy.spares(w.stripe.addLink()), isFalse,
        reason: 'made since, so it is its own');
  });
}
