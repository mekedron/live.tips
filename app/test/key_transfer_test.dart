import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/deep_links.dart';
import 'package:live_tips/data/stripe/key_transfer.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'stripe_world.dart';

Uint8List _hex(String hex) => Uint8List.fromList([
      for (var i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ]);

/// The code with the id 000102…0f and the secret 00 01 02 … 1f.
const _id = '000102030405060708090a0b0c0d0e0f';
const _text = 'LTKEY1.$_id.AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');
  const uid = StripeWorld.uid;
  const band = StripeWorld.band;

  group('the code', () {
    test('says the same after being read', () {
      expect(KeyTransferCode.parse(_text)!.text, _text);
      final fresh = KeyTransferCode.fresh();
      final read = KeyTransferCode.parse(' ${fresh.text}\n')!;
      expect(read.id, fresh.id);
      expect(read.text, fresh.text);
      // `keyTransfers` in firestore.rules.
      expect(fresh.id, matches(r'^[A-Za-z0-9-]{20,64}$'));
    });

    test('is another one every time', () {
      final all = {for (var i = 0; i < 50; i++) KeyTransferCode.fresh().text};
      expect(all, hasLength(50));
    });

    test('is nothing a phone can open, and no code for adding a device', () {
      final uri = Uri.tryParse(_text);
      expect(uri?.hasScheme ?? false, isFalse);
      expect(parseLinkCode(_text), isNull);
      expect(parseLinkCode(KeyTransferCode.fresh().text), isNull);
    });

    test('is not any other text', () {
      for (final wrong in [
        '',
        'https://tip.live.tips/link#c=AbCd1234_-ZzYyXxWwVvQq',
        'AbCd1234_-ZzYyXxWwVvQq',
        _text.replaceFirst('LTKEY1', 'LTKEY2'),
        _text.substring(0, _text.length - 1),
        '${_text}A',
        'https://live.tips/$_text',
        'LTKEY1.a/b/$_id.${_text.split('.').last}',
        // Not a last character that 32 bytes can end with.
        '${_text.substring(0, _text.length - 1)}9',
      ]) {
        expect(KeyTransferCode.parse(wrong), isNull, reason: wrong);
      }
    });

    test('is told apart by the other scanners, whole or not', () {
      expect(KeyTransferCode.looksLike(_text), isTrue);
      expect(KeyTransferCode.looksLike(' ltkey1.broken'), isTrue);
      expect(KeyTransferCode.looksLike('AbCd1234_-ZzYyXxWwVvQq'), isFalse);
    });
  });

  group('the encryption', () {
    final code = KeyTransferCode.parse(_text)!;
    final cipher = KeyTransferCipher(code, uid: uid);
    // Computed with Python's `cryptography` and with Node's `crypto`, which
    // agree.
    const sealed =
        'AAECAwQFBgcICQoL8QU1CxvFcd/1R/xHT3x9bfsznZS+tVfeJ+YR/kQjndCiPdzT';

    test('derives keys as RFC 5869, test case 1', () async {
      final derived = await KeyTransferCipher.hkdf.deriveKey(
        secretKey: SecretKey(_hex('0b' * 22)),
        nonce: _hex('000102030405060708090a0b0c'),
        info: _hex('f0f1f2f3f4f5f6f7f8f9'),
      );
      expect(
          await derived.extractBytes(),
          // The first 32 of its 42 bytes: HKDF only appends.
          _hex('3cb25f25faacd57a90434f64d0362f2a'
              '2d2d0a90cf1a5a4c5db02d56ecc4c5bf'));
    });

    test('is AES-256-GCM, test case 16 of its specification', () async {
      final secret = SecretKey(_hex('feffe9928665731c6d6a8f9467308308' * 2));
      final plain = _hex('d9313225f88406e5a55909c5aff5269a'
          '86a7a9531534f7da2e4c303d8a318a72'
          '1c3c0c95956809532fcf0e2449a6b525'
          'b16aedf5aa0de657ba637b39');
      final aad = _hex('feedfacedeadbeeffeedfacedeadbeefabaddad2');
      final box = await KeyTransferCipher.aesGcm.encrypt(plain,
          secretKey: secret, nonce: _hex('cafebabefacedbaddecaf888'), aad: aad);
      expect(
          box.cipherText,
          _hex('522dc1f099567d07f47f37a32a84427d'
              '643a8cdcbfe5c0c97598a2bd2555d1aa'
              '8cb08e48590dbb3da7b08b1056828838'
              'c5f61e6393ba7a0abcc9f662'));
      expect(box.mac.bytes, _hex('76fc6ece0f4e1768cddf8853bb2d551b'));
      expect(
          await KeyTransferCipher.aesGcm
              .decrypt(box, secretKey: secret, aad: aad),
          plain);
    });

    test('gives what two other implementations give', () async {
      expect(
          await cipher.seal(key, nonce: [for (var i = 0; i < 12; i++) i]),
          sealed);
      expect(await cipher.open(sealed), key);
    });

    test('fits the rules and never repeats', () async {
      final all = {for (var i = 0; i < 20; i++) await cipher.seal(key)};
      expect(all, hasLength(20));
      // `keyTransfers` in firestore.rules.
      expect(all, everyElement(matches(r'^[A-Za-z0-9+/=]{40,1000}$')));
      expect(await cipher.open(all.first), key);
      final long = '${fakeKey('abcd')}${'x' * 200}';
      expect(await cipher.seal(long), matches(r'^[A-Za-z0-9+/=]{40,1000}$'));
    });

    test('does not open for another account', () async {
      expect(await KeyTransferCipher(code, uid: 'uid_other').open(sealed),
          isNull);
    });

    test('does not open for another transfer', () async {
      final moved = KeyTransferCode.parse(
          _text.replaceFirst(_id, _id.replaceFirst('00', '01')))!;
      expect(await KeyTransferCipher(moved, uid: uid).open(sealed), isNull);
    });

    test('does not open with another secret', () async {
      final wrong = KeyTransferCode.parse(_text.replaceFirst('.AAEC', '.AAED'))!;
      expect(await KeyTransferCipher(wrong, uid: uid).open(sealed), isNull);
    });

    test('does not open when a single bit was changed, wherever', () async {
      final bytes = base64.decode(sealed);
      for (var i = 0; i < bytes.length; i++) {
        final changed = Uint8List.fromList(bytes)..[i] ^= 1;
        expect(await cipher.open(base64.encode(changed)), isNull, reason: '$i');
      }
      for (final broken in ['', 'AAAA', 'not base64', sealed.substring(4)]) {
        expect(await cipher.open(broken), isNull);
      }
    });

    test('hands over nothing but a restricted Stripe key', () async {
      for (final other in ['hello', 'rk_test_', '$key\n', 'sk${key.substring(2)}']) {
        expect(await cipher.open(await cipher.seal(other)), isNull);
      }
    });
  });

  /// A moved band, a phone that has its key, and a tablet that wants it.
  Future<
      ({
        StripeWorld w,
        StripeDevice phone,
        StripeDevice tablet,
        KeyTransfers has,
        KeyTransfers wants
      })> setUpTwo({DeviceKind tabletKind = DeviceKind.performer}) async {
    final w = StripeWorld()..stripe.allow(key);
    await w.addBand();
    final phone = await w.device();
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    await pumpEventQueue();
    final tablet = await w.device(id: 'tablet', kind: tabletKind);
    return (
      w: w,
      phone: phone,
      tablet: tablet,
      has: phone.container.read(keyTransfersProvider)!,
      wants: tablet.container.read(keyTransfersProvider)!,
    );
  }

  Matcher fails(KeyTransferFailure failure) => throwsA(
      isA<KeyTransferException>().having((e) => e.failure, 'why', failure));

  group('the exchange', () {
    DocumentReference<Map<String, dynamic>> doc(
            StripeWorld w, KeyTransferCode code) =>
        w.db.doc('users/$uid/keyTransfers/${code.id}');

    test('the request says who asks for which band, and no more', () async {
      final t = await setUpTwo();
      final code = KeyTransferCode.fresh();
      await t.wants.request(code, bandId: band);
      final data = (await doc(t.w, code).get()).data()!;
      expect(data.keys, {'deviceId', 'bandId', 'createdAt'});
      expect(data['deviceId'], 'tablet');
      expect(data['bandId'], band);
      expect(data['createdAt'], isA<Timestamp>());
      await expectLater(t.has.requested(code), emits(anything));
    });

    test('the key goes over sealed, and nobody else sees it', () async {
      final t = await setUpTwo();
      final said = <String>[];
      final print = debugPrint;
      debugPrint = (text, {wrapWidth}) => said.add('$text');
      addTearDown(() => debugPrint = print);

      final code = KeyTransferCode.fresh();
      await t.wants.request(code, bandId: band);
      final arrived = t.wants.sealed(code).first;
      final to = await t.has.look(code);
      expect(to.device.id, 'tablet');
      expect(to.bandId, band);
      await t.has.send(code, key, to: to);
      expect(await KeyTransferCipher(code, uid: uid).open(await arrived), key);

      final server = t.w.everythingOnTheServer;
      expect(server, contains(code.id));
      final secret = code.text.split('.').last;
      for (final hidden in [key, secret, base64.encode(utf8.encode(key))]) {
        expect(server, isNot(contains(hidden)));
        expect(said.join('\n'), isNot(contains(hidden)));
      }
      await t.wants.forget(code);
      expect((await doc(t.w, code).get()).exists, isFalse);
    });

    test('a request is answered once', () async {
      final t = await setUpTwo();
      final code = KeyTransferCode.fresh();
      await t.wants.request(code, bandId: band);
      final to = await t.has.look(code);
      await t.has.send(code, key, to: to);
      final sealed = (await doc(t.w, code).get()).data()!['sealed'];
      await expectLater(
          t.has.send(code, key, to: to), fails(KeyTransferFailure.unknown));
      await expectLater(t.has.look(code), fails(KeyTransferFailure.unknown));
      expect((await doc(t.w, code).get()).data()!['sealed'], sealed);
    });

    test('a code is good for one request', () async {
      final t = await setUpTwo();
      final code = KeyTransferCode.fresh();
      await t.wants.request(code, bandId: band);
      await expectLater(t.wants.request(code, bandId: band),
          fails(KeyTransferFailure.unknown));
    });

    test('a venue device is refused, named, and gets nothing', () async {
      final t = await setUpTwo(tabletKind: DeviceKind.venue);
      final code = KeyTransferCode.fresh();
      await t.wants.request(code, bandId: band);
      await expectLater(
          t.has.look(code),
          throwsA(isA<KeyTransferException>()
              .having((e) => e.failure, 'why', KeyTransferFailure.venue)
              .having((e) => e.device?.name, 'device', 'tablet')));
      expect((await doc(t.w, code).get()).data(), isNot(contains('sealed')));
    });

    test('a device nobody knows, this one, and no request at all are refused',
        () async {
      final t = await setUpTwo();
      final code = KeyTransferCode.fresh();
      await expectLater(t.has.look(code), fails(KeyTransferFailure.unknown));
      for (final id in ['stranger', 'phone']) {
        await doc(t.w, code).set({'deviceId': id, 'bandId': band});
        await expectLater(t.has.look(code), fails(KeyTransferFailure.unknown),
            reason: id);
      }
    });

    test('what changed since the question counts: a revoke, the kind, the band',
        () async {
      final t = await setUpTwo();
      final entry = t.w.db.doc('users/$uid/devices/tablet');
      for (final (change, back, failure) in [
        ({'revoked': true}, {'revoked': false}, KeyTransferFailure.unknown),
        (
          {'kind': 'venue'},
          {'kind': 'performer'},
          KeyTransferFailure.venue
        ),
      ]) {
        final code = KeyTransferCode.fresh();
        await t.wants.request(code, bandId: band);
        final to = await t.has.look(code);
        await entry.update(change);
        await expectLater(t.has.look(code), fails(failure));
        await expectLater(t.has.send(code, key, to: to), fails(failure));
        expect((await doc(t.w, code).get()).data(), isNot(contains('sealed')));
        await entry.update(back);
      }
      final code = KeyTransferCode.fresh();
      await t.wants.request(code, bandId: band);
      final to = await t.has.look(code);
      await doc(t.w, code).update({'bandId': 'another'});
      await expectLater(
          t.has.send(code, key, to: to), fails(KeyTransferFailure.unknown));
    });

    test('counts as confirmed only by this transfer, with this key for this band', () async {
      final t = await setUpTwo();
      final code = KeyTransferCode.fresh();
      await t.wants.request(code, bandId: band);
      final to = await t.has.look(code);
      var confirmed = 0;
      final sub = t.has
          .confirmed(code, to.device, bandId: band, stripeKey: key)
          .listen((_) => confirmed++);
      addTearDown(sub.cancel);
      final entry = t.w.db.doc('users/$uid/devices/tablet');
      for (final other in [
        {'stripeKeyBands': <String>[], 'stripeKeyHints': <String, String>{}},
        {
          'stripeKeyBands': [band],
          'stripeKeyHints': {band: 'wxyz'},
        },
        {
          'stripeKeyBands': ['another'],
          'stripeKeyHints': {'another': 'abcd'},
        },
        // The same key, there from before or from another transfer.
        {
          'stripeKeyBands': [band],
          'stripeKeyHints': {band: 'abcd'},
          'stripeKeyTransfer': FieldValue.delete(),
        },
        {
          'stripeKeyBands': [band],
          'stripeKeyHints': {band: 'abcd'},
          'stripeKeyTransfer': _id,
        },
      ]) {
        await entry.update({'stripeKeyTransfer': code.id, ...other});
        await pumpEventQueue();
        expect(confirmed, 0);
      }
      await entry.update({
        'stripeKeyBands': [band],
        'stripeKeyHints': {band: 'abcd'},
        'stripeKeyTransfer': code.id,
      });
      await pumpEventQueue();
      expect(confirmed, 1);
    });
  });

  group('the device that gets the key', () {
    test('checks it, saves it, uses it and says so', () async {
      final t = await setUpTwo();
      expect(t.tablet.app.canChangeStripe, isFalse);
      await t.tablet.stripe.receive(band, key, transfer: _id);
      await pumpEventQueue();
      expect(await t.tablet.key, key);
      expect(t.tablet.app.canChangeStripe, isTrue);
      final entry =
          (await t.w.db.doc('users/$uid/devices/tablet').get()).data()!;
      expect(entry['stripeKeyBands'], [band]);
      expect(entry['stripeKeyHints'], {band: 'abcd'});
      expect(entry['stripeKeyTransfer'], _id);
      expect(t.w.everythingOnTheServer, isNot(contains(key)));
      // The connection is the one the phone made.
      expect(t.w.stripe.endpoints, hasLength(1));
    });

    test('saves nothing that does not fit', () async {
      final t = await setUpTwo();
      final foreign = fakeKey('wxyz');
      final gone = fakeKey('gone');
      final live = fakeKey('live', live: true);
      t.w.stripe
        ..allow(foreign, account: 'B')
        ..allow(live);
      for (final (wrong, why) in [
        (foreign, StripeConnectFailure.account),
        (gone, StripeConnectFailure.invalid),
        (live, StripeConnectFailure.mode),
      ]) {
        await expectLater(
            t.tablet.stripe.receive(band, wrong, transfer: _id),
            throwsA(isA<StripeConnectException>()
                .having((e) => e.failure, 'why', why)
                .having((e) => '$e', 'text', isNot(contains(wrong)))));
        expect(t.tablet.secure.values, isEmpty);
      }
      t.w.stripe.offline = true;
      await expectLater(t.tablet.stripe.receive(band, key, transfer: _id),
          throwsA(isA<StripeConnectException>()));
      expect(t.tablet.secure.values, isEmpty);
      t.w.stripe.offline = false;
      await t.tablet.stripe.receive(band, key, transfer: _id);
      expect(await t.tablet.key, key);
    });

    test('is never a venue device or a guest', () async {
      final t = await setUpTwo(tabletKind: DeviceKind.venue);
      await t.tablet.local.saveDeviceKind(DeviceKind.venue);
      final tablet = await t.w.device(id: 'tablet', restarts: t.tablet);
      await expectLater(tablet.stripe.receive(band, key, transfer: _id), throwsA(anything));
      expect(tablet.secure.values, isEmpty);

      final guest = await t.w.device(id: 'guest', guest: true);
      expect(guest.app.artist, ArtistKind.guest);
      await expectLater(guest.stripe.receive(band, key, transfer: _id), throwsA(anything));
      expect(guest.secure.values, isEmpty);
    });
  });

  test('only a key that works is handed on', () async {
    final t = await setUpTwo();
    expect(await t.phone.stripe.workingKey(band), key);
    expect(await t.tablet.stripe.workingKey(band), isNull);
    t.phone.secure.failing = true;
    expect(await t.phone.stripe.workingKey(band), isNull);
    t.phone.secure.failing = false;
    t.phone.container.read(appStateProvider.notifier).stripeKeyRefused(t.phone.app.keyInUse);
    expect(t.phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
    expect(await t.phone.stripe.workingKey(band), isNull);
  });
}
