import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/suggested_amounts.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/fan_view/fan_frame.dart';
import 'package:live_tips/features/fan_view/fan_view_page.dart';
import 'package:live_tips/features/fan_view/fan_view_screen.dart';
import 'package:live_tips/features/first_start/choose_way_screen.dart';
import 'package:live_tips/features/first_start/qr_ready_screen.dart';
import 'package:live_tips/features/first_start/way_field_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/suggested_amounts_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_form.dart';
import 'package:live_tips/features/tip_page/tip_page_screen.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/ended_account.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/onboarding_draft.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart' show fakeKey;

const _link = TipJar(
  productId: 'prod_1',
  priceId: 'price_1',
  paymentLinkId: 'plink_1',
  url: 'https://buy.stripe.com/test_own',
  currency: 'eur',
  displayName: 'The Midnight Foxes',
  livemode: false,
  thankYouMessage: 'Cheers!',
);

/// A page for cards alone.
const _page = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://tip.live.tips/t/jar_1',
  artistName: 'The Midnight Foxes',
  currency: 'eur',
  createdAtMs: 1,
);
final _withRevolut = _page.copyWith(revolutUsername: 'foxy');
final _amounts =
    SuggestedAmounts(currency: 'eur', amounts: const [250, 700, 1500]);
const _other = 'acc_other';

const _off = BandSettings(qrMode: QrMode.stripe);

/// Answers once [late] is over.
class _LateCallables extends FakeCallables {
  _LateCallables(this.late, super.routes);

  final Future<void>? late;

  @override
  Future<Map<String, dynamic>> call(
      String name, Map<String, dynamic> args) async {
    await late;
    return super.call(name, args);
  }
}

/// TIP-161: an artist who takes only cards has a page of live.tips when they
/// want one.
void main() {
  late LocalStore store;
  late FakeCallables calls;

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
  AppState app(WidgetTester tester) => container(tester).read(appStateProvider);

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    TipJar? link = _link,
    RelayJar? page,
    BandSettings band = const BandSettings(),
    ArtistKind kind = ArtistKind.signedIn,
    NewFlow release = NewFlow.everyone,
    Map<String, Map<String, dynamic> Function(Map<String, dynamic>)> routes =
        const {},
    Future<void>? late,
    String name = 'The Midnight Foxes',
    AppAccount? ended,
  }) async {
    tester.view
      ..physicalSize = const Size(600, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store = await seededStore(accountValues: {
      if (link != null) LocalStore.kTipJarBase: jsonEncode(link.toJson()),
      if (page != null) LocalStore.kRelayJarBase: jsonEncode(page.toJson()),
    });
    await store.saveBandSettings(kTestAccountId, band);
    await store.saveAccountsRegistry(AccountsRegistry(accounts: [
      BandAccount(id: kTestAccountId, name: name, createdAtMs: 0),
      const BandAccount(id: _other, name: 'Night Shift', createdAtMs: 1),
    ], activeId: kTestAccountId));
    calls = _LateCallables(late, {
      'createJar': (_) => {
            'jarId': 'jar_new',
            'secret': 'newsecret',
            'tipUrl': 'https://tip.live.tips/t/jar_new',
          },
      'deleteJar': (_) => {'ok': true},
      'updateJarProfile': (_) => {'ok': true},
      ...routes,
    });
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        relayClientProvider.overrideWithValue(fakeRelayClient(calls)),
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore({
          if (page != null) 'relay_jar_secret_$kTestAccountId': 'sec',
        })),
        if (page != null) initialRelaySecretProvider.overrideWithValue('sec'),
        initialApiKeyProvider
            .overrideWithValue(link == null ? null : fakeKey('abcd')),
        newFlowReleaseProvider.overrideWithValue(release),
        artistKindProvider.overrideWithValue(kind),
        stageCapabilityProvider.overrideWithValue(true),
        fanPageProvider.overrideWith((ref) async => ''),
        fanFrameProvider.overrideWithValue(
            ({required key, required html, required onMessage}) =>
                SizedBox.expand(key: key)),
        if (ended != null) endedAccountProvider.overrideWithValue(ended),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: Scaffold(body: home),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.pump();
    await tester.ensureVisible(what);
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  List<String> named(String name) =>
      [for (final c in calls.calls) if (c.name == name) c.name];
  Map<String, dynamic> argsOf(String name) =>
      calls.calls.singleWhere((c) => c.name == name).args;

  bool isOn(WidgetTester tester) =>
      tester.widget<Switch>(find.byType(Switch)).value;
  final own = find.text('My own tip page');

  group('the switch', () {
    for (final kind in [ArtistKind.signedIn, ArtistKind.guest]) {
      testWidgets('makes a page for the cards: ${kind.name}', (tester) async {
        await show(tester, const TipPageScreen(),
            kind: kind, band: BandSettings(suggestedAmounts: _amounts));
        expect(isOn(tester), isFalse);
        expect(find.text('Suggested amounts'), findsNothing);
        expect(find.text('Song requests'), findsNothing);
        expect(find.text('Cards only'), findsNothing);
        expect(find.text('Create new tip link'), findsOneWidget);

        await tap(tester, find.byType(Switch));
        final profile = argsOf('createJar')['profile'] as Map;
        expect(profile['artistName'], 'The Midnight Foxes');
        expect(profile['message'], 'Cheers!');
        expect(profile['currency'], 'eur');
        expect((profile['methods'] as Map).keys, ['stripeUrl']);
        expect(argsOf('createJar')['suggestedAmounts'],
            {'currency': 'eur', 'amounts': [250, 700, 1500]});
        expect(isOn(tester), isTrue);
        expect(app(tester).activeQrUrl, 'https://tip.live.tips/t/jar_new');
        expect(store.readRelayJar(kTestAccountId)?.jarId, 'jar_new');
        expect(
            store.readBandSettings(kTestAccountId).qrMode, QrMode.connected);
        expect(find.text('You have a new QR code. Please print the new one.'),
            findsOneWidget);
        expect(find.text('Suggested amounts'), findsOneWidget);
        expect(find.text('Song requests'), findsOneWidget);
        expect(find.text('New tip page link'), findsOneWidget);
        // There is nothing to choose from.
        expect(find.text('Cards only'), findsNothing);
      });
    }

    testWidgets('keeps the page when it is off, and its address when it is on '
        'again', (tester) async {
      await show(tester, const TipPageScreen(), page: _page);
      expect(isOn(tester), isTrue);
      await tap(tester, find.byType(Switch));
      expect(isOn(tester), isFalse);
      expect(app(tester).activeQrUrl, _link.url);
      expect(store.readBandSettings(kTestAccountId).qrMode, QrMode.stripe);
      expect(store.readRelayJar(kTestAccountId)?.jarId, 'jar_1');
      expect(find.text('Suggested amounts'), findsNothing);

      // The whole row is the switch.
      await tap(tester, own);
      expect(app(tester).activeQrUrl, _page.tipUrl);
      expect(find.byType(SnackBar), findsNothing);
      expect(calls.calls, isEmpty);
    });

    testWidgets('shows that it works, and two taps make one page',
        (tester) async {
      final answer = Completer<void>();
      await show(tester, const TipPageScreen(), late: answer.future);
      await tester.tap(find.byType(Switch));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump();
      expect(find.byType(Switch), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      answer.complete();
      await tester.pumpAndSettle();
      expect(isOn(tester), isTrue);
      expect(named('createJar'), hasLength(1));
    });

    for (final (error, key) in [
      (Exception('Failed host lookup'), 'stripe.error.no_connection'),
      (FakeFunctionsException('internal'), 'settings.error_server'),
    ]) {
      testWidgets('says why it stays off: $key', (tester) async {
        var fails = true;
        await show(tester, const TipPageScreen(), band: _off, routes: {
          'createJar': (_) => fails
              ? throw error
              : {
                  'jarId': 'jar_new',
                  'secret': 'newsecret',
                  'tipUrl': 'https://tip.live.tips/t/jar_new',
                },
        });
        await tap(tester, find.byType(Switch));
        final said = find.text(tester.element(own).s.t(key));
        expect(said, findsOneWidget);
        expect(isOn(tester), isFalse);
        expect(app(tester).relayJar, isNull);
        expect(store.readBandSettings(kTestAccountId).qrMode, QrMode.stripe);
        fails = false;
        await tap(tester, find.byType(Switch));
        expect(said, findsNothing);
        expect(isOn(tester), isTrue);
      });
    }

    testWidgets('makes no page without a name', (tester) async {
      await show(tester, const TipPageScreen(),
          name: '', link: _link.copyWith(displayName: ''));
      await tap(tester, find.byType(Switch));
      expect(calls.calls, isEmpty);
      expect(isOn(tester), isFalse);
      final s = tester.element(own).s;
      expect(find.text(s.t('settings.account_details.error_name_required')),
          findsOneWidget);
    });

    testWidgets('is about the profile that was open at the tap',
        (tester) async {
      final answer = Completer<void>();
      await show(tester, const TipPageScreen(),
          band: _off, late: answer.future);
      await store.saveBandSettings(_other, _off);
      final c = container(tester);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump();
      await tester.runAsync(() =>
          c.read(appStateProvider.notifier).switchAccount(_other));
      await tester.pump();
      answer.complete();
      await tester.pumpAndSettle();
      expect(store.readBandSettings(kTestAccountId).qrMode, QrMode.connected);
      expect(store.readRelayJar(kTestAccountId)?.jarId, 'jar_new');
      expect(store.readBandSettings(_other).qrMode, QrMode.stripe);
      expect(store.readRelayJar(_other), isNull);
    });

    testWidgets('without an account asks to save the profile, and makes nothing',
        (tester) async {
      await show(tester, const TipPageScreen(), kind: ArtistKind.noAccount);
      // No account can be made on this test device.
      expect(own, findsNothing);
      expect(calls.calls, isEmpty);
    });

    testWidgets('is not there with another method', (tester) async {
      await show(tester, const TipPageScreen(), page: _withRevolut);
      expect(own, findsNothing);
      expect(find.text('Cards only'), findsOneWidget);
      expect(find.text('Suggested amounts'), findsOneWidget);
    });

    testWidgets('and nothing else shows once the sign-in has ended',
        (tester) async {
      await show(tester, const TipPageScreen(),
          page: _page,
          ended: const AppAccount(
              id: 'u', name: 'Foxes', kind: AccountKind.google));
      expect(own, findsNothing);
      expect(find.text('You are signed out'), findsOneWidget);
      expect(calls.calls, isEmpty);
    });
  });

  for (final size in const [Size(390, 844), Size(820, 1180), Size(844, 390)]) {
    testWidgets('a message leaves "See it as a fan" free: $size',
        (tester) async {
      await show(tester, const SizedBox());
      tester.view.physicalSize = size;
      // As in the app: its own page, not inside another Scaffold.
      openTipPage(tester.element(find.byType(Scaffold)));
      await tester.pumpAndSettle();
      final fan = find.widgetWithText(LtPrimaryButton, 'See it as a fan');
      final before = tester.getRect(fan);
      await tap(tester, find.byType(Switch));
      expect(find.byType(SnackBar), findsOneWidget);
      final message = tester.getRect(find.descendant(
          of: find.byType(SnackBar), matching: find.byType(Material)).first);
      expect(message.overlaps(tester.getRect(fan)), isFalse);
      expect(tester.getRect(fan), before);
      await tap(tester, fan);
      expect(find.byType(FanViewScreen), findsOneWidget);
    });
  }

  group('"Delete tip page"', () {
    final delete = find.text('Delete tip page');
    const printed = 'Printed QR codes that open this page stop working.';
    const stays = "Those that open Stripe's page keep working.";

    testWidgets('is there while the page is for cards and off', (tester) async {
      Future<int> shown(RelayJar? page, BandSettings band,
          {TipJar? link = _link}) async {
        await show(tester, const TipPageScreen(),
            link: link, page: page, band: band);
        return delete.evaluate().length;
      }

      expect(await shown(_page, _off), 1);
      expect(await shown(_page, const BandSettings()), 0);
      expect(await shown(null, _off), 0);
      expect(await shown(_withRevolut, _off), 0);
      // Under "Get your QR code", whatever the switch was.
      expect(await shown(_page, _off, link: null), 1);
      expect(await shown(_page, const BandSettings(), link: null), 1);
      expect(find.text('Get your QR code'), findsOneWidget);
    });

    testWidgets('asks, deletes the page, and a new one can be made',
        (tester) async {
      await show(tester, const TipPageScreen(), page: _page, band: _off);
      await tap(tester, delete);
      expect(find.text('Delete tip page?'), findsOneWidget);
      expect(find.text('$printed $stays'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(calls.calls, isEmpty);
      expect(app(tester).relayJar, isNotNull);

      await tap(tester, delete);
      await tap(tester, find.text('Delete'));
      expect(argsOf('deleteJar'), {'jarId': 'jar_1', 'secret': 'sec'});
      expect(find.text('Tip page deleted'), findsOneWidget);
      expect(delete, findsNothing);
      expect(store.readRelayJar(kTestAccountId), isNull);
      expect(app(tester).activeQrUrl, _link.url);

      await tap(tester, find.byType(Switch));
      expect(app(tester).activeQrUrl, 'https://tip.live.tips/t/jar_new');
    });

    testWidgets('without Stripe says nothing about it', (tester) async {
      await show(tester, const TipPageScreen(), link: null, page: _page);
      await tap(tester, delete);
      expect(find.text(printed), findsOneWidget);
      await tap(tester, find.text('Delete'));
      expect(app(tester).relayJar, isNull);
      expect(find.text('Tip page deleted'), findsOneWidget);
    });

    testWidgets('a page that is gone already is gone', (tester) async {
      await show(tester, const TipPageScreen(),
          page: _page,
          band: _off,
          routes: {
            'deleteJar': (_) => throw FakeFunctionsException('not-found'),
          });
      await tap(tester, delete);
      await tap(tester, find.text('Delete'));
      expect(app(tester).relayJar, isNull);
    });

    for (final (error, key) in [
      (Exception('Failed host lookup'), 'stripe.error.no_connection'),
      (FakeFunctionsException('permission-denied'), 'settings.error_server'),
    ]) {
      testWidgets('keeps the page when it fails: $key', (tester) async {
        await show(tester, const TipPageScreen(),
            page: _page,
            band: _off,
            routes: {'deleteJar': (_) => throw error});
        await tap(tester, delete);
        await tap(tester, find.text('Delete'));
        expect(find.text(tester.element(own).s.t(key)), findsOneWidget);
        expect(app(tester).relayJar?.jarId, 'jar_1');
        expect(delete, findsOneWidget);
      });
    }

    for (final (what, had, before, page, band) in [
      ('added Revolut', _link, _off, _withRevolut, _off),
      ('switched it on', _link, _off, _page, const BandSettings()),
      ('connected Stripe', null, const BandSettings(), _page,
          const BandSettings()),
    ]) {
      testWidgets('leaves a page alone when another device $what meanwhile',
          (tester) async {
        await show(tester, const TipPageScreen(),
            link: had, page: _page, band: before);
        await tap(tester, delete);
        await store.saveTipJar(kTestAccountId, _link);
        await store.saveRelayJar(kTestAccountId, page);
        await store.saveBandSettings(kTestAccountId, band);
        await tap(tester, find.text('Delete'));
        expect(named('deleteJar'), isEmpty);
        expect(store.readRelayJar(kTestAccountId), isNotNull);
        expect(find.text('Tip page deleted'), findsNothing);
      });
    }

    testWidgets('goes when Stripe came back and the switch is off',
        (tester) async {
      await show(tester, const TipPageScreen(),
          link: null, page: _page, band: _off);
      await tap(tester, delete);
      await store.saveTipJar(kTestAccountId, _link);
      await tap(tester, find.text('Delete'));
      expect(named('deleteJar'), hasLength(1));
      expect(store.readRelayJar(kTestAccountId), isNull);
    });
  });

  group('another method', () {
    /// "Remove" on the page of Revolut.
    Future<void> remove(WidgetTester tester) =>
        tap(tester, find.text('Remove Revolut'));

    for (final band in [const BandSettings(), _off]) {
      testWidgets('comes to the page for cards, at its address: '
          '${band.qrMode.name}', (tester) async {
        await show(tester, const AddWayScreen(), page: _page, band: band);
        // The code changes only when it opened Stripe's page until now.
        final off = band.qrMode == QrMode.stripe;
        final promised =
            find.textContaining('You get a new QR code', findRichText: true);
        expect(promised, off ? findsOneWidget : findsNothing);
        expect(find.text('Your QR code stays the same.'),
            off ? findsNothing : findsOneWidget);

        await show(tester, const WayFieldScreen(way: TipMethod.revolut, add: true),
            page: _page, band: band);
        final scope = container(tester);
        await tester.enterText(find.byType(TextField), '@foxy');
        await tap(tester, find.byType(LtPrimaryButton).last);
        final now = scope.read(appStateProvider);
        expect(now.relayJar!.revolutUsername, 'foxy');
        expect(now.activeQrUrl, _page.tipUrl);
        expect(store.readBandSettings(kTestAccountId).qrMode,
            QrMode.connected);
        expect(named('createJar'), isEmpty);
        expect((argsOf('updateJarProfile')['profile'] as Map)['methods'], {
          'stripeUrl': _link.url,
          'revolutUsername': 'foxy',
        });
        expect(find.byType(QrReadyScreen), off ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('makes the QR code open a new page', (tester) async {
      await show(tester, const WayFieldScreen(way: TipMethod.revolut, add: true),
          band: _off);
      final c = container(tester);
      await tester.enterText(find.byType(TextField), '@foxy');
      await tap(tester, find.byType(LtPrimaryButton).last);
      expect(c.read(appStateProvider).activeQrUrl,
          'https://tip.live.tips/t/jar_new');
      expect(find.byType(QrReadyScreen), findsOneWidget);
    });

    testWidgets('next to Revolut changes no code and no choice',
        (tester) async {
      await show(tester, const AddWayScreen(), page: _withRevolut, band: _off);
      expect(find.text('Your QR code stays the same.'), findsOneWidget);
      await show(tester, const WayFieldScreen(way: TipMethod.monzo, add: true),
          page: _withRevolut, band: _off);
      final c = container(tester);
      await tester.enterText(find.byType(TextField), 'foxmonzo');
      await tap(tester, find.byType(LtPrimaryButton).last);
      expect(c.read(appStateProvider).relayJar!.monzoUsername, 'foxmonzo');
      expect(c.read(appStateProvider).activeQrUrl, _link.url);
      expect(find.byType(QrReadyScreen), findsNothing);
    });

    for (final (what, kind, release, link, stays) in [
      ('stays with cards', ArtistKind.signedIn, NewFlow.everyone, _link, true),
      ('stays for a guest', ArtistKind.guest, NewFlow.everyone, _link, true),
      ('goes without cards', ArtistKind.signedIn, NewFlow.everyone, null, false),
      ('goes without an account', ArtistKind.noAccount, NewFlow.everyone,
          _link, false),
      ('goes as today', ArtistKind.signedIn, NewFlow.off, _link, false),
    ]) {
      testWidgets('is the last one: the page $what', (tester) async {
        await show(tester, const RelayMethodScreen(method: TipMethod.revolut),
            page: _withRevolut, link: link, kind: kind, release: release);
        final c = container(tester);
        await remove(tester);
        if (!stays) {
          expect(find.text('Remove Revolut?'), findsOneWidget);
          await tap(tester, find.text('Remove Revolut').last);
        }
        final now = c.read(appStateProvider);
        expect(now.relayJar?.jarId, stays ? 'jar_1' : null);
        expect(named('deleteJar'), hasLength(stays ? 0 : 1));
        if (stays) {
          expect(now.relayJar!.hasMethods, isFalse);
          expect(now.activeQrUrl, _page.tipUrl);
          expect((argsOf('updateJarProfile')['profile'] as Map)['methods'],
              {'stripeUrl': _link.url});
        }
      });
    }

    testWidgets('of today changes no QR code', (tester) async {
      await show(tester, const RelayMethodScreen(method: TipMethod.revolut),
          band: _off, release: NewFlow.off);
      final c = container(tester);
      await tester.enterText(find.byType(TextField), 'foxy');
      await tap(tester, find.byType(LtPrimaryButton));
      expect(c.read(appStateProvider).relayJar!.revolutUsername, 'foxy');
      expect(c.read(appStateProvider).activeQrUrl, _link.url);
    });
  });

  group('the first start finds a page without a method', () {
    for (final lost in [false, true]) {
      testWidgets('and puts what was typed on ${lost ? 'a new one' : 'it'}',
          (tester) async {
        await show(tester, const SizedBox(),
            link: null,
            page: _page,
            band: _off,
            routes: {
              if (lost)
                'updateJarProfile': (_) =>
                    throw FakeFunctionsException('not-found'),
            });
        container(tester).read(onboardingDraftProvider.notifier).set(
            const OnboardingDraft(
                name: 'The Midnight Foxes',
                currency: 'eur',
                thankYouMessage: '',
                methods: {TipMethod.revolut},
                revolutUsername: 'foxy'));
        unawaited(Navigator.of(tester.element(find.byType(Scaffold))).push(
            MaterialPageRoute<void>(builder: (_) => const QrReadyScreen())));
        await tester.pumpAndSettle();
        final now = container(tester).read(appStateProvider);
        expect(now.relayJar!.revolutUsername, 'foxy');
        expect(now.activeQrUrl,
            lost ? 'https://tip.live.tips/t/jar_new' : _page.tipUrl);
        expect(named('createJar'), hasLength(lost ? 1 : 0));
        expect(find.byType(QrReadyScreen), findsOneWidget);
      });
    }
  });

  group('the QR code', () {
    testWidgets('opens no page without a way to pay', (tester) async {
      await show(tester, const TipPageScreen(), link: null, page: _page);
      expect(app(tester).activeQrUrl, isNull);
      expect(app(tester).connected, isFalse);
      expect(own, findsNothing);
      expect(find.text('Get your QR code'), findsOneWidget);
      expect(find.text('See it as a fan'), findsNothing);
    });

    testWidgets('has no choice on Home for cards alone, but for artists of '
        'today', (tester) async {
      await show(tester, const HomeScreen(), page: _page);
      expect(find.text('Cards only'), findsNothing);
      await show(tester, const HomeScreen(),
          page: _page, release: NewFlow.off);
      await tap(tester, find.text('Cards only'));
      expect(app(tester).activeQrUrl, _link.url);
      await tap(tester, find.text('All methods'));
      expect(app(tester).activeQrUrl, _page.tipUrl);
      await show(tester, const HomeScreen(),
          page: _withRevolut, release: NewFlow.off);
      expect(find.text('Cards only'), findsOneWidget);
    });

    testWidgets('"See it as a fan" shows what it opens', (tester) async {
      await show(tester, const TipPageScreen(), page: _page);
      final data = fanViewData(app(tester));
      expect(data['methods'], ['card']);
      expect(data['cardCurrency'], 'eur');
      await tap(tester, find.text('See it as a fan'));
      expect(find.text("Fans see Stripe's page"), findsNothing);
      await show(tester, const TipPageScreen(), page: _page, band: _off);
      await tap(tester, find.text('See it as a fan'));
      expect(find.byType(FanViewScreen), findsOneWidget);
      expect(find.text("Fans see Stripe's page"), findsOneWidget);
    });

    testWidgets('the row in Settings names what fans find', (tester) async {
      const all = 'Payment methods, amounts, songs';
      await show(tester, const SettingsScreen(), page: _page);
      expect(find.text(all), findsOneWidget);
      await show(tester, const SettingsScreen(), page: _page, band: _off);
      expect(find.text(all), findsNothing);
    });

    testWidgets('another Stripe account: its code stays only when it is on',
        (tester) async {
      Future<bool> stays(RelayJar? page, BandSettings band) async {
        await show(tester, const TipPageScreen(), page: page, band: band);
        final context = tester.element(find.byType(TipPageScreen));
        unawaited(confirmStripeChange(context, app(tester)));
        await tester.pumpAndSettle();
        final said = find
            .textContaining('The QR code of your tip page stays the same.')
            .evaluate()
            .isNotEmpty;
        expect(find.text('Change your Stripe account?'), findsOneWidget);
        return said;
      }

      expect(await stays(_page, const BandSettings()), isTrue);
      expect(await stays(_page, _off), isFalse);
      expect(await stays(_withRevolut, _off), isTrue);
      expect(await stays(null, const BandSettings()), isFalse);
    });
  });

  // TIP-149: the page belonged to an account that is gone.
  for (final (what, link, band, told) in [
    ('the QR code opened it', _link, const BandSettings(), _page.tipUrl),
    ("the QR code opened Stripe's page", _link, _off, null),
    ('nobody could pay on it', null, const BandSettings(), null),
  ]) {
    test('a page for cards goes, and $what', () async {
      final store = await seededStore(accountValues: {
        if (link != null) LocalStore.kTipJarBase: jsonEncode(link.toJson()),
        LocalStore.kRelayJarBase: jsonEncode(_page.toJson()),
      });
      await store.saveBandSettings(kTestAccountId, band);
      await store.noteAccountCopy('uid', kTestAccountId,
          tipJar: null, links: const [], page: _page.jarId, confirmed: true);
      await store.letGoInAccount('uid', kTestAccountId);
      expect(store.readOldQr(kTestAccountId, inAccount: false), told);
      expect(store.readBandSettings(kTestAccountId).qrMode, band.qrMode);
    });
  }

  group('the note on "Suggested amounts"', () {
    const hidden = "Fans don't see these amounts now. To show them, ";
    for (final (what, link, page, band, note) in [
      ('cards, switched on', _link, _page, const BandSettings(), null),
      ('cards, switched off', _link, _page, _off,
          '${hidden}switch on “My own tip page”.'),
      ('cards, no page', _link, null, const BandSettings(),
          '${hidden}switch on “My own tip page”.'),
      ('"Cards only"', _link, _withRevolut, _off,
          '${hidden}choose “All methods”.'),
      ('"All methods"', _link, _withRevolut, const BandSettings(), null),
      ('nothing', null, null, const BandSettings(),
          'Fans see these amounts once you add a way to get tipped.'),
      ('an empty page', null, _page, const BandSettings(),
          'Fans see these amounts once you add a way to get tipped.'),
    ]) {
      testWidgets(what, (tester) async {
        await show(tester, const SuggestedAmountsScreen(),
            link: link, page: page, band: band);
        expect(find.byIcon(Icons.info_outline_rounded),
            note == null ? findsNothing : findsOneWidget);
        if (note != null) expect(find.text(note), findsOneWidget);
      });
    }

    testWidgets('artists of today keep theirs', (tester) async {
      await show(tester, const SuggestedAmountsScreen(),
          release: NewFlow.off);
      expect(find.textContaining('add Revolut, MobilePay or Monzo in Settings'),
          findsOneWidget);
    });
  });
}
