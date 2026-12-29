import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/transact.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/key_transfer.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/state/terms_notice.dart';

import 'helpers.dart';

const _uid = 'uid_1';
const _band = 'acc_1';

/// Holds back the answer to every read in a transaction, like a connection
/// that hangs, and writes down what a transaction asks for and writes.
class _Db extends FakeFirebaseFirestore {
  final log = <String>[];
  var answer = Completer<void>();

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) =>
      transactionHandler(_Tx(this));
}

class _Tx extends Fake implements Transaction {
  _Tx(this.db);
  final _Db db;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
      DocumentReference<T> documentReference) async {
    db.log.add('read ${documentReference.parent.id}');
    await db.answer.future;
    return documentReference.get();
  }

  @override
  Transaction set<T>(DocumentReference<T> documentReference, T data,
      [SetOptions? options]) {
    db.log.add('write ${documentReference.parent.id}');
    return this;
  }

  @override
  Transaction update(
      DocumentReference documentReference, Map<Object, Object?> data) {
    db.log.add('write ${documentReference.parent.id}');
    return this;
  }
}

/// The iPhone app closes when an open transaction asks a stopped Firestore for
/// anything, and a sign-out stops it. The plugin itself cannot run in a test.
void main() {
  final code = KeyTransferCode.fresh();

  KeyTransfers transfers(_Db db, String device) => KeyTransfers(
        db: db,
        uid: _uid,
        registry: DeviceRegistry(
          db: db,
          deviceId: device,
          describe: () async =>
              const DeviceDescription(name: 'Phone', platform: 'ios'),
        ),
      );

  /// What the call comes to is checked where it says something to the artist.
  final calls = <String, Future<Object?> Function(_Db db)>{
    'the terms notice': (db) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(recordTermsNoticeShownProvider)(
          TermsNoticeTarget(accountId: _uid, db: db), 'en');
      return null;
    },
    'the end of a disconnect': (db) async {
      final repo = FirestoreRepository(
        uid: _uid,
        db: db,
        local: await seededStore(),
        resolveSecure: FakeSecureStore.new,
      );
      addTearDown(repo.dispose);
      return repo.clearDisconnectedTipJar(_band, 'plink_1');
    },
    'the request for a key': (db) =>
        transfers(db, 'tablet').request(code, bandId: _band),
    'the sending of a key': (db) async {
      const tablet = {'name': 'Tablet', 'platform': 'ios', 'revoked': false};
      await db.doc('users/$_uid/devices/tablet').set(tablet);
      await db
          .doc('users/$_uid/keyTransfers/${code.id}')
          .set({'deviceId': 'tablet', 'bandId': _band});
      await transfers(db, 'phone').send(code, 'rk_test_x', to: (
        device: DeviceInfo.fromJson('tablet', tablet),
        bandId: _band,
      ));
      return null;
    },
  };

  for (final MapEntry(key: name, value: call) in calls.entries) {
    test('a sign-out during $name: nothing is asked or written after it',
        () async {
      final db = _Db();
      await db.doc('users/$_uid/bands/$_band').set({
        'name': 'Foxes',
        'createdAtMs': 1,
        'tipJar': const TipJar(
          productId: 'prod_1',
          priceId: 'price_1',
          paymentLinkId: 'plink_1',
          url: 'https://buy.stripe.com/x',
          currency: 'eur',
          displayName: 'Foxes',
          livemode: true,
        ).toJson(),
      });
      if (name == 'the request for a key') {
        // The entry of the device is there: only the request is a transaction.
        await db.doc('users/$_uid/devices/tablet').set({'revoked': false});
      }
      Object? error;
      final done = call(db).then<void>((_) {}, onError: (Object e) => error = e);
      while (db.log.isEmpty) {
        await pumpEventQueue();
      }
      expect(db.log, hasLength(1));

      await stopWithoutTransactions(db, () async => db.log.add('stop'),
          patience: const Duration(milliseconds: 20));
      db.answer.complete();
      await done;
      await pumpEventQueue();
      expect(db.log, [startsWith('read'), 'stop']);
      if (name.endsWith('a key')) {
        expect(
            error,
            isA<KeyTransferException>().having(
                (e) => e.failure, 'failure', KeyTransferFailure.offline));
      }
    });
  }
}
