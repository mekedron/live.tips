import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'transact.dart';

/// What one Firestore instance keeps in the app's files: everything it read,
/// fans' names included, and the changes the server does not have yet.
abstract class StoredCopy {
  factory StoredCopy.of(FirebaseFirestore db) =>
      kIsWeb ? _NoStoredCopy(db) : _FirestoreCopy(db);

  /// Whether there are files at all.
  bool get hasFiles;

  /// Completes once the server has every change made so far. Without internet
  /// that is never.
  Future<void> flush();

  /// Ends every listener. The next use starts the instance again.
  Future<void> stop();

  /// Completes when the plugin is through with what still runs. Until then the
  /// Firebase app has to stay. Null when nothing runs.
  Future<void>? get underWay;

  /// Deletes the files. Fails while the instance runs.
  Future<void> clear();
}

class _FirestoreCopy implements StoredCopy {
  _FirestoreCopy(this._db);

  final FirebaseFirestore _db;

  @override
  bool get hasFiles => true;

  @override
  Future<void> flush() => _db.waitForPendingWrites();

  @override
  Future<void> stop() => stopWithoutTransactions(_db, _db.terminate);

  @override
  Future<void>? get underWay => transactionsUnderWay(_db);

  @override
  Future<void> clear() => _db.clearPersistence();
}

/// The web keeps everything in memory, and an instance that was stopped there
/// cannot be used again.
class _NoStoredCopy implements StoredCopy {
  _NoStoredCopy(this._db);

  final FirebaseFirestore _db;

  @override
  bool get hasFiles => false;

  @override
  Future<void> flush() => _db.waitForPendingWrites();

  @override
  Future<void> stop() async {}

  @override
  Future<void>? get underWay => null;

  @override
  Future<void> clear() async {}
}
