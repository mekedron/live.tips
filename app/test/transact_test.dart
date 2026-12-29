import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/transact.dart';

/// A Firestore that writes down what is asked of it, and answers a read in a
/// transaction only when told to.
class _Db extends Fake implements FirebaseFirestore {
  final log = <String>[];
  final answers = <Completer<void>>[];
  final _data = FakeFirebaseFirestore();

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) =>
      transactionHandler(_Tx(this));

  DocumentReference<Map<String, dynamic>> ref(String id) => _data.doc('a/$id');

  Future<void> stop() async => log.add('stop');
}

class _Tx extends Fake implements Transaction {
  _Tx(this.db);
  final _Db db;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
      DocumentReference<T> documentReference) async {
    db.log.add(documentReference.id);
    final answer = Completer<void>();
    db.answers.add(answer);
    await answer.future;
    return documentReference.get();
  }
}

/// An open transaction that asks a stopped instance for a document closes the
/// iPhone app.
void main() {
  test('a transaction asks for nothing more once Firestore is being stopped',
      () async {
    final db = _Db();
    final result = expectLater(
        transact<void>(db, [db.ref('one'), db.ref('two')], (_, _) {}),
        throwsA(isA<TransactionAbandoned>()));
    await pumpEventQueue();
    expect(db.log, ['one']);

    final stopped = stopWithoutTransactions(db, db.stop);
    await pumpEventQueue();
    expect(db.log, ['one'], reason: 'the question under way ends first');
    await expectLater(transact<void>(db, [db.ref('new')], (_, _) {}),
        throwsA(isA<TransactionAbandoned>()));

    db.answers.single.complete();
    await stopped;
    await result;
    expect(db.log, ['one', 'stop']);
  });

  test('also when its answer comes after the stop, or after the time limit',
      () async {
    for (final limit in [true, false]) {
      final db = _Db();
      final result = expectLater(
          transact<void>(db, [db.ref('one'), db.ref('two')], (_, _) {},
              patience: limit
                  ? const Duration(milliseconds: 10)
                  : const Duration(seconds: 5)),
          throwsA(limit
              ? isA<TimeoutException>()
              : isA<TransactionAbandoned>()));
      await pumpEventQueue();
      if (limit) await result;
      await stopWithoutTransactions(db, db.stop,
          patience: const Duration(milliseconds: 20));
      db.answers.single.complete();
      await pumpEventQueue();
      await result;
      expect(db.log, ['one', 'stop']);
    }
  });

  test('an instance that starts again after the stop works', () async {
    final db = _Db();
    await stopWithoutTransactions(db, db.stop);
    final done = transact<int>(db, [db.ref('one')], (_, docs) => docs.length);
    await pumpEventQueue();
    db.answers.single.complete();
    expect(await done, 1);
  });

  test('what the app gave up on is under way until the plugin is through',
      () async {
    final db = _Db();
    expect(transactionsUnderWay(db), isNull);
    await expectLater(
        transact<void>(db, [db.ref('one')], (_, _) {},
            patience: const Duration(milliseconds: 10)),
        throwsA(isA<TimeoutException>()));
    await stopWithoutTransactions(db, db.stop,
        patience: const Duration(milliseconds: 10));

    var through = false;
    unawaited(transactionsUnderWay(db)!.then((_) => through = true));
    await pumpEventQueue();
    expect(through, isFalse);
    db.answers.single.complete();
    await pumpEventQueue();
    expect(through, isTrue);
    expect(transactionsUnderWay(db), isNull);
  });
}
