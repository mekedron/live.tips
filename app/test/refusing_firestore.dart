import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart' show Fake;

/// One device's connection to [server] that the server can refuse.
///
/// Like the real one, and unlike [FakeFirebaseFirestore], it ends every listener
/// with the refusal, and none of them ever hears anything again.
class RefusingFirestore extends Fake implements FirebaseFirestore {
  RefusingFirestore(this.server);

  final FakeFirebaseFirestore server;
  bool _refuses = false;
  final _ends = <void Function()>{};

  /// What is listened to right now, once per listener.
  final open = <String>[];

  /// How many listeners asked while they were refused.
  int refused = 0;

  /// The session of this device is over.
  void refuse() {
    _refuses = true;
    endListeners();
  }

  /// The server lets this device in again. Nobody is told.
  void allow() => _refuses = false;

  /// Refusals can be on their way when the device is let in again already.
  void endListeners() {
    for (final end in [..._ends]) {
      end();
    }
  }

  Stream<T> _listen<T>(String what, Stream<T> Function() source) {
    late final StreamController<T> out;
    StreamSubscription<T>? sub;
    late final void Function() end;
    void close() {
      if (_ends.remove(end)) open.remove(what);
      unawaited(sub?.cancel());
    }

    end = () {
      close();
      out
        ..addError(FirebaseException(
            plugin: 'cloud_firestore', code: 'permission-denied'))
        ..close();
    };
    out = StreamController<T>(
      onListen: () {
        _ends.add(end);
        open.add(what);
        if (_refuses) {
          refused++;
          return end();
        }
        sub = source().listen(out.add);
      },
      onCancel: close,
    );
    return out.stream;
  }

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(server.collection(path), this);

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      _Doc(server.doc(path), this);
}

// Implementing the sealed classes is deliberate, like fake_cloud_firestore's
// own fakes.
// ignore: subtype_of_sealed_class
class _Doc extends Fake implements DocumentReference<Map<String, dynamic>> {
  _Doc(this.inner, this.db);
  final DocumentReference<Map<String, dynamic>> inner;
  final RefusingFirestore db;

  @override
  String get id => inner.id;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(inner.collection(path), db);

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) =>
      inner.set(data, options);

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      db._listen(inner.path, inner.snapshots);
}

// ignore: subtype_of_sealed_class
class _Query extends Fake implements Query<Map<String, dynamic>> {
  _Query(this.query, this.db, this.what);
  final Query<Map<String, dynamic>> query;
  final RefusingFirestore db;
  final String what;

  @override
  Query<Map<String, dynamic>> orderBy(Object field,
          {bool descending = false}) =>
      _Query(query.orderBy(field, descending: descending), db, what);

  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) =>
      _Query(query.where(field, isGreaterThan: isGreaterThan), db, what);

  @override
  Query<Map<String, dynamic>> limit(int limit) =>
      _Query(query.limit(limit), db, '$what, $limit');

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      db._listen(what, query.snapshots);
}

// ignore: subtype_of_sealed_class
class _Collection extends _Query
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.inner, RefusingFirestore db) : super(inner, db, inner.path);
  final CollectionReference<Map<String, dynamic>> inner;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _Doc(inner.doc(path), db);
}
