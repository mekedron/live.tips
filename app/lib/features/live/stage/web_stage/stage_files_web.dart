// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'stage_files.dart';
import 'stage_version.g.dart';

StageFileSource openStageFileSource() => _BrowserStageFiles();

/// Loads the stage's files with fetch and keeps them as blobs of this page. A
/// blob lives until the app is closed and has the origin of the app, so the
/// stage that opens from one can still talk to it.
class _BrowserStageFiles extends StageFileSource {
  _BrowserStageFiles() {
    _onOnline = ((web.Event _) => onOnline?.call()).toJS;
    web.window.addEventListener('online', _onOnline);
    // Read by renderer/src/stage3d/scenes/files.js.
    web.window.setProperty(
        '__stageFiles'.toJS,
        JSObject()
          ..setProperty('from'.toJS, _from.toJS)
          ..setProperty('kept'.toJS, _shared));
  }

  /// For a file on a very slow connection. One that hangs is asked for again.
  static const _patience = Duration(minutes: 3);

  final _from =
      Uri.parse(web.document.baseURI).resolve(kStageWebPage).resolve('.').toString();
  final _shared = JSObject();
  late final JSFunction _onOnline;

  @override
  Future<Uint8List> fetch(String name, String version,
      {required bool fresh}) async {
    // Not AbortSignal.timeout: Safari 15 does not have it.
    final giveUp = web.AbortController();
    final timer = Timer(_patience, () => giveUp.abort());
    try {
      final response = await web.window
          .fetch(
              '$_from$name?v=$version'.toJS,
              web.RequestInit(
                // Whatever Home still loads goes first.
                priority: 'low',
                cache: fresh ? 'reload' : 'default',
                signal: giveUp.signal,
              ))
          .toDart;
      if (!response.ok) throw StateError('status ${response.status}');
      return (await response.arrayBuffer().toDart).toDart.asUint8List();
    } finally {
      timer.cancel();
    }
  }

  @override
  String keep(Uint8List bytes, String type) => web.URL.createObjectURL(
      web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: type)));

  @override
  void share(String name, String address) =>
      _shared.setProperty(name.toJS, address.toJS);

  @override
  void dispose() => web.window.removeEventListener('online', _onOnline);
}
