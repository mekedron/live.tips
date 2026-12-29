import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart' show Fake;

/// A database whose `users/{uid}/bands` answers like the real one: from the
/// device's own storage first, from the server later. [report] says what
/// arrives and from where.
///
/// Like the real one it also keeps quiet: a listener hears about an answer that
/// changes no document only when it asked for `includeMetadataChanges`.
/// Everything else behaves like [FakeFirebaseFirestore].
class CacheFirstFirestore extends FakeFirebaseFirestore {
  CacheFirstFirestore(this.uid, 
      {this.emptyHistories = false, this.confirmsHistories = true});

  final String uid;

  /// The histories of every band are empty, and this device knew that before:
  /// its own storage says it first, then the server confirms it.
  final bool emptyHistories;

  /// Whether the server gets to confirm [emptyHistories].
  final bool confirmsHistories;

  /// While there is no internet: a band that is written is in the device's own
  /// storage at once, and the write is confirmed when this completes. Works
  /// with [emptyHistories] only.
  Completer<void>? offline;
  final _listeners = <_BandsListener>[];
  ({Map<String, Map<String, dynamic>> bands, bool fromCache})? _latest;

  void report(Map<String, Map<String, dynamic>> bands,
      {required bool fromCache}) {
    _latest = (bands: bands, fromCache: fromCache);
    for (final listener in [..._listeners]) {
      listener.hear(bands, fromCache: fromCache);
    }
  }

  /// Ends every listener of now with an error, as Firestore does. One that
  /// begins later is heard.
  void fail() {
    for (final listener in [..._listeners]) {
      listener.out
        ..addError(FirebaseException(
            plugin: 'cloud_firestore', code: 'permission-denied'))
        ..close();
    }
    _listeners.clear();
  }

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    final inner = super.collection(path);
    return path == 'users' ? _Users(inner, this) : inner;
  }
}

class _BandsListener {
  _BandsListener(this.out, {required this.metadataToo});

  final StreamController<QuerySnapshot<Map<String, dynamic>>> out;
  final bool metadataToo;
  Map<String, Map<String, dynamic>>? _heard;

  void hear(Map<String, Map<String, dynamic>> bands,
      {required bool fromCache}) {
    final before = _heard ?? const {};
    final changed = {...before.keys, ...bands.keys}
        .where((id) => !mapEquals(before[id], bands[id]))
        .length;
    if (_heard != null && changed == 0 && !metadataToo) return;
    _heard = bands;
    out.add(_Answer(bands, changed, fromCache));
  }
}

// Implementing the sealed classes is deliberate, like fake_cloud_firestore's
// own fakes.
// ignore: subtype_of_sealed_class
class _Users extends Fake implements CollectionReference<Map<String, dynamic>> {
  _Users(this.inner, this.db);

  final CollectionReference<Map<String, dynamic>> inner;
  final CacheFirstFirestore db;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      path == db.uid ? _User(inner.doc(path), db) : inner.doc(path);
}

// ignore: subtype_of_sealed_class
class _User extends Fake implements DocumentReference<Map<String, dynamic>> {
  _User(this.inner, this.db);

  final DocumentReference<Map<String, dynamic>> inner;
  final CacheFirstFirestore db;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      path == 'bands'
          ? _Bands(inner.collection(path), db)
          : inner.collection(path);
}

// ignore: subtype_of_sealed_class
class _Bands extends Fake implements CollectionReference<Map<String, dynamic>> {
  _Bands(this.inner, this.db);

  final CollectionReference<Map<String, dynamic>> inner;
  final CacheFirstFirestore db;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      db.emptyHistories ? _BandDoc(inner.doc(path), db) : inner.doc(path);

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    final out = StreamController<QuerySnapshot<Map<String, dynamic>>>();
    final listener = _BandsListener(out, metadataToo: includeMetadataChanges);
    out
      ..onListen = () {
        db._listeners.add(listener);
        if (db._latest case final latest?) {
          listener.hear(latest.bands, fromCache: latest.fromCache);
        }
      }
      ..onCancel = () => db._listeners.remove(listener);
    return out.stream;
  }
}

// ignore: subtype_of_sealed_class
class _BandDoc extends Fake implements DocumentReference<Map<String, dynamic>> {
  _BandDoc(this.inner, this.db);

  final DocumentReference<Map<String, dynamic>> inner;
  final CacheFirstFirestore db;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    await inner.set(data, options);
    if (db.offline case final offline?) {
      final all = await inner.parent.get();
      db.report({for (final doc in all.docs) doc.id: doc.data()},
          fromCache: true);
      await offline.future;
    }
  }

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      path == 'sessions' || path == 'relayTips'
          ? _EmptyHistory(confirmed: db.confirmsHistories)
          : inner.collection(path);
}

// ignore: subtype_of_sealed_class
class _EmptyHistory extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _EmptyHistory({required this.confirmed});

  final bool confirmed;

  @override
  Query<Map<String, dynamic>> orderBy(Object field,
          {bool descending = false}) =>
      this;

  @override
  Query<Map<String, dynamic>> limit(int limit) => this;

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      Stream.fromIterable([
        _Answer(const {}, 0, true),
        // Changes no document, so only who asked for it hears it.
        if (confirmed && includeMetadataChanges) _Answer(const {}, 0, false),
      ]);
}

class _Answer extends Fake implements QuerySnapshot<Map<String, dynamic>> {
  _Answer(Map<String, Map<String, dynamic>> bands, int changed, bool fromCache)
      : docs = [for (final MapEntry(:key, :value) in bands.entries) _Band(key, value)],
        docChanges = List.generate(changed, (_) => _Change()),
        metadata = _Metadata(fromCache);

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  @override
  final List<DocumentChange<Map<String, dynamic>>> docChanges;

  @override
  final SnapshotMetadata metadata;
}

// ignore: subtype_of_sealed_class
class _Band extends Fake
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _Band(this.id, this._data);

  @override
  final String id;
  final Map<String, dynamic> _data;

  @override
  Map<String, dynamic> data() => _data;
}

class _Change extends Fake implements DocumentChange<Map<String, dynamic>> {}

class _Metadata extends Fake implements SnapshotMetadata {
  _Metadata(this.isFromCache);

  @override
  final bool isFromCache;
}
