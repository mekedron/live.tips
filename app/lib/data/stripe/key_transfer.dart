import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';

import '../../domain/stripe_connection.dart';
import '../firebase/device_registry.dart';

/// Moves a Stripe key from one of the artist's devices to another.
///
/// One device shows a code, the other scans it. The code holds a secret that
/// never goes anywhere else. The device that needs the key writes a request to
/// `users/{uid}/keyTransfers/{id}`, whichever of the two scanned. The device
/// that has the key adds it there, sealed with that secret, so the server
/// passes on something it cannot read. The first device deletes the request.

/// How long a code and its request are good for (`keyTransfers` in
/// `firestore.rules`).
const kKeyTransferLifetime = Duration(minutes: 5);

const _codePrefix = 'LTKEY1';

/// What the code on the screen says: `LTKEY1.<id>.<secret>`. Not a web address
/// on purpose: a phone's own camera must not open it and leave the secret in a
/// browser's history.
class KeyTransferCode {
  const KeyTransferCode._(this.id, this._secret);

  factory KeyTransferCode.fresh() {
    final random = Random.secure();
    List<int> bytes(int n) => [for (var i = 0; i < n; i++) random.nextInt(256)];
    return KeyTransferCode._(
      [for (final b in bytes(16)) b.toRadixString(16).padLeft(2, '0')].join(),
      Uint8List.fromList(bytes(32)),
    );
  }

  final String id;
  final Uint8List _secret;

  static final _pattern =
      RegExp('^$_codePrefix' r'\.([A-Za-z0-9-]{20,64})\.([A-Za-z0-9_-]{43})$');

  /// Null for everything else, a code for adding a device included.
  static KeyTransferCode? parse(String raw) {
    final match = _pattern.firstMatch(raw.trim());
    if (match == null) return null;
    try {
      return KeyTransferCode._(match[1]!, base64Url.decode('${match[2]!}='));
    } on FormatException {
      return null; // Its message would hold the secret.
    }
  }

  /// Whether [raw] is meant to be such a code, readable or not. The scanners
  /// for other codes refuse it.
  static bool looksLike(String raw) =>
      raw.trimLeft().toUpperCase().startsWith('$_codePrefix.');

  /// For the picture of the code only.
  String get text =>
      '$_codePrefix.$id.${base64Url.encode(_secret).replaceAll('=', '')}';
}

/// AES-256-GCM under a key derived from the code's secret with HKDF-SHA256.
/// The same Dart code runs on every platform, so what the tests check is what
/// a browser and a phone use.
class KeyTransferCipher {
  const KeyTransferCipher(this.code, {required this.uid});

  final KeyTransferCode code;
  final String uid;

  @visibleForTesting
  static final hkdf =
      DartHkdf(hmac: DartHmac(const DartSha256()), outputLength: 32);
  @visibleForTesting
  static final aesGcm = DartAesGcm.with256bits();

  static const _nonceLength = 12;
  static const _macLength = 16;

  Future<SecretKey> _key() => hkdf.deriveKey(
        secretKey: SecretKey(code._secret),
        nonce: utf8.encode(code.id),
        info: utf8.encode('live.tips stripe key transfer v1'),
      );

  /// Ties the sealed key to this account and this transfer: moved anywhere
  /// else it does not open.
  List<int> get _bound => utf8.encode('$_codePrefix\n$uid\n${code.id}');

  /// Plain base64 of nonce, ciphertext and tag, the only form the rules let
  /// through.
  Future<String> seal(String stripeKey,
      {@visibleForTesting List<int>? nonce}) async {
    final random = Random.secure();
    final box = await aesGcm.encrypt(
      utf8.encode(stripeKey),
      secretKey: await _key(),
      nonce: nonce ??
          [for (var i = 0; i < _nonceLength; i++) random.nextInt(256)],
      aad: _bound,
    );
    return base64.encode(box.concatenation());
  }

  static final _stripeKey = RegExp(r'^rk_(live|test)_[A-Za-z0-9_]+$');

  /// Null when it was not sealed with this code for this account and this
  /// transfer, was changed on the way, or is not a Stripe key.
  Future<String?> open(String sealed) async {
    try {
      final text = utf8.decode(await aesGcm.decrypt(
        SecretBox.fromConcatenation(base64.decode(sealed),
            nonceLength: _nonceLength, macLength: _macLength),
        secretKey: await _key(),
        aad: _bound,
      ));
      return _stripeKey.hasMatch(text) ? text : null;
    } catch (_) {
      // Nothing about it may reach a log.
      return null;
    }
  }
}

enum KeyTransferFailure {
  /// The five minutes are over.
  expired,

  /// No such request in this account, or not one that can be answered: the
  /// devices use different accounts, the code was used before, or the device
  /// that asks is not signed in any more.
  unknown,

  /// The device that asks belongs to a venue.
  venue,
  offline,
}

class KeyTransferException implements Exception {
  const KeyTransferException(this.failure, {this.device});

  final KeyTransferFailure failure;

  /// With [KeyTransferFailure.venue].
  final DeviceInfo? device;

  @override
  String toString() => 'KeyTransferException(${failure.name})';
}

/// Who asks for which band's key.
typedef KeyTransferRequest = ({DeviceInfo device, String bandId});

/// The exchange over Firestore, for the account [uid].
class KeyTransfers {
  KeyTransfers({
    required FirebaseFirestore db,
    required this.uid,
    required this.registry,
  }) : _db = db;

  final FirebaseFirestore _db;
  final String uid;
  final DeviceRegistry registry;

  static const _patience = Duration(seconds: 15);

  DocumentReference<Map<String, dynamic>> _transfer(String id) =>
      _db.doc('users/$uid/keyTransfers/$id');
  DocumentReference<Map<String, dynamic>> _device(String id) =>
      _db.doc('users/$uid/devices/$id');

  // --- The device that needs the key ---

  /// Asks for the key of [bandId]. This device's entry is written again first:
  /// the other device goes by it.
  ///
  /// A transaction, because a plain write
  /// without a network would wait and be sent at some later time.
  Future<void> request(KeyTransferCode code, {required String bandId}) async {
    final doc = _transfer(code.id);
    final taken = await _guard(() async {
      if (!await registry.registerThisDevice(uid).timeout(_patience)) {
        throw const KeyTransferException(KeyTransferFailure.offline);
      }
      return _db.runTransaction<bool>((tx) async {
        if ((await tx.get(doc)).exists) return true;
        tx.set(doc, {
          'deviceId': registry.deviceId,
          'bandId': bandId,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return false;
      }, timeout: _patience);
    });
    if (taken) throw const KeyTransferException(KeyTransferFailure.unknown);
  }

  /// The sealed key, once it is there.
  Stream<String> sealed(KeyTransferCode code) => _transfer(code.id)
      .snapshots()
      .map((snap) => snap.data()?['sealed'])
      .where((sealed) => sealed is String)
      .cast<String>()
      .take(1);

  /// Removes the request. Without a network it goes when there is one again.
  Future<void> forget(KeyTransferCode code) async {
    try {
      await _transfer(code.id).delete();
    } catch (e) {
      // The server removes it after its five minutes.
      debugPrint('key transfer not deleted: ${e.runtimeType}');
    }
  }

  // --- The device that has the key ---

  /// Fires once, when a device answers to the code shown here.
  Stream<void> requested(KeyTransferCode code) =>
      _transfer(code.id).snapshots().where((snap) => snap.exists).take(1);

  /// Who asks, from the server and not from memory: a device may have been
  /// revoked a moment ago. Throws for one that must not get a key.
  Future<KeyTransferRequest> look(KeyTransferCode code) => _guard(() async {
        const server = GetOptions(source: Source.server);
        final transfer =
            await _transfer(code.id).get(server).timeout(_patience);
        final asking = transfer.data()?['deviceId'];
        final device = asking is! String
            ? null
            : await _device(asking).get(server).timeout(_patience);
        return _judge(transfer, device);
      });

  /// Seals [stripeKey] and hands it to [to], if everything [look] found still
  /// holds. Read and written in one transaction, so nothing can change in
  /// between, and nothing is sent later when there is no network now.
  Future<void> send(
    KeyTransferCode code,
    String stripeKey, {
    required KeyTransferRequest to,
  }) async {
    final sealed =
        await KeyTransferCipher(code, uid: uid).seal(stripeKey);
    final refusal =
        await _guard(() => _db.runTransaction<KeyTransferException?>((tx) async {
              final transfer = await tx.get(_transfer(code.id));
              final device = await tx.get(_device(to.device.id));
              // Returned and not thrown: a platform may wrap what a
              // transaction throws.
              try {
                final now = _judge(transfer, device);
                if (now.bandId != to.bandId) {
                  return const KeyTransferException(KeyTransferFailure.unknown);
                }
              } on KeyTransferException catch (e) {
                return e;
              }
              tx.update(transfer.reference, {'sealed': sealed});
              return null;
            }, timeout: _patience));
    if (refusal != null) throw refusal;
  }

  KeyTransferRequest _judge(DocumentSnapshot<Map<String, dynamic>> transfer,
      DocumentSnapshot<Map<String, dynamic>>? entry) {
    final data = transfer.data();
    final fields = entry?.data();
    final bandId = data?['bandId'];
    if (data == null ||
        data['sealed'] != null ||
        bandId is! String ||
        fields == null ||
        entry!.id != data['deviceId'] ||
        entry.id == registry.deviceId) {
      throw const KeyTransferException(KeyTransferFailure.unknown);
    }
    final device = DeviceInfo.fromJson(entry.id, fields);
    if (device.isVenue) {
      throw KeyTransferException(KeyTransferFailure.venue, device: device);
    }
    if (device.revoked) {
      throw const KeyTransferException(KeyTransferFailure.unknown);
    }
    return (device: device, bandId: bandId);
  }

  /// Fires once, when the server's entry of [device] says that the transfer of
  /// [code] ended there with [stripeKey] saved for [bandId]. The key alone
  /// proves nothing: the entry may have listed it before.
  Stream<void> confirmed(
    KeyTransferCode code,
    DeviceInfo device, {
    required String bandId,
    required String stripeKey,
  }) =>
      _device(device.id)
          // What this device remembers of the entry proves nothing.
          .snapshots(includeMetadataChanges: true)
          .where((snap) => !snap.metadata.isFromCache && snap.exists)
          .map((snap) => DeviceInfo.fromJson(snap.id, snap.data()!))
          .where((now) =>
              now.stripeKeyTransfer == code.id &&
              now.hasStripeKey(bandId) &&
              now.stripeKeyHints[bandId] == stripeKeyTail(stripeKey))
          .take(1);

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on KeyTransferException {
      rethrow;
    } on FirebaseException catch (e) {
      // The rules stop serving a request after its five minutes.
      throw KeyTransferException(e.code == 'permission-denied'
          ? KeyTransferFailure.expired
          : KeyTransferFailure.offline);
    } catch (_) {
      throw const KeyTransferException(KeyTransferFailure.offline);
    }
  }
}
