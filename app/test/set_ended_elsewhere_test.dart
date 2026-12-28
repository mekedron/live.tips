import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/classic_stage.dart';
import 'package:live_tips/features/live/stage/web_stage/web_stage.dart';
import 'package:live_tips/features/settings/stage_preview_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';

import 'helpers.dart';
import 'offline_world.dart';

/// Stands in for the plugin that keeps the screen awake.
void _mockWakelock() {
  const codec = StandardMessageCodec();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler(
    'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
    (message) async => codec.encodeMessage(<Object?>[null]),
  );
}

final _message = find.text('It was ended on another device.');
final _openStage = find.byKey(const Key('open-stage'));

extension on Device {
  /// This device's app: Home, which opens the stage.
  Future<void> show() async {
    _mockWakelock();
    await world.tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildLightTheme(),
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open-stage'),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const LiveScreen())),
                child: const Text('Return to session'),
              ),
            ),
          ),
        ),
      ),
    ));
  }

  Future<void> openStage() async {
    await tap(_openStage);
    expect(find.byType(LiveScreen), findsOneWidget);
  }

  Future<void> tap(Finder what) async {
    await world.tester.tap(what);
    await routes();
  }

  /// The stage never comes to rest, so the pages get their time by hand.
  Future<void> routes() async {
    await world.tester.pump();
    await world.tester.pump(const Duration(milliseconds: 400));
    await world.tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tapStop() async {
    await tap(find.byIcon(Icons.stop_rounded));
    await tap(find.text('Stop'));
  }
}

void _expectHomeAlone() {
  expect(_message, findsNothing);
  expect(find.byType(LiveScreen), findsNothing);
  expect(_openStage.hitTestable(), findsOneWidget, reason: 'never a blank app');
}

void main() {
  /// The phone plays, and the tablet shows the same set.
  Future<(Device, Device)> twoDevices(OfflineWorld w,
      {bool stage3d = false}) async {
    final phone = await w.device('dev_phone');
    await phone.goLive();
    final tablet = await w.device('dev_tablet', stage3d: stage3d);
    await tablet.join();
    await tablet.show();
    return (phone, tablet);
  }

  group('a set that another device ends', () {
    for (final stage3d in [true, false]) {
      final style = stage3d ? '3D' : 'classic';
      final doors = {
        'nothing open': (Device d) async {},
        'an open dialog': (Device d) async {
          await d.tap(find.byIcon(Icons.stop_rounded));
          expect(find.text('Stop this session?'), findsOneWidget);
        },
        'an open sheet': (Device d) async {
          await d.tap(find.byIcon(Icons.flag_rounded));
          expect(find.byType(BottomSheet), findsOneWidget);
        },
        'a page over the stage': (Device d) async {
          unawaited(Navigator.of(d.world.tester.element(find.byType(LiveScreen)))
              .push(MaterialPageRoute<void>(
                  builder: (_) => const StagePreviewScreen())));
          await d.routes();
          expect(find.byType(StagePreviewScreen), findsOneWidget);
        },
      };
      for (final MapEntry(key: name, value: open) in doors.entries) {
        offlineTest('$style stage with $name: Home says so until a tap',
            (w) async {
          final (phone, tablet) = await twoDevices(w, stage3d: stage3d);
          await tablet.openStage();
          expect(find.byType(stage3d ? WebStage : ClassicStage), findsOneWidget);
          await open(tablet);

          await phone.stop();
          await tablet.routes();
          expect(find.byType(LiveScreen), findsNothing);
          expect(find.byType(Dialog), findsOneWidget);
          expect(find.byType(BottomSheet), findsNothing);
          expect(find.byType(StagePreviewScreen), findsNothing);
          expect(find.text('This set is over'), findsOneWidget);

          await w.tester.pump(const Duration(minutes: 20));
          await w.tester.tapAt(const Offset(5, 5));
          await tablet.routes();
          expect(_message, findsOneWidget);

          await tablet.tap(find.text('OK'));
          _expectHomeAlone();
        });
      }
    }

    offlineTest('by starting a newer one: Home says so', (w) async {
      final phone = await w.device('dev_phone');
      await phone.goLive();
      await phone.show();
      await phone.openStage();
      await w.live.set({
        ...await w.liveData(),
        'sessionId': 'ses_newer',
        'startedAtMs': DateTime.now().millisecondsSinceEpoch + 1000,
        'leaderDeviceId': 'dev_tablet',
      });
      await w.wait();
      await phone.routes();
      expect(_message, findsOneWidget);
    });

    offlineTest('without the stage open: no message', (w) async {
      final (phone, tablet) = await twoDevices(w);
      await tablet.openStage();
      await tablet.tap(find.byIcon(Icons.arrow_back_rounded));
      await phone.stop();
      await tablet.routes();
      expect(tablet.stage, isNull);
      _expectHomeAlone();
    });

    offlineTest('the message goes when the account changes', (w) async {
      final (phone, tablet) = await twoDevices(w);
      await tablet.openStage();
      await phone.stop();
      await tablet.routes();
      expect(_message, findsOneWidget);
      await tablet.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
      await tablet.routes();
      _expectHomeAlone();
    });
  });

  group('no message', () {
    offlineTest('after "Stop" on this device', (w) async {
      final (_, tablet) = await twoDevices(w);
      await tablet.openStage();
      await tablet.tapStop();
      await w.wait(OfflineWorld.second);
      expect(tablet.stage, isNull);
      expect(find.text('Done'), findsOneWidget, reason: 'the summary');
      expect(_message, findsNothing);
      await tablet.tap(find.text('Done'));
      _expectHomeAlone();
    });

    offlineTest('after a sign-out', (w) async {
      final (_, tablet) = await twoDevices(w);
      await tablet.openStage();
      unawaited(tablet.controller.accountSignedOut(uid, open: true));
      await w.wait(OfflineWorld.second);
      await tablet.routes();
      expect(tablet.stage, isNull);
      _expectHomeAlone();
    });

    offlineTest('when the account was deleted', (w) async {
      final (_, tablet) = await twoDevices(w);
      await tablet.openStage();
      tablet.controller.accountDeleted(uid);
      await tablet.routes();
      expect(tablet.stage, isNull);
      _expectHomeAlone();
    });

    offlineTest('when the account refuses a set that began offline', (w) async {
      final tablet = await w.device('dev_tablet');
      tablet.firestore.offline();
      await tablet.goLive();
      await tablet.show();
      await tablet.openStage();
      tablet.firestore.refuse = firestoreError('permission-denied');
      await w.wait(const Duration(seconds: 40));
      await tablet.routes();
      expect(tablet.stage, isNull);
      _expectHomeAlone();
    });
  });

  group('"Stop" twice', () {
    offlineTest('Home offers nothing afterwards', (w) async {
      final a = await w.device('dev_a');
      final home = a.container.listen(storedSessionProvider, (_, _) {});
      await a.goLive();
      final gate = a.firestore.silence = Completer<void>();
      final first = a.controller.stop();
      await w.wait();
      final second = a.controller.stop();
      await w.wait();
      expect(a.stage, isNotNull, reason: 'the second one waits too');
      gate.complete();
      a.firestore.silence = null;
      await w.wait(OfflineWorld.second);

      expect(a.stage, isNull);
      expect(await first, same(await second));
      expect(a.store.readActiveSession(band), isNull);
      expect(home.read(), isNull,
          reason: 'or Home shows "Resume session" and the bin');
      expect(a.store.readStoppedSets(), isEmpty);
    });

    offlineTest('on a stage that was reopened: one summary, then Home',
        (w) async {
      final a = await w.device('dev_a');
      final home = a.container.listen(storedSessionProvider, (_, _) {});
      await a.goLive();
      await a.show();
      await a.openStage();
      final gate = a.firestore.silence = Completer<void>();
      await a.tapStop();
      await a.tap(find.byIcon(Icons.arrow_back_rounded));
      await a.openStage();
      await a.tapStop();
      gate.complete();
      a.firestore.silence = null;
      await w.wait(OfflineWorld.second);
      await a.routes();

      expect(find.text('Done'), findsOneWidget);
      await a.tap(find.text('Done'));
      _expectHomeAlone();
      expect(home.read(), isNull);
    });
  });

  offlineTest('a sign-out during a stop keeps the tips the server has added',
      (w) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final id = a.stage!.session.id;
    final late = fanTip('relay_late');
    a.onSettle = (_) async {
      await w.setDoc(id).update({
        'tips': [late.toJson()],
      });
      return {'more': false};
    };
    final gate = a.firestore.silence = Completer<void>();
    unawaited(a.controller.stop());
    await w.wait();
    var saved = false;
    unawaited(a.controller.stop(durable: true).then((_) => saved = true));
    await w.wait();
    expect(saved, isFalse);
    gate.complete();
    a.firestore.silence = null;
    await w.wait(OfflineWorld.second);

    expect(saved, isTrue);
    expect((await w.setData(id))!['endedAt'], isNotNull);
    expect(await w.listOf(id), ['relay_late']);
  });
}
