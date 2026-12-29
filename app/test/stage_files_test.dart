import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/features/live/stage/classic_stage.dart';
import 'package:live_tips/features/live/stage/jar_stage_view.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_bridge_codec.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_files.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_transport.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_version.g.dart';
import 'package:live_tips/features/live/stage/web_stage/web_stage.dart';

import 'helpers.dart';
import 'stage_switching_test.dart' show FakeStageTransport, snap;

/// The server and the browser, with the real files of the stage.
class FakeSource extends StageFileSource {
  var online = true;

  /// Files that the server has in another build.
  final outdated = <String>{};
  final asked = <String>[];
  final fresh = <String>[];
  final kept = <String, String>{};
  final shared = <String, String>{};

  @override
  Future<Uint8List> fetch(String name, String version,
      {required bool fresh}) async {
    asked.add(name);
    if (fresh) this.fresh.add(name);
    if (!online) throw const SocketException('offline');
    final bytes = File('assets/stage/$name').readAsBytesSync();
    if (outdated.contains(name)) bytes[bytes.length ~/ 2] ^= 1;
    return bytes;
  }

  @override
  String keep(Uint8List bytes, String type) {
    final address = 'blob:${kept.length}';
    kept[address] = utf8.decode(bytes);
    return address;
  }

  @override
  void share(String name, String address) => shared[name] = address;
}

/// What the web transport says about its files, see
/// iframe_stage_transport_web.dart.
class WebTransport extends FakeStageTransport {
  WebTransport(this.files) : _fromKept = files.page != null;
  final StageFiles files;
  bool _fromKept;
  var _answered = false;

  @override
  bool get filesMissing => !_answered && !_fromKept;

  @override
  Future<void> reload() async {
    await super.reload();
    _answered = false;
    _fromKept |= files.page != null;
  }

  void start() {
    _answered = true;
    receive({'type': 'hello', 'protocol': kStageProtocolVersion});
    receive({'type': 'ready'});
    receive({'type': 'drawn'});
  }
}

void main() {
  late FakeSource source;
  late List<String> wanted;
  late StageFiles files;

  setUp(() {
    source = FakeSource();
    wanted = stageFilesFor(StageStyle.jar3d, JarScene.pub, JarVessel.chest);
    files = StageFiles(source, () => wanted);
  });

  test('a look needs the page, its scene and its vessel', () {
    expect(wanted,
        ['stage.js', 'scene-pub.js', 'vessel-chest.js']);
    expect(stageFilesFor(StageStyle.jar3d, JarScene.fair, JarVessel.mug), [
      'stage.js', 'scene-fair-set.js', 'scene-fair.js', //
    ]);
    expect(stageFilesFor(StageStyle.classic, JarScene.fair, JarVessel.chest),
        isEmpty);
    final scenes = {for (final s in JarScene.values) s.wire};
    final vessels = {for (final v in JarVessel.values) v.wire};
    expect(scenes, containsAll(kStageSceneFiles.keys));
    expect(vessels, containsAll(kStageVesselFiles.keys));
  });

  test('"Auto" never picks a vessel with a file of its own', () {
    for (var goal = 1; goal < 20000; goal += 7) {
      expect(kStageVesselFiles,
          isNot(contains(JarVessel.auto.resolveForGoal(goal * 100, 'eur').wire)));
    }
  });

  test('nothing is asked for before the start', () {
    fakeAsync((async) {
      files.check();
      async.elapse(const Duration(minutes: 5));
      expect(source.asked, isEmpty);
    });
  });

  // Cloudflare writes its own scripts into every page of live.tips, so a page
  // from the server never has the content that it was built with.
  test('no page is asked for, only scripts', () {
    for (final style in StageStyle.values) {
      for (final scene in JarScene.values) {
        for (final vessel in JarVessel.values) {
          expect(stageFilesFor(style, scene, vessel), everyElement(endsWith('.js')));
        }
      }
    }
  });

  test('keeps the page with its script, the scene and the vessel', () {
    fakeAsync((async) {
      files.start();
      async.elapse(const Duration(seconds: 1));
      expect(source.asked, wanted);
      final page = source.kept[files.page]!;
      final script = RegExp(r'<script src="([^"]+)">').firstMatch(page)![1];
      expect(source.kept[script],
          File('assets/stage/stage.js').readAsStringSync());
      expect(source.shared.keys, ['scene-pub.js', 'vessel-chest.js']);
      async.elapse(const Duration(hours: 2));
      expect(source.asked, wanted, reason: 'nothing is loaded twice');
    });
  });

  test('a new scene is loaded at once, and only that', () {
    fakeAsync((async) {
      files.start();
      async.elapse(const Duration(seconds: 1));
      source.asked.clear();
      wanted = stageFilesFor(StageStyle.jar3d, JarScene.fair, JarVessel.mug);
      files.check();
      async.elapse(const Duration(seconds: 1));
      expect(source.asked, ['scene-fair-set.js', 'scene-fair.js']);
    });
  });

  test('without internet it asks again, and at once when it is back', () {
    fakeAsync((async) {
      source.online = false;
      files.start();
      async.elapse(const Duration(minutes: 3));
      expect(source.asked.where((n) => n == 'stage.js').length, 6,
          reason: 'after 5, 15, 30, 60 and 60 seconds');
      expect(files.page, isNull);
      source.online = true;
      source.onOnline!();
      async.elapse(const Duration(seconds: 1));
      expect(files.page, isNotNull);
    });
  });

  test('a file of another build is refused, and given up after four', () {
    for (final name in ['stage.js', 'scene-pub.js']) {
      final source = FakeSource()..outdated.add(name);
      final files = StageFiles(source, () => wanted);
      fakeAsync((async) {
        files.start();
        async.elapse(const Duration(hours: 1));
        expect(source.asked.where((n) => n == name), hasLength(4));
        expect(source.fresh, hasLength(3), reason: 'past the browser store');
        expect(source.shared, isNot(contains(name)));
        expect(files.page, name == 'scene-pub.js' ? isNotNull : isNull);
      });
    }
  });

  group('a set that started without the files', () {
    late ProviderContainer container;
    late List<WebTransport> stages;

    Widget view({int total = 5000}) => ProviderScope(
          overrides: [
            stageCapabilityProvider.overrideWithValue(true),
            stageFilesProvider.overrideWithValue(files),
            stageTransportFactoryProvider.overrideWithValue(() {
              stages.add(WebTransport(files));
              return stages.last;
            }),
          ],
          child: MaterialApp(
            localizationsDelegates: kTestL10nDelegates,
            home: Scaffold(
              body: Consumer(builder: (context, ref, _) {
                container = ProviderScope.containerOf(context);
                return JarStageView(
                  snapshot: snap(total: total),
                  tips: const [],
                  tipSerial: 0,
                  config: const StageSettings(),
                );
              }),
            ),
          ),
        );

    bool broken() => container.read(stageHealthProvider).webViewBroken;

    Future<void> run(WidgetTester tester, int seconds) async {
      for (var i = 0; i < seconds; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
    }

    Future<void> hash(WidgetTester tester) async {
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 1));
      }
    }

    // In the test itself, so that its futures follow the clock of the test.
    void open() => files = StageFiles(source, () => wanted);

    setUp(() => stages = []);
    tearDown(() => files.dispose());

    testWidgets('gets the stage when they are here, with the amount of now', (
      tester,
    ) async {
      open();
      source.online = false;
      await tester.pumpWidget(view());
      await run(tester, 17);
      expect(find.byType(ClassicStage), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      await tester.pumpWidget(view(total: 8000));
      await run(tester, 90);
      expect(stages, hasLength(1), reason: 'nothing to show yet');

      source.online = true;
      source.onOnline!();
      await hash(tester);
      expect(find.byType(WebStage), findsOneWidget);
      stages.last.start();
      await tester.pump();
      final state = stages.last.ofType('init').single['state'];
      expect(state['jarPct'], closeTo(0.8, 1e-9));
      expect(broken(), isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('stays simple on a device that cannot show it, told once', (
      tester,
    ) async {
      open();
      source.online = false;
      await tester.pumpWidget(view());
      await run(tester, 17);
      source.online = true;
      source.onOnline!();
      await hash(tester);
      expect(stages, hasLength(2));
      await run(tester, 17);
      expect(broken(), isTrue);
      expect(find.byType(SnackBar), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        source.onOnline!();
        await run(tester, 70);
      }
      expect(stages, hasLength(2), reason: 'no loop');
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(ClassicStage), findsOneWidget);
    });

    testWidgets('files that come late do not undo a real failure', (
      tester,
    ) async {
      open();
      source.online = false;
      await tester.pumpWidget(view());
      await run(tester, 17);
      container.read(stageHealthProvider.notifier)
        ..reset()
        ..reportWebViewFailure();
      source.online = true;
      source.onOnline!();
      await hash(tester);
      expect(files.page, isNotNull);
      expect(broken(), isTrue);
    });

    testWidgets('a device that fails with its files is not tried again', (
      tester,
    ) async {
      open();
      files.start();
      await tester.pumpWidget(view());
      await hash(tester);
      stages.last.start();
      stages.last.receive({'type': 'error', 'message': 'x', 'fatal': true});
      await run(tester, 9);
      expect(broken(), isTrue);
      await run(tester, 120);
      expect(stages, hasLength(1));
    });
  });
}
