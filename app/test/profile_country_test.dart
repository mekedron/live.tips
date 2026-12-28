import 'dart:convert';
import 'dart:ui';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/countries.dart';
import 'package:live_tips/core/currencies.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/fx_rates.dart';
import 'package:live_tips/features/stripe/stripe_widgets.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'released/band_account_89eebdaf.dart' as released;

/// The country a profile gets paid in: what it decides, and that it survives
/// every way a profile is stored.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const foxes = BandAccount(
      id: 'acc_f',
      name: 'The Midnight Foxes',
      createdAtMs: 7,
      country: 'FI',
      currency: 'sek',
      thankYouMessage: 'Kiitos!');

  group('ways to get tipped', () {
    const stripe = TipMethod.stripe;
    const revolut = TipMethod.revolut;
    const expected = {
      'FI': [revolut, TipMethod.mobilepay, stripe],
      'DK': [revolut, stripe],
      'GB': [revolut, TipMethod.monzo, stripe],
      'DE': [revolut, stripe],
      'CH': [revolut, stripe],
      'JP': [revolut, stripe],
      'IS': [revolut],
      'US': [stripe],
      'CA': [stripe],
      'TH': [stripe],
      'TR': <TipMethod>[],
      'UA': <TipMethod>[],
      'IN': <TipMethod>[],
      'KE': <TipMethod>[],
    };
    for (final MapEntry(key: country, value: ways) in expected.entries) {
      test(kCountryNames[country]!, () {
        expect(waysToGetTipped(country), ways);
      });
    }

    test('a profile that was never asked is offered all of them', () {
      expect(waysToGetTipped(null).toSet(), TipMethod.values.toSet());
    });

    test('every country with a way has a name to choose it by', () {
      for (final c in {...kStripeCountries.keys, ...kRevolutCountries}) {
        expect(kCountryNames, contains(c));
      }
    });

    test('what Stripe pays out there', () {
      expect(currencyOfCountry('FI'), 'eur');
      expect(currencyOfCountry('GB'), 'gbp');
      expect(currencyOfCountry('US'), 'usd');
      expect(currencyInWords('eur', 'en'), 'euro');
    });
  });

  group('the country of the phone', () {
    test('the first region it names', () {
      expect(
          countryFromLocales(
              const [Locale('en'), Locale('fi', 'FI'), Locale('en', 'US')]),
          'FI');
    });
    test('a part of a country counts as the country', () {
      expect(countryFromLocales(const [Locale('sv', 'AX')]), 'FI');
    });
    test('none, or one that is not a country', () {
      expect(countryFromLocales(const [Locale('en')]), isNull);
      expect(countryFromLocales(const [Locale('es', '419')]), isNull);
    });
  });

  group('the country the artist is in', () {
    const american = [Locale('en', 'US')];
    for (final (zone, country) in [
      ('Europe/Helsinki', 'FI'),
      ('America/Chicago', 'US'),
      // The old name, which Chrome reports.
      ('Asia/Calcutta', 'IN'),
      ('Europe/Kiev', 'UA'),
      ('Europe/Mariehamn', 'FI'),
      // These name no country, so the region has to do.
      ('UTC', 'US'),
      ('Etc/GMT-2', 'US'),
      ('', 'US'),
      (null, 'US'),
    ]) {
      test('"English (US)" with the time of $zone', () {
        expect(countryOfPhone(american, zone), country);
      });
    }
    test('neither says', () {
      expect(countryOfPhone(const [Locale('en')], 'UTC'), isNull);
    });
    test('Kosovo, which has the time zone of Serbia', () {
      expect(countryOfPhone(const [Locale('sq', 'XK')], 'Europe/Belgrade'),
          'XK');
    });
  });

  group('every currency an artist can be paid in', () {
    for (final currency in {...kStripeCountries.values}) {
      test(currency, () {
        expect(kNewFlowCurrencies, contains(currency));
        expect(kCurrencyNames, contains(currency));
        expect(FxRates.builtin().supports(currency), isTrue);
      });
    }
    test('the list of today\'s artists is as it was', () {
      expect(kSupportedCurrencies, hasLength(22));
      expect(kSupportedCurrencies, isNot(contains('thb')));
      expect(kSupportedCurrencies, isNot(contains('myr')));
    });
  });

  group('cards added from Settings', () {
    const uid = 'uid_test';

    Future<String> currencyFor(String? country, {required bool signedIn}) async {
      final band = BandAccount(
          id: 'acc_f', name: 'Foxes', createdAtMs: 7, country: country);
      final store = await seededStore();
      final db = FakeFirebaseFirestore();
      if (signedIn) {
        await store.saveAccountsDirectory(const AccountsDirectory(
          accounts: [
            AppAccount(id: uid, name: 'Casey', kind: AccountKind.google),
          ],
          activeAccountId: uid,
        ));
        await db.doc('users/$uid/bands/acc_f').set(band.toJson());
      } else {
        await store.saveAccountsRegistry(
            AccountsRegistry(accounts: [band], activeId: 'acc_f'));
      }
      final c = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        authServiceProvider.overrideWithValue(FakeAuthService(
            user: signedIn
                ? const AuthUser(uid: uid, kind: AccountKind.google)
                : null)),
        firestoreProvider.overrideWithValue(db),
      ]);
      addTearDown(c.dispose);
      c.listen(appStateProvider, (_, _) {});
      await pumpEventQueue();
      final app = c.read(appStateProvider);
      expect(app.accountId, 'acc_f');
      expect(app.demo, isFalse);
      return tipPageDraft(
              await AppLocalizations.load(const Locale('en')), app)
          .currency;
    }

    for (final (who, signedIn) in [
      ('a profile on the phone', false),
      ('a signed-in artist', true),
    ]) {
      test('$who: the currency of the country', () async {
        expect(await currencyFor('FI', signedIn: signedIn), 'eur');
        expect(await currencyFor('TH', signedIn: signedIn), 'thb');
      });
      test('$who, never asked for a country: dollars as before', () async {
        expect(await currencyFor(null, signedIn: signedIn), 'usd');
      });
    }
  });

  test('English puts "the" where it belongs', () {
    expect(countryInSentence('TR', 'en'), 'Turkey');
    expect(countryInSentence('PH', 'en'), 'the Philippines');
  });

  group('the version of today', () {
    final stored = jsonEncode(const AccountsRegistry(
      accounts: [
        foxes,
        BandAccount(id: 'acc_o', name: 'Older', createdAtMs: 1),
      ],
      activeId: 'acc_f',
    ).toJson());

    test('opens a profile that carries the country', () {
      final read = released.AccountsRegistry.fromJson(
          jsonDecode(stored) as Map<String, dynamic>);
      expect(read.accounts, hasLength(2));
      expect(read.active.id, 'acc_f');
      expect(read.active.name, 'The Midnight Foxes');
      expect(read.active.createdAtMs, 7);
    });

    test('and what it writes back opens here', () {
      final back = released.AccountsRegistry.fromJson(
              jsonDecode(stored) as Map<String, dynamic>)
          .withRenamed('acc_f', 'Foxes');
      final read = AccountsRegistry.fromJson(
          jsonDecode(jsonEncode(back.toJson())) as Map<String, dynamic>);
      expect(read.active.name, 'Foxes');
      expect(read.active.country, isNull);
    });
  });

  test('a profile without a country is stored as before', () {
    expect(
        const BandAccount(id: 'a', name: 'A', createdAtMs: 1).toJson().keys,
        ['id', 'name', 'createdAtMs']);
  });

  test('on the phone it survives a rename that does not name it', () async {
    final store = await seededStore(bandName: 'Foxes');
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(appStateProvider.notifier);
    final repo = container.read(accountDataRepositoryProvider);

    await notifier.renameBand(repo, kTestAccountId, 'Foxes', country: 'FI');
    await notifier.renameBand(repo, kTestAccountId, 'The Midnight Foxes');

    expect(container.read(appStateProvider).accounts.single.country, 'FI');
    final saved = store.readAccountsRegistry()!.accounts.single;
    expect((saved.name, saved.country), ('The Midnight Foxes', 'FI'));
  });

  test('it moves into an account and is read there', () async {
    SharedPreferences.setMockInitialValues({});
    final local = LocalStore(await SharedPreferences.getInstance());
    await local.saveAccountsRegistry(
        const AccountsRegistry(accounts: [foxes], activeId: 'acc_f'));
    final db = FakeFirebaseFirestore();
    await CloudMigrator(local: local, secure: FakeSecureStore(), db: db)
        .uploadLocalBands('uid_a');

    expect((await db.doc('users/uid_a/bands/acc_f').get()).data()!['country'],
        'FI');

    final repo = FirestoreRepository(
        uid: 'uid_a',
        db: db,
        local: local,
        resolveSecure: FakeSecureStore.new);
    addTearDown(repo.dispose);
    await pumpEventQueue();
    final read = repo.listBands().single;
    expect((read.country, read.currency, read.thankYouMessage),
        ('FI', 'sek', 'Kiitos!'));

    // A rename on another phone does not lose it.
    await repo.upsertBandEntry(
        const BandAccount(id: 'acc_f', name: 'Foxes', createdAtMs: 7));
    final kept = (await db.doc('users/uid_a/bands/acc_f').get()).data()!;
    expect((kept['country'], kept['currency'], kept['thankYouMessage']),
        ('FI', 'sek', 'Kiitos!'));
  });
}
