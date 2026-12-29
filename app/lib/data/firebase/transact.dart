import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// How long the app waits for one transaction.
const kTransactionPatience = Duration(seconds: 5);

/// Nobody wanted the result any more when the documents had been read.
class TransactionAbandoned implements Exception {
  const TransactionAbandoned();
}

/// What runs on one Firestore instance.
class _Running {
  final transactions = <Future<void>>{};
  bool ended = false;
}

final _running = Expando<_Running>();

/// Stops [db] with [stop], and no transaction of [transact] asks it for
/// anything from here on.
///
/// The iPhone app closes when an open transaction asks a stopped instance for a
/// document. A time limit in here does not end a transaction down there: it
/// goes on to its next document when an answer comes. So each one looks before
/// it asks, and those under way get [patience] to end.
Future<void> stopWithoutTransactions(
  FirebaseFirestore db,
  Future<void> Function() stop, {
  Duration patience = const Duration(seconds: 1),
}) async {
  final running = _running[db] ??= _Running();
  running.ended = true;
  try {
    await Future.wait([...running.transactions])
        .timeout(patience, onTimeout: () => const []);
    await stop();
  } finally {
    // The next use starts the instance again. What ran before stays ended.
    if (identical(_running[db], running)) _running[db] = null;
  }
}

/// Reads [refs] from the server, then lets [apply] write and answer.
///
/// Three things the plain call does not do:
///
/// * An error keeps its type. On the web everything thrown inside a
///   transaction, a failed read included, comes out as a JavaScript error.
/// * It ends after [patience]. Without that, a dead connection holds the caller
///   for minutes.
/// * It never writes after that. The request may still be on its way and get its
///   answer when the connection is back, so the documents are looked at only
///   while somebody waits, and as long as [wanted] agrees. The same is asked
///   before every read ([stopWithoutTransactions]).
Future<T> transact<T>(
  FirebaseFirestore db,
  List<DocumentReference<Map<String, dynamic>>> refs,
  T Function(Transaction tx, List<DocumentSnapshot<Map<String, dynamic>>> docs)
      apply, {
  Duration patience = kTransactionPatience,
  int attempts = 1,
  bool Function()? wanted,
}) async {
  Object? inner;
  StackTrace? trace;
  var late = false;
  final running = _running[db] ??= _Running();
  void check() {
    if (late || running.ended || !(wanted?.call() ?? true)) {
      throw const TransactionAbandoned();
    }
  }

  check();
  try {
    final transaction = db.runTransaction<T>((tx) async {
      inner = null;
      try {
        final docs = <DocumentSnapshot<Map<String, dynamic>>>[];
        for (final ref in refs) {
          check();
          docs.add(await tx.get(ref));
        }
        check();
        return apply(tx, docs);
      } catch (e, st) {
        inner = e;
        trace = st;
        rethrow;
      }
    }, maxAttempts: attempts);
    late final Future<void> ended;
    ended = transaction
        .then<void>((_) {}, onError: (_) {})
        .whenComplete(() => running.transactions.remove(ended));
    running.transactions.add(ended);
    return await transaction.timeout(patience, onTimeout: () {
      late = true;
      throw TimeoutException('no answer from Firestore', patience);
    });
  } on TimeoutException {
    rethrow;
  } catch (_) {
    if (inner case final error?) {
      Error.throwWithStackTrace(error, trace ?? StackTrace.current);
    }
    rethrow;
  }
}

/// The server was not reached, or was too busy to answer. The same call can
/// work later. Everything else is an answer.
///
/// `unknown` is what an iPhone reports when the connection breaks in the middle
/// of a transaction, and `internal` and `cancelled` say no more than that.
bool isConnectionTrouble(Object error) =>
    error is TimeoutException ||
    error is FirebaseException &&
        const {
          'unavailable',
          'deadline-exceeded',
          'aborted',
          'unknown',
          'internal',
          'cancelled',
        }.contains(error.code);
