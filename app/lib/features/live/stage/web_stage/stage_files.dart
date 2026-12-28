import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/stage_settings.dart';
import '../../../../state/providers.dart';
import 'stage_files_stub.dart'
    if (dart.library.js_interop) 'stage_files_web.dart';
import 'stage_version.g.dart';

/// What [StageFiles] needs from the browser. A seam for tests.
abstract class StageFileSource {
  /// Called when the browser says that the internet is back.
  VoidCallback? onOnline;

  /// The file from the server. Throws when it does not come. With [fresh] the
  /// browser may not answer with what it kept.
  Future<Uint8List> fetch(String name, String version, {required bool fresh});

  /// Keeps [bytes] for as long as the app is open and returns their address.
  String keep(Uint8List bytes, String type);

  /// Tells the stage where the copy of a scene or a vessel is.
  void share(String name, String address);

  void dispose() {}
}

/// Null in the apps: they carry the files.
final stageFileSourceProvider = Provider<StageFileSource?>(
    (ref) => kIsWeb ? openStageFileSource() : null);

final stageFilesProvider = Provider<StageFiles?>((ref) {
  final source = ref.watch(stageFileSourceProvider);
  if (source == null) return null;
  final container = ref.container;
  final look = appStateProvider.select((a) {
    final s = a.settings.stage;
    return (style: s.style, scene: s.scene, vessel: s.vessel);
  });
  final files = StageFiles(source, () {
    final now = container.read(look);
    return stageFilesFor(now.style, now.scene, now.vessel);
  });
  // Through the container: a listener of [ref] rests while no widget watches
  // this provider, and the look changes on other screens than Home.
  final sub = container.listen(look, (_, _) => files.check());
  ref.onDispose(() {
    sub.close();
    files.dispose();
  });
  return files;
});

/// The files this look needs, the most important ones first. "Auto — fits your
/// goal" never picks a vessel with a file of its own.
List<String> stageFilesFor(
        StageStyle style, JarScene scene, JarVessel vessel) =>
    switch (style) {
      StageStyle.classic => const [],
      StageStyle.jar2d => const ['stage.js', 'index.html'],
      StageStyle.jar3d => [
          'stage.js',
          'index.html',
          ...?kStageSceneFiles[scene.wire],
          ...?kStageVesselFiles[vessel.wire],
        ],
    };

/// Keeps the files of the chosen look in the web app, so that a set can start
/// without internet. The browser's own store forgets them after minutes.
///
/// Each file is taken only in the version this app was built with.
class StageFiles {
  StageFiles(this._source, this._wanted) {
    _source.onOnline = check;
  }

  final StageFileSource _source;
  final List<String> Function() _wanted;

  /// Seconds until the next try. The last one repeats.
  static const _retry = [5, 15, 30, 60];

  /// So many times the server may answer with a file of another build. After
  /// that it has a newer app, and the file will not come.
  static const _outdated = 4;

  final _kept = <String, String>{};
  final _refused = <String, int>{};
  final _ready = Completer<void>();
  Completer<void>? _pause;
  var _tries = 0;
  var _started = false;
  var _running = false;
  var _disposed = false;

  /// The address of the kept page, once the page and its script are here.
  String? get page => _kept['index.html'];

  /// Completes when there is a [page].
  Future<void> get ready => _ready.future;

  /// Begins to load, and goes on until everything is here.
  void start() {
    _started = true;
    check();
  }

  /// Looks at once whether something is missing: the look changed, or the
  /// internet is back.
  void check() {
    if (!_started || _disposed) return;
    _tries = 0;
    final pause = _pause;
    if (pause != null) {
      if (!pause.isCompleted) pause.complete();
    } else if (!_running) {
      unawaited(_run());
    }
  }

  void dispose() {
    _disposed = true;
    if (_pause case final pause? when !pause.isCompleted) pause.complete();
    _source.dispose();
  }

  Iterable<String> _missing() => _wanted().where(
      (n) => !_kept.containsKey(n) && (_refused[n] ?? 0) < _outdated);

  Future<void> _run() async {
    _running = true;
    while (!_disposed) {
      final tried = <String>{};
      while (!_disposed) {
        final name = _missing().where((n) => !tried.contains(n)).firstOrNull;
        if (name == null) break;
        tried.add(name);
        await _load(name);
      }
      if (_disposed || _missing().isEmpty) break;
      final seconds = _retry[_tries.clamp(0, _retry.length - 1)];
      _tries++;
      final pause = _pause = Completer<void>();
      final timer = Timer(Duration(seconds: seconds), () {
        if (!pause.isCompleted) pause.complete();
      });
      await pause.future;
      timer.cancel();
      _pause = null;
    }
    _running = false;
  }

  Future<void> _load(String name) async {
    // The page names the address of its script, so the script has to be here.
    final script = _kept['stage.js'];
    if (name == 'index.html' && script == null) return;
    try {
      final version = kStageFileVersions[name]!;
      var bytes = await _source.fetch(name, version,
          fresh: _refused.containsKey(name));
      if (!await _isVersion(name, version, bytes)) {
        _refused[name] = (_refused[name] ?? 0) + 1;
        debugPrint('stage files: $name is of another build');
        return;
      }
      if (_disposed) return;
      if (name == 'index.html') {
        bytes = utf8.encode(utf8.decode(bytes).replaceFirst(
            'src="stage.js?v=${kStageFileVersions['stage.js']}"',
            'src="$script"'));
        _kept[name] = _source.keep(bytes, 'text/html;charset=utf-8');
        _ready.complete();
        return;
      }
      final address =
          _kept[name] = _source.keep(bytes, 'text/javascript;charset=utf-8');
      if (name != 'stage.js') _source.share(name, address);
    } catch (e) {
      debugPrint('stage files: $name did not come: $e');
    }
  }

  /// See versionOf in renderer/build.mjs. A scene or a vessel has its version
  /// in front of the text that it is made from.
  static Future<bool> _isVersion(
      String name, String version, Uint8List bytes) async {
    var start = 0, end = bytes.length;
    if (name.startsWith('scene-') || name.startsWith('vessel-')) {
      final key = name.substring(
          name.startsWith('scene-') ? 'scene-'.length : 0, name.length - 3);
      start = utf8.encode('__stageScene("$key","$version",').length;
      end -= utf8.encode(');\n').length;
      if (end < start) return false;
    }
    late Digest digest;
    final sink = sha256.startChunkedConversion(
        ChunkedConversionSink.withCallback((d) => digest = d.single));
    // In parts, so that a slow phone can draw in between.
    const part = 64 * 1024;
    for (var i = start; i < end; i += part) {
      sink.add(Uint8List.sublistView(bytes, i, i + part < end ? i + part : end));
      await Future<void>.delayed(Duration.zero);
    }
    sink.close();
    return '$digest'.startsWith(version);
  }
}
