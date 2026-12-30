import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// "Delete this profile", and "Disconnect Stripe" without an account: what
/// becomes of the links the profile has at Stripe.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const band = StripeWorld.band;
  final key = fakeKey('abcd');
  final cleanUp = find.text('Clean up in Stripe');
  final leftInAccount =
      find.text(kEnStrings['stripe.warn.left_maybe_title']!);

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
    // Asked for when the artist may count on a copy that nobody has confirmed.
    final typed = find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextField));
    if (typed.evaluate().isNotEmpty) {
      await tester.enterText(typed, 'delete');
      await settle(tester);
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
  }

  Iterable<Object?> active(StripeWorld w) =>
      w.stripe.links.values.map((link) => link['active']);

  /// An account has the same band, or may have, and nobody knows its links.
  final shared = <(String, Future<void> Function(LocalStore))>[
    (
      'an account has the band, too',
      (local) => local.noteStripeKeyBand(StripeWorld.uid, band)
    ),
    (
      'an older version has not finished the move to an account',
      (local) => local.prefs.setString('cloud_upload_pending_v1',
          jsonEncode({'uid': StripeWorld.uid, 'bandIds': [band]}))
    ),
  ];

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

    for (final (what, share) in shared) {
      testWidgets('$what: its links stay on, and the list says why',
          (tester) async {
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
        expect(leftInAccount, findsOneWidget);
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

  group('"Disconnect Stripe" without an account', () {
    Future<void> disconnect(WidgetTester tester, StripeDevice device) async {
      await show(tester, device, const Scaffold());
      tester.state<NavigatorState>(find.byType(Navigator).first).push(
          MaterialPageRoute<void>(builder: (_) => const StripeKeyScreen()));
      await settle(tester);
      await tester.tap(find.byType(LtDangerButton));
      await settle(tester);
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
      await settle(tester);
    }

    void expectDisconnected(StripeDevice device) {
      expect(find.byType(StripeKeyScreen), findsNothing);
      expect(find.text('Stripe disconnected'), findsOneWidget);
      expect(device.app.hasStripe, isFalse);
      expect(device.app.tipJar, isNull);
      expect(device.secure.values.values, isNot(contains(key)));
      expect(device.app.band.songRequests.stripeLinkTargets, isEmpty);
      expect(device.app.band.songRequests.songs, hasLength(1));
    }

    void expectListed({bool inDoubt = false}) {
      expect(inDoubt ? leftInAccount : cleanUp, findsOneWidget);
      expect(find.text('Tips — Neon Foxes'), findsOneWidget);
      expect(find.textContaining('Wonderwall'), findsOneWidget);
    }

    testWidgets('the tip link and the song links go off, and there is no list',
        (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final device = (await tester.runAsync(() => profile(w)))!;
      await disconnect(tester, device);
      expectDisconnected(device);
      expect(active(w), [false, false]);
      expect(cleanUp, findsNothing);
      expect(device.local.readStripeLeftovers(), isEmpty);
    });

    for (final (what, fail) in <(String, void Function(FakeStripe))>[
      ('there is no internet', (stripe) => stripe.offline = true),
      ('Stripe refuses the key', (stripe) => stripe.keys.clear()),
      ('Stripe itself is down', (stripe) => stripe.outage = true),
    ]) {
      testWidgets('when $what, the list says what to do, until it is done',
          (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        final device = (await tester.runAsync(() => profile(w)))!;
        fail(w.stripe);
        await disconnect(tester, device);
        expectDisconnected(device);
        expectListed();

        final again = await restart(tester, w, device);
        expectListed();
        await tester.tap(find.text('Everything is done'));
        await settle(tester);
        await restart(tester, w, again);
        expect(cleanUp, findsNothing);
      });
    }

    testWidgets('with a key that is known not to work', (tester) async {
      final w = StripeWorld();
      final device = (await tester.runAsync(() => profile(w)))!;
      device.container.read(appStateProvider.notifier)
          .stripeKeyRefused(device.app.keyInUse);
      await disconnect(tester, device);
      expect(w.stripe.writes, isEmpty);
      expectDisconnected(device);
      expectListed();
    });

    for (final (what, share) in shared) {
      testWidgets('$what: its links stay on, and the list says why',
          (tester) async {
        for (final offline in [false, true]) {
          final w = StripeWorld()..stripe.allow(key);
          final device = (await tester.runAsync(() async {
            final device = await profile(w);
            await share(device.local);
            return device;
          }))!;
          w.stripe.offline = offline;
          await disconnect(tester, device);
          expectDisconnected(device);
          expect(active(w), [true, true]);
          expectListed(inDoubt: true);
        }
      });
    }

    /// The app is closed during a disconnect, and starts again with a network
    /// or, when [offline], without one.
    Future<StripeDevice> closed(WidgetTester tester, StripeWorld w,
        Future<void> Function(StripeDevice) at,
        {bool offline = true,
        Future<void> Function(StripeDevice)? before}) async {
      final device = (await tester.runAsync(() => profile(w)))!;
      await tester.runAsync(() async => before?.call(device));
      w.stripe.offline = offline;
      await tester.runAsync(() async {
        await device.container.read(stripeLeftoversProvider.notifier).begin(
            StripeLeaving.disconnect, [await device.stripe.cleanUpFor(band)]);
        await at(device);
      });
      expect(device.local.readStripeLeftovers(), hasLength(1));
      return device;
    }

    void expectFinished(StripeDevice device) {
      expect(device.app.hasStripe, isFalse);
      expect(device.app.tipJar, isNull);
      // The one an account has is its own.
      expect({
        for (final MapEntry(key: name, :value) in device.secure.values.entries)
          if (!name.startsWith(SecureStore.kDeviceKeyBase)) value,
      }, isNot(contains(key)));
      expect(device.app.band.songRequests.stripeLinkTargets, isEmpty);
    }

    for (final (what, tipOff) in [
      ('before Stripe got the request', false),
      ('between the tip link and the song link', true),
    ]) {
      Future<void> at(StripeWorld w) async {
        if (tipOff) w.stripe.links.values.first['active'] = false;
      }

      testWidgets('closed $what: the next start switches everything off',
          (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        final device =
            await closed(tester, w, (_) => at(w), offline: false);
        final again = await restart(tester, w, device);
        expectFinished(again);
        expect(active(w), [false, false]);
        expect(cleanUp, findsNothing);
        expect(again.local.readStripeLeftovers(), isEmpty);
      });

      testWidgets('closed $what, and no internet at the next start: the list '
          'is there', (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        final device = await closed(tester, w, (_) => at(w));
        final again = await restart(tester, w, device);
        expectFinished(again);
        expectListed();
        await restart(tester, w, again);
        expectListed();
      });
    }

    testWidgets('closed, and Stripe does not answer at the next start: the '
        'band is disconnected at once', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final device = await closed(tester, w, (_) async {}, offline: false);
      w.stripe.silent = true;
      final again = await restart(tester, w, device);
      expectFinished(again);
      expect(cleanUp, findsNothing);
      expect(again.local.readStripeLeftovers(), hasLength(1),
          reason: 'closed once more, the list is still known');
      await tester.pump(const Duration(seconds: 31));
      await settle(tester);
      expectListed();
    });

    testWidgets('closed, and everything was off already: no list, also without '
        'internet', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final device = (await tester.runAsync(() => profile(w)))!;
      await tester.runAsync(() async {
        final leftovers =
            device.container.read(stripeLeftoversProvider.notifier);
        final all = await device.stripe.cleanUpFor(band);
        final attempt = await leftovers.begin(StripeLeaving.disconnect, [all]);
        await leftovers.narrow(attempt, await all.runAfterwards());
      });
      w.stripe.offline = true;
      final again = await restart(tester, w, device);
      expectFinished(again);
      expect(cleanUp, findsNothing);
      expect(again.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('closed, and the artist has connected Stripe again: the new key '
        'and the new tip link stay', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final fresh = fakeKey('wxyz');
      w.stripe.allow(fresh);
      final device = await closed(tester, w, offline: false, (device) async {
        await device.secure.writeApiKey(band, fresh);
        await device.local.saveTipJar(band, w.jar(w.stripe.addLink()));
      });
      final link = device.local.readTipJar(band)!.paymentLinkId;
      final again = await restart(tester, w, device);
      expect(again.app.hasStripe, isTrue);
      expect(again.app.tipJar!.paymentLinkId, link);
      expect(await again.secure.readApiKey(band), fresh);
      expect(w.stripe.links[link]!['active'], isTrue);
      expect(cleanUp, findsOneWidget);
      expect(find.text('Tips — Neon Foxes'), findsOneWidget);
    });

    /// Two links that others have replaced, which only this device knows of.
    Future<Set<String>> noteOldLinks(StripeWorld w, StripeDevice device) async {
      final old = [w.stripe.addLink(), w.stripe.addLink()];
      await device.local.saveStripeDeviceState(
          band,
          device.local
              .readStripeDeviceState(band)
              .copyWith(replacedLinks: old));
      return old.toSet();
    }

    void expectOldLinksListed(StripeDevice device, Set<String> old) {
      expectListed();
      expect(find.text('Request —'), findsNWidgets(2));
      final kept = device.container.read(stripeLeftoversProvider).single;
      expect(kept.left.linkList.map((link) => link.id), containsAll(old));
      expect(kept.left.linkList, hasLength(4));
    }

    testWidgets('links that others have replaced go off, too', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final device = (await tester.runAsync(() => profile(w)))!;
      await tester.runAsync(() => noteOldLinks(w, device));
      await disconnect(tester, device);
      expectDisconnected(device);
      expect(active(w), [false, false, false, false]);
      expect(cleanUp, findsNothing);
      expect(device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('links that others have replaced are in the list when there is '
        'no internet', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final device = (await tester.runAsync(() => profile(w)))!;
      final old = (await tester.runAsync(() => noteOldLinks(w, device)))!;
      w.stripe.offline = true;
      await disconnect(tester, device);
      expectDisconnected(device);
      expectOldLinksListed(device, old);
      expectOldLinksListed(await restart(tester, w, device), old);
    });

    for (final offline in [false, true]) {
      testWidgets('closed: the next start '
          '${offline ? 'without internet lists' : 'switches off'} the links that '
          'others have replaced, too', (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        var old = <String>{};
        final device = await closed(tester, w, (_) async {},
            offline: offline,
            before: (device) async => old = await noteOldLinks(w, device));
        expect(active(w), [true, true, true, true]);
        final again = await restart(tester, w, device);
        expectFinished(again);
        if (offline) return expectOldLinksListed(again, old);
        expect(active(w), [false, false, false, false]);
        expect(cleanUp, findsNothing);
        expect(again.local.readStripeLeftovers(), isEmpty);
      });
    }

    for (final (what, share) in shared) {
      for (final linkGone in [false, true]) {
        testWidgets(
            'closed ${linkGone ? 'after' : 'before'} the tip link went, and by '
            'the next start $what: its links stay on, and the list says why',
            (tester) async {
          final w = StripeWorld()..stripe.allow(key);
          final device = await closed(tester, w, offline: false, (device) async {
            await device.secure.writeDeviceKey(band, key);
            if (linkGone) await device.local.clearTipJar(band);
            await share(device.local);
          });
          final again = await restart(tester, w, device);
          // Without its link the key may be a new one.
          linkGone
              ? expect(await again.secure.readApiKey(band), key)
              : expectFinished(again);
          expect(again.app.tipJar, isNull);
          expect(again.app.band.songRequests.stripeLinkTargets, isEmpty);
          expect(active(w), [true, true]);
          expectListed(inDoubt: true);

          // The move goes on: the account still has its key.
          await tester.runAsync(() async {
            await CloudMigrator(
                    local: again.local, secure: again.secure, db: w.db)
                .uploadLocalBands(StripeWorld.uid);
            expect(again.local.readAccountsRegistry()!.accounts, isEmpty);
            await again.local.saveAccountsDirectory(const AccountsDirectory(
              accounts: [
                AppAccount(
                    id: kLocalAccountId, name: '', kind: AccountKind.local),
                AppAccount(
                    id: StripeWorld.uid,
                    name: 'Casey',
                    kind: AccountKind.google),
              ],
              activeAccountId: StripeWorld.uid,
            ));
            final account = await w.device(restarts: again);
            await pumpEventQueue(times: 60);
            expect(await account.secure.readDeviceKey(band), key);
          });
        });
      }
    }

    for (final (what, at) in <(String, Future<void> Function(StripeDevice))>[
      ('the key', (device) => device.secure.deleteApiKey(band)),
      (
        'the key and the tip link',
        (device) async {
          await device.secure.deleteApiKey(band);
          await device.local.clearTipJar(band);
        }
      ),
    ]) {
      testWidgets('closed right after $what went: the rest is done, and the '
          'list is there', (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        final device = await closed(tester, w, at);
        final again = await restart(tester, w, device);
        expectListed();
        expectFinished(again);
        await restart(tester, w, again);
        expectListed();
      });
    }

    testWidgets('closed, and the keychain is locked: nothing is decided yet',
        (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final device = await closed(
          tester, w, (device) => device.secure.deleteApiKey(band));
      await tester.pumpWidget(const SizedBox());
      final again = (await tester
          .runAsync(() => start(w, device.local, device.secure.values)))!;
      again.secure.failing = true;
      await show(tester, again, const Scaffold());
      expect(cleanUp, findsNothing);
      expect(again.local.readStripeLeftovers(), hasLength(1));
      again.secure.failing = false;
      await tester.runAsync(
          () => again.container.read(stripeLeftoversProvider.notifier).show());
      await settle(tester);
      expectListed();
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
