import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_version.g.dart';

/// live.tips lets a browser keep a file for some minutes. A new app that asks
/// for the stage under its old address would get the old stage.
void main() {
  const stage = 'assets/stage';
  const web = 'lib/features/live/stage/web_stage';
  const hint = 'run "npm run build" in renderer/ and commit what it writes';
  String version(String text) =>
      sha256.convert(utf8.encode(text)).toString().substring(0, 10);
  String read(String path) => File(path).readAsStringSync();

  test('the address of the page changes with the stage', () {
    final page = read('$stage/index.html');
    final script = read('$stage/stage.js');
    expect(kStageWebPage, 'assets/$stage/index.html?v=${version(page)}',
        reason: hint);
    expect(page, contains('src="stage.js?v=${version(script)}"'), reason: hint);
    final file = RegExp(r'^__stageScene\("[\w-]+","(\w+)",(.*)\);\n$', dotAll: true);
    final parts = Directory(stage)
        .listSync()
        .where((f) => RegExp(r'(scene|vessel)-[\w-]+\.js$').hasMatch(f.path));
    expect(parts, isNotEmpty);
    for (final part in parts) {
      final match = file.firstMatch(read(part.path))!;
      expect(match[1], version(match[2]!), reason: '${part.path}: $hint');
      expect(script, contains(match[1]!), reason: '${part.path}: $hint');
      expect(kStageFileVersions[part.uri.pathSegments.last], match[1],
          reason: hint);
    }
    expect(kStageFileVersions['index.html'], version(page), reason: hint);
    expect(kStageFileVersions['stage.js'], version(script), reason: hint);
    expect(kStageFileVersions, hasLength(parts.length + 2), reason: hint);
  });

  test('the web app opens the page only under that address', () {
    expect(read('$web/iframe_stage_transport_web.dart'),
        contains('..src = kept ?? kStageWebPage'));
    final elsewhere = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            read(f.path).contains('stage/index.html'))
          f.path,
    ];
    // The apps open the file they carry, which has no address in a browser.
    expect(elsewhere..sort(),
        ['$web/stage_transport.dart', '$web/stage_version.g.dart']);
  });
}
