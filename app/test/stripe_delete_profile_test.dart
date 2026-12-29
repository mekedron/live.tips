import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/stripe_leftovers.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// "Delete this profile" and the links the profile has at Stripe.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const band = StripeWorld.band;
  final key = fakeKey('abcd');
  final cleanUp = find.text('Clean up in Stripe');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pumpAndSettle();
    }
  }

  SongRequestSettings songs(String link) =>
      SongRequestSettings(enabled: true, songs: [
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
          ),
        ),
      ]);

  /// The app without an account. [local] and [keys] are what the device has
  /// stored.
  Future<StripeDevice> start(StripeWorld w, LocalStore local,
      Map<String, String> keys) async {
    final secure = FakeSecureStore(keys);
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(secure),
      initialApiKeyProvider.overrideWithValue(await secure.readApiKey(band)),
      stripeHttpClientProvider.overrideWithValue(w.stripe.client),
    ]);
    addTearDown(container.dispose);
    container.listen(appStateProvider, (_, _) {});
    container.listen(stripeKeyProvider, (_, _) {});
    await pumpEventQueue();
    return StripeDevice(container, local, secure);
  }

  /// A profile without an account that has a tip link and a song link.
  Future<StripeDevice> profile(StripeWorld w, {bool withKey = true}) async {
    final local = await seededStore(accountId: band, bandName: 'Neon Foxes');
    await local.saveTipJar(band, w.jar(w.stripe.addLink()));
    await local.saveBandSettings(
        band, BandSettings(songRequests: songs(w.stripe.addLink())));
    final secure = FakeSecureStore();
    if (withKey) await secure.writeApiKey(band, key);
    return start(w, local, secure.values);
  }

  Future<void> show(
      WidgetTester tester, StripeDevice device, Widget home) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: StripeLeftoversHost(child: home),
      ),
    ));
    await settle(tester);
  }

  /// The app is closed and starts again.
  Future<StripeDevice> restart(
      WidgetTester tester, StripeWorld w, StripeDevice device) async {
    await tester.pumpWidget(const SizedBox());
    final again = (await tester
        .runAsync(() => start(w, device.local, device.secure.values)))!;
    await show(tester, again, const Scaffold());
    return again;
  }

  Future<void> askToDelete(WidgetTester tester, StripeDevice device) async {
    await show(tester, device, const AccountDetailsScreen());
    await tester.tap(find.text('Delete this profile'));
    await settle(tester);
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
  }

  Iterable<Object?> active(StripeWorld w) =>
      w.stripe.links.values.map((link) => link['active']);

  group('without an account', () {
    testWidgets('the tip link and the song links go off', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final device = (await tester.runAsync(() => profile(w)))!;
      await askToDelete(tester, device);
      expect(find.textContaining('no working Stripe key'), findsNothing);
      expect(active(w), [true, true], reason: 'nothing is confirmed yet');
      await confirm(tester);
      expect(device.app.accounts, isEmpty);
      expect(active(w), [false, false]);
      expect(cleanUp, findsNothing);
      expect(device.local.readStripeLeftovers(), isEmpty);
    });

    for (final (what, fail) in <(String, void Function(FakeStripe))>[
      ('there is no internet', (stripe) => stripe.offline = true),
      ('Stripe refuses the key', (stripe) => stripe.keys.clear()),
    ]) {
      testWidgets('when $what, the list says what to do, until it is done',
          (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        final device = (await tester.runAsync(() => profile(w)))!;
        fail(w.stripe);
        await askToDelete(tester, device);
        await confirm(tester);
        expect(device.app.accounts, isEmpty);
        expect(cleanUp, findsOneWidget);
        expect(find.text('Tips — Neon Foxes'), findsOneWidget);
        expect(find.textContaining('Wonderwall'), findsOneWidget);

        final again = await restart(tester, w, device);
        expect(cleanUp, findsOneWidget);
        await tester.tap(find.text('Everything is done'));
        await settle(tester);
        await restart(tester, w, again);
        expect(cleanUp, findsNothing);
      });
    }

    testWidgets('without a key the question says what stays, and then the list',
        (tester) async {
      final w = StripeWorld();
      final device =
          (await tester.runAsync(() => profile(w, withKey: false)))!;
      await askToDelete(tester, device);
      expect(find.textContaining('no working Stripe key for Neon Foxes'),
          findsOneWidget);
      await confirm(tester);
      expect(cleanUp, findsOneWidget);
      await restart(tester, w, device);
      expect(cleanUp, findsOneWidget);
    });

    for (final deleted in [true, false]) {
      testWidgets(
          'the app was closed ${deleted ? 'after' : 'before'} the deletion',
          (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        final device = (await tester.runAsync(() => profile(w)))!;
        await tester.runAsync(() async {
          await device.container.read(stripeLeftoversProvider.notifier).begin(
              StripeLeaving.profile, [await device.stripe.cleanUpFor(band)]);
          // The data goes before the entry in the list of profiles.
          if (deleted) await device.local.wipeAccount(band);
        });
        expect(device.local.readStripeLeftovers(), hasLength(1));

        final again = await restart(tester, w, device);
        expect(cleanUp, deleted ? findsOneWidget : findsNothing);
        // A profile that moves to an account later takes its links along.
        expect(again.local.readStripeLeftovers(), hasLength(deleted ? 1 : 0));
      });
    }

    for (final (what, share) in <(String, Future<void> Function(LocalStore))>[
      (
        'an account has the band, too',
        (local) => local.noteStripeKeyBand(StripeWorld.uid, band)
      ),
      (
        'the move to an account is not finished',
        (local) => local.saveCloudUploadPending(StripeWorld.uid, [band])
      ),
    ]) {
      testWidgets('$what: its links stay on', (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        final device = (await tester.runAsync(() async {
          final device = await profile(w);
          await share(device.local);
          return device;
        }))!;
        await askToDelete(tester, device);
        await confirm(tester);
        expect(device.app.accounts, isEmpty);
        expect(active(w), [true, true]);
        expect(cleanUp, findsNothing);
      });
    }

    testWidgets('a demo tip page has nothing at Stripe', (tester) async {
      final w = StripeWorld();
      final device = (await tester.runAsync(() async {
        final local =
            await seededStore(accountId: band, bandName: 'Neon Foxes');
        await local.saveTipJar(band, w.jar('demo'));
        return start(w, local, const {});
      }))!;
      await askToDelete(tester, device);
      expect(find.textContaining('no working Stripe key'), findsNothing);
      await confirm(tester);
      expect(cleanUp, findsNothing);
    });
  });

  testWidgets('signed in, the tip link and the song links go off',
      (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    final device = (await tester.runAsync(() async {
      final song = w.stripe.addLink();
      await w.addBand(
          settings: BandSettings(songRequests: songs(song)).toJson());
      final device = await w.device();
      await device.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
      return device;
    }))!;
    final own = {
      device.app.tipJar!.paymentLinkId,
      ...device.app.band.songRequests.stripeLinkTargets.keys,
    };
    expect(own, hasLength(2));
    expect([for (final id in own) w.stripe.links[id]!['active']],
        everyElement(isTrue));
    await askToDelete(tester, device);
    await tester.enterText(
        find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'DELETE');
    await tester.pump();
    await confirm(tester);
    expect(device.app.accounts, isEmpty);
    expect([for (final id in own) w.stripe.links[id]!['active']],
        everyElement(isFalse));
    expect(w.stripe.endpoints, isEmpty);
    expect(cleanUp, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
