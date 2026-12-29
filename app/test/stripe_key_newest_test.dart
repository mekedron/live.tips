import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// An upload was cut off, so this device has the band twice: in the account and
/// in the profile without one, each with its own Stripe key. In the end one
/// stays, and it is what the artist did last.
void main() {
  const band = StripeWorld.band;
  final first = fakeKey('first');
  final newer = fakeKey('newer');
  final newest = fakeKey('newest');

  late StripeWorld w;
  late StripeDevice phone;

  /// The profile without an account, as the artist uses it.
  LocalStoreRepository without() =>
      LocalStoreRepository(phone.local, () => phone.secure);
  AccountDataRepository account() =>
      phone.container.read(accountDataRepositoryProvider);

  Future<void> signOut() async {
    await phone.container.read(signOutProvider)();
    await pumpEventQueue();
  }

  Future<void> restart() async {
    phone = await w.device(restarts: phone);
    await pumpEventQueue();
  }

  /// The upload comes to its end, and the app starts again.
  Future<void> finishUpload() async {
    await phone.local.saveCloudUploadPending(StripeWorld.uid, [band]);
    await CloudMigrator(local: phone.local, secure: phone.secure, db: w.db)
        .uploadLocalBands(StripeWorld.uid);
    expect(phone.local.readAccountsRegistry()!.accounts, isEmpty);
    await restart();
  }

  Future<void> expectOnly({String? inAccount, String? withoutAccount}) async {
    expect(await phone.secure.readDeviceKey(band), inAccount);
    expect(await phone.secure.readApiKey(band), withoutAccount);
    expect(await phone.secure.readLastKeyChange(band), isNull);
  }

  setUp(() async {
    w = StripeWorld();
    await w.addBand(connection: {
      'custody': 'device',
      'connectionId': 'conn_1',
      'endpointId': 'we_1',
      'livemode': false,
      'keyHint': 'rk_test_…irst',
    });
    phone = await w.device();
    await phone.local.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: band, name: 'Neon Foxes', createdAtMs: 1),
    ], activeId: band));
    await without().writeApiKey(band, first);
    // This start gives the account its copy.
    await restart();
    expect(await phone.secure.readDeviceKey(band), first);
    expect(await phone.secure.readApiKey(band), first);
  });

  group('a sign-out:', () {
    test('a key replaced in the account stays', () async {
      await account().writeApiKey(band, newer);
      await signOut();
      await expectOnly(withoutAccount: newer);
    });

    test('a key replaced in the profile without an account stays', () async {
      await account().writeApiKey(band, newer);
      await without().writeApiKey(band, newest);
      await signOut();
      await expectOnly(withoutAccount: newest);
    });

    test('a key removed in the profile without an account stays away',
        () async {
      await without().deleteApiKey(band);
      await signOut();
      await expectOnly();
    });

    test('a key removed in the account stays away', () async {
      await without().writeApiKey(band, newer);
      await account().deleteApiKey(band);
      await signOut();
      await expectOnly();
    });

    test('a key saved after a removal stays', () async {
      await without().deleteApiKey(band);
      await account().writeApiKey(band, newer);
      await signOut();
      await expectOnly(withoutAccount: newer);
    });

    /// The sign-out has decided to put the account's key back, and stands
    /// before it writes it.
    Future<void> during(Future<void> Function() change) async {
      await phone.secure.deleteApiKey(band);
      final reached = Completer<void>();
      final goOn = Completer<void>();
      phone.secure.beforeWrite = (_) {
        if (reached.isCompleted) return Future.value();
        reached.complete();
        return goOn.future;
      };
      final out = phone.container.read(signOutProvider)();
      await reached.future;
      final changed = change();
      await pumpEventQueue();
      goOn.complete();
      await Future.wait([out, changed]);
    }

    test('a key saved in the profile without an account during it stays',
        () async {
      await during(() => without().writeApiKey(band, newest));
      await expectOnly(withoutAccount: newest);
    });

    test('a key removed in the profile without an account during it stays '
        'away', () async {
      await during(() => without().deleteApiKey(band));
      await expectOnly();
    });
  });

  group('the upload is finished:', () {
    test('a key replaced in the profile without an account stays', () async {
      await without().writeApiKey(band, newer);
      await finishUpload();
      await expectOnly(inAccount: newer);
      expect(phone.app.apiKey, newer, reason: 'the open app uses it, too');
    });

    test('a key replaced in the account stays', () async {
      await without().writeApiKey(band, newer);
      await account().writeApiKey(band, newest);
      await finishUpload();
      await expectOnly(inAccount: newest);
    });

    test('a key removed in the profile without an account stays in the account',
        () async {
      await without().deleteApiKey(band);
      await finishUpload();
      await expectOnly(inAccount: first);
      expect(phone.app.apiKey, first);
    });
  });

  /// Both ways to the end. What is left is the key of the one place left.
  final endings = <String, Future<String?> Function()>{
    'a sign-out': () async {
      await signOut();
      expect(await phone.secure.readDeviceKey(band), isNull);
      return phone.secure.readApiKey(band);
    },
    'the end of the upload': () async {
      await finishUpload();
      expect(await phone.secure.readApiKey(band), isNull);
      return phone.secure.readDeviceKey(band);
    },
  };

  for (final MapEntry(key: end, value: finish) in endings.entries) {
    group('$end, and only the account had the key:', () {
      setUp(() async {
        // Disconnected in the profile without an account, connected again in
        // the account.
        await without().deleteApiKey(band);
        await account().writeApiKey(band, newer);
      });

      test('another key comes and goes in the profile without an account',
          () async {
        await without().writeApiKey(band, newest);
        await without().deleteApiKey(band);
        expect(await finish(), newer);
      });

      test('it is replaced there before it goes', () async {
        await without().writeApiKey(band, first);
        await without().writeApiKey(band, newest);
        await without().deleteApiKey(band);
        expect(await finish(), newer);
      });

      test('the same key comes and goes there', () async {
        await without().writeApiKey(band, newer);
        await without().deleteApiKey(band);
        expect(await finish(), newer);
      });

      test('there is nothing to remove there', () async {
        await without().deleteApiKey(band);
        expect(await finish(), newer);
      });

      test('another key comes there and stays', () async {
        await without().writeApiKey(band, newest);
        expect(await finish(), newest);
      });
    });

    // Removed in the profile without an account: it stays away from there, and
    // the account goes on with its own.
    final left = end == 'a sign-out' ? null : first;

    group('$end, and both had the key:', () {
      test('replaced, then removed in the profile without an account', () async {
        await without().writeApiKey(band, newer);
        await without().deleteApiKey(band);
        expect(await finish(), left);
      });

      test('removed there twice', () async {
        await without().deleteApiKey(band);
        await without().deleteApiKey(band);
        expect(await finish(), left);
      });

      test('removed, connected again and removed there',
          () async {
        await without().deleteApiKey(band);
        await without().writeApiKey(band, newer);
        await without().deleteApiKey(band);
        expect(await finish(), left);
      });

      test('replaced in the account, then the old one removed in the profile '
          'without an account: the new one stays', () async {
        await account().writeApiKey(band, newer);
        await without().deleteApiKey(band);
        expect(await finish(), newer);
      });
    });
  }

  test('starts in between move nothing and forget nothing', () async {
    await without().writeApiKey(band, newer);
    await restart();
    await restart();
    expect(await phone.secure.readDeviceKey(band), first);
    await signOut();
    await expectOnly(withoutAccount: newer);
  });

  test('without a note the account keeps its key at the end of the upload',
      () async {
    await phone.secure.writeDeviceKey(band, newer);
    await finishUpload();
    await expectOnly(inAccount: newer);
  });

  group('the profile without an account is removed:', () {
    /// The artist opens it, with the account still on the device.
    Future<void> open() async {
      await phone.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
      await pumpEventQueue();
      expect(phone.container.read(accountDataRepositoryProvider),
          isA<LocalStoreRepository>());
    }

    Future<bool> remove() async {
      await open();
      return phone.container
          .read(appStateProvider.notifier)
          .removeAccount(band);
    }

    Future<void> openAccountAgain() async {
      await phone.local.saveAccountsDirectory(phone.local
          .readAccountsDirectory()!
          .withActive(StripeWorld.uid));
      await restart();
    }

    for (final change in ['removed', 'replaced']) {
      test('its key was $change before, and the account keeps its own',
          () async {
        change == 'removed'
            ? await without().deleteApiKey(band)
            : await without().writeApiKey(band, newer);
        expect(await remove(), isTrue);
        await openAccountAgain();
        await expectOnly(inAccount: first);
      });

      test('its key was $change before, and the app ends as soon as the entry '
          'is gone', () async {
        change == 'removed'
            ? await without().deleteApiKey(band)
            : await without().writeApiKey(band, newer);
        // From the moment the entry goes nothing reaches the keychain.
        phone.local.accountsRegistryChanges
            .addListener(() => phone.secure.failing = true);
        await remove();
        expect(phone.secure.failing, isTrue);
        await openAccountAgain();
        await expectOnly(inAccount: first);
      });
    }

    test('a locked keychain refuses it, and nothing is gone, the tip page '
        'included', () async {
      await phone.local.saveRelayJar(
          band,
          const RelayJar(
            jarId: 'jar_1',
            tipUrl: 'https://live.tips/t/jar_1',
            artistName: 'Neon Foxes',
            currency: 'eur',
            revolutUsername: 'foxy',
            createdAtMs: 1,
          ));
      await phone.secure.writeRelaySecret(band, 'sec_1');
      final relay = FakeCallables();
      phone = await w.device(restarts: phone, also: [
        relayClientProvider.overrideWithValue(fakeRelayClient(relay)),
      ]);
      await without().deleteApiKey(band);
      await open();
      expect(phone.app.relaySecret, 'sec_1');

      phone.secure.failing = true;
      expect(await remove(), isFalse);
      expect(phone.local.readAccountsRegistry()!.contains(band), isTrue);
      expect(phone.local.readRelayJar(band), isNotNull);
      expect(relay.names, isNot(contains('deleteJar')));
      expect(phone.app.switching, isFalse);

      // Once it opens, the removal goes through, tip page and all.
      phone.secure.failing = false;
      expect(await remove(), isTrue);
      expect(relay.names, contains('deleteJar'));
    });
  });

  test('backing out of a key when the band has moved into the account says '
      'nothing about its key', () async {
    await phone.local.saveAccountsRegistry(
        const AccountsRegistry(accounts: [], activeId: ''));
    await without().writeApiKey(band, newer);
    await without().deleteApiKey(band);
    await restart();
    await expectOnly(inAccount: first);
  });

  group('the app ends between the key and the note:', () {
    /// A removal in the one place is noted. Then the other one gets a key.
    for (final end in ['a sign-out', 'the end of the upload']) {
      test('$end leaves the band with a key', () async {
        await without().deleteApiKey(band);
        phone.secure
          ..values['${SecureStore.kLastKeyChangeBase}_$band'] =
              LastKeyChange.replacesAccount.name
          ..beforeWrite = (_) async {
            // The old note must be gone before the new key is there.
            expect(await phone.secure.readLastKeyChange(band), isNull);
          };
        await account().writeApiKey(band, newer);
        phone.secure.beforeWrite = null;
        end == 'a sign-out' ? await signOut() : await finishUpload();
        expect(
            await phone.secure.readDeviceKey(band) ??
                await phone.secure.readApiKey(band),
            newer);
      });
    }

    test('nobody knows which key is newer, and one stays', () async {
      phone.secure.beforeNote = () async => throw Exception('the app ended');
      await expectLater(account().writeApiKey(band, newer), throwsException);
      await signOut();
      expect(await phone.secure.readApiKey(band), first);
    });
  });
}
