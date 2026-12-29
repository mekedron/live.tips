import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart' show Fake;

/// A database that answers the `relayTips` queries of a band only when the test
/// says so, by their limit. Without a stored copy, as on a shared device, the
/// tips of a query are gone when it has ended: [running] shows which still run.
/// Everything else behaves like [FakeFirebaseFirestore].
class UncachedTipsFirestore extends FakeFirebaseFirestore {
  final _queries = <int, StreamController<_Answer>>{};

  Set<int> get running => {
        for (final MapEntry(:key, :value) in _queries.entries)
          if (value.hasListener) key,
      };

  void answer(int limit, List<Map<String, dynamic>> tips) =>
      _queries[limit]!.add(_Answer(tips));

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(super.collection(path), this);
}

// Implementing the sealed classes is deliberate, like fake_cloud_firestore's
// own fakes.
// ignore: subtype_of_sealed_class
class _Collection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.inner, this.db);

  final CollectionReference<Map<String, dynamic>> inner;
  final UncachedTipsFirestore db;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _Doc(inner.doc(path), db);

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      inner.snapshots(includeMetadataChanges: includeMetadataChanges);

  @override
  Query<Map<String, dynamic>> orderBy(Object field,
          {bool descending = false}) =>
      inner.id == 'relayTips'
          ? _TipsQuery(db)
          : inner.orderBy(field, descending: descending);
}

// ignore: subtype_of_sealed_class
class _Doc extends Fake implements DocumentReference<Map<String, dynamic>> {
  _Doc(this.inner, this.db);

  final DocumentReference<Map<String, dynamic>> inner;
  final UncachedTipsFirestore db;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(inner.collection(path), db);
}

// ignore: subtype_of_sealed_class
class _TipsQuery extends Fake implements Query<Map<String, dynamic>> {
  _TipsQuery(this.db, [this.max = 0]);

  final UncachedTipsFirestore db;
  final int max;

  @override
  Query<Map<String, dynamic>> limit(int limit) => _TipsQuery(db, limit);

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      (db._queries[max] = StreamController<_Answer>()).stream;
}

class _Answer extends Fake implements QuerySnapshot<Map<String, dynamic>> {
  _Answer(List<Map<String, dynamic>> tips)
      : docs = [for (final tip in tips) _Tip(tip)];

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  /// Every answer brings something new.
  @override
  List<DocumentChange<Map<String, dynamic>>> get docChanges => [_Change()];

  @override
  SnapshotMetadata get metadata => _Metadata();
}

// ignore: subtype_of_sealed_class
class _Tip extends Fake implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _Tip(this._data);

  final Map<String, dynamic> _data;

  @override
  Map<String, dynamic> data() => _data;
}

class _Change extends Fake implements DocumentChange<Map<String, dynamic>> {}

class _Metadata extends Fake implements SnapshotMetadata {
  @override
  bool get isFromCache => false;
}
