import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What the artist did last to the Stripe key of a band that this device has
/// twice: a cut-off upload leaves it in an account and in the profile without
/// one, each with its own copy of the key.
enum LastKeyChange {
  /// The account got a key: it is the newer one.
  account,

  /// The profile without an account replaced the key that BOTH had. The
  /// account's copy is out of date.
  replacesAccount,

  /// The profile without an account removed the key that both had, or the one
  /// that replaced it. The account keeps its own, and that one does not come back
  /// to this profile.
  removedHere,

  /// The profile without an account got a key of its own. It is the newer one,
  /// but the account's is another one: removing this one says nothing about it.
  besideAccount,
}

/// Everything secret lives in the platform keychain/keystore — except in the
/// browser, which has none: there the plugin keeps it in localStorage, and the
/// UI says so ([keyInBrowserStorageProvider]). Held here are each band's
/// Stripe restricted key and connected-mode relay jar secret, stored under
/// names suffixed with the band's account id. (The stage lock uses the
/// device's own auth, so there's no app-managed secret for it.)
class SecureStore {
  SecureStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              // The data-protection keychain needs a keychain-access-groups
              // entitlement, which requires a real signing team — with the
              // local ad-hoc signature the app is killed at launch. The login
              // keychain works for everyone building from source.
              mOptions: MacOsOptions(usesDataProtectionKeychain: false),
            );

  final FlutterSecureStorage _storage;

  static const kApiKeyBase = 'stripe_api_key';
  static const kRelaySecretBase = 'relay_jar_secret';

  /// A key of an ACCOUNT's band. Its own name, because an older build in a
  /// stale tab uploads or deletes whatever sits under [kApiKeyBase].
  static const kDeviceKeyBase = 'stripe_device_key';

  /// A key that is being connected and that the server has not accepted yet.
  /// Kept so that an app killed in the middle still has it at the next start.
  static const kPendingKeyBase = 'stripe_device_key_pending';

  /// The band's [LastKeyChange], never anything of the key itself. It stands beside the keys, so that it goes and
  /// stays with them.
  static const kLastKeyChangeBase = 'stripe_key_last_change';

  final _turns = <String, Future<void>>{};

  /// Runs [work] once everything else that changes the Stripe key of band
  /// [bandId] in several steps is through. [work] must not ask for a turn of
  /// the same band itself, [wipeAccount] included: it would wait for ever.
  Future<T> inTurn<T>(String bandId, Future<T> Function() work) async {
    final before = _turns[bandId];
    final done = Completer<void>();
    _turns[bandId] = done.future;
    try {
      if (before != null) await before;
      return await work();
    } finally {
      if (identical(_turns[bandId], done.future)) _turns.remove(bandId);
      done.complete();
    }
  }

  /// Runs [work], with which the ARTIST saves or removes the key of band
  /// [bandId] in an account. Like [changeKeyWithoutAccount] it notes the change
  /// only while both places have the band's key; moving a key is no change.
  ///
  /// The old note goes first: stopped anywhere in between, nothing is known,
  /// and nobody deletes a key because of what was true before.
  Future<void> changeAccountKey(
          String bandId, Future<void> Function() work) =>
      inTurn(bandId, () async {
        await deleteLastKeyChange(bandId);
        await work();
        if (await readApiKey(bandId) != null) {
          await writeLastKeyChange(bandId, LastKeyChange.account);
        }
      });

  /// The ARTIST saves [key] for band [bandId] in the profile without an
  /// account, or removes the one there when it is null.
  Future<void> changeKeyWithoutAccount(String bandId, String? key) =>
      inTurn(bandId, () async {
        final own = await readApiKey(bandId);
        if (key == null && own == null) return; // Nothing to remove.
        final accounts = await readDeviceKey(bandId);
        final last = await readLastKeyChange(bandId);
        await deleteLastKeyChange(bandId);
        key == null
            ? await deleteApiKey(bandId)
            : await writeApiKey(bandId, key);
        if (accounts == null) return;
        // Only a key that both had is out of date in the account, too.
        if (last == LastKeyChange.replacesAccount ||
            last == LastKeyChange.removedHere ||
            own == accounts && last != LastKeyChange.besideAccount) {
          await writeLastKeyChange(
              bandId,
              key == null
                  ? LastKeyChange.removedHere
                  : LastKeyChange.replacesAccount);
        } else if (key != null) {
          await writeLastKeyChange(bandId, LastKeyChange.besideAccount);
        }
      });

  /// Removes the Stripe key of band [bandId] in an account, also one that is only
  /// half connected.
  Future<void> removeAccountKey(String bandId) =>
      changeAccountKey(bandId, () async {
        await deleteDeviceKey(bandId);
        await deletePendingKey(bandId);
        await deleteApiKey(bandId);
      });

  static String _lastKeyChange(String bandId) =>
      '${kLastKeyChangeBase}_$bandId';

  /// Null when there is nothing to choose between, or when nobody knows.
  Future<LastKeyChange?> readLastKeyChange(String bandId) async =>
      LastKeyChange.values
          .asNameMap()[await _storage.read(key: _lastKeyChange(bandId))];

  Future<void> writeLastKeyChange(String bandId, LastKeyChange change) =>
      _storage.write(key: _lastKeyChange(bandId), value: change.name);

  Future<void> deleteLastKeyChange(String bandId) =>
      _storage.delete(key: _lastKeyChange(bandId));

  static String _deviceKey(String bandId) => '${kDeviceKeyBase}_$bandId';
  static String _pendingKey(String bandId) => '${kPendingKeyBase}_$bandId';

  static String _apiKey(String accountId) => '${kApiKeyBase}_$accountId';
  static String _relaySecret(String accountId) =>
      '${kRelaySecretBase}_$accountId';

  Future<String?> readApiKey(String accountId) =>
      _storage.read(key: _apiKey(accountId));

  Future<void> writeApiKey(String accountId, String key) =>
      _storage.write(key: _apiKey(accountId), value: key.trim());

  Future<void> deleteApiKey(String accountId) =>
      _storage.delete(key: _apiKey(accountId));

  Future<String?> readDeviceKey(String bandId) =>
      _storage.read(key: _deviceKey(bandId));

  Future<void> writeDeviceKey(String bandId, String key) =>
      _storage.write(key: _deviceKey(bandId), value: key.trim());

  Future<void> deleteDeviceKey(String bandId) =>
      _storage.delete(key: _deviceKey(bandId));

  Future<String?> readPendingKey(String bandId) =>
      _storage.read(key: _pendingKey(bandId));

  Future<void> writePendingKey(String bandId, String key) =>
      _storage.write(key: _pendingKey(bandId), value: key.trim());

  Future<void> deletePendingKey(String bandId) =>
      _storage.delete(key: _pendingKey(bandId));

  Future<String?> readRelaySecret(String accountId) =>
      _storage.read(key: _relaySecret(accountId));

  Future<void> writeRelaySecret(String accountId, String secret) =>
      _storage.write(key: _relaySecret(accountId), value: secret.trim());

  Future<void> deleteRelaySecret(String accountId) =>
      _storage.delete(key: _relaySecret(accountId));

  /// Removes every secret of [accountId].
  Future<void> wipeAccount(String accountId) => inTurn(accountId, () async {
        await deleteLastKeyChange(accountId);
        await deleteApiKey(accountId);
        await deleteDeviceKey(accountId);
        await deletePendingKey(accountId);
        await deleteRelaySecret(accountId);
      });

  // --- Venue at-rest encryption key ---
  //
  // The root key for the venue device's prefs cipher (see LocalCipher for the
  // honest account of what it protects). Device-scoped, not per-band: it
  // guards the prefs FILE, and there is one of those.

  static const kLocalCipherKey = 'venue_local_cipher_key_v1';

  Future<String?> readLocalCipherKey() => _storage.read(key: kLocalCipherKey);

  Future<void> writeLocalCipherKey(String keyBase64) =>
      _storage.write(key: kLocalCipherKey, value: keyBase64);

  Future<void> deleteLocalCipherKey() =>
      _storage.delete(key: kLocalCipherKey);

  // --- Pre-multi-band slots (unsuffixed) — the boot migration's territory ---

  Future<String?> readLegacyApiKey() => _storage.read(key: kApiKeyBase);

  Future<String?> readLegacyRelaySecret() =>
      _storage.read(key: kRelaySecretBase);

  Future<void> deleteLegacySlots() async {
    await _storage.delete(key: kApiKeyBase);
    await _storage.delete(key: kRelaySecretBase);
  }

  Future<void> wipeAll() => _storage.deleteAll();
}
