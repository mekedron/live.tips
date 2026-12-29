import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// How long the app waits for one transaction.
const kTransactionPatience = Duration(seconds: 5);

/// Nobody wanted the result any more when the documents had been read.
class TransactionAbandoned implements Exception {
  const TransactionAbandoned();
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
///   while somebody waits, and as long as [wanted] agrees.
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
  try {
    return await db.runTransaction<T>((tx) async {
      inner = null;
      try {
        final docs = [for (final ref in refs) await tx.get(ref)];
        if (late || !(wanted?.call() ?? true)) {
          throw const TransactionAbandoned();
        }
        return apply(tx, docs);
      } catch (e, st) {
        inner = e;
        trace = st;
        rethrow;
      }
    }, maxAttempts: attempts).timeout(patience, onTimeout: () {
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
