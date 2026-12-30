import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/classic_stage.dart';
import 'package:live_tips/features/live/stage/web_stage/web_stage.dart';
import 'package:live_tips/features/settings/stage_preview_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/widgets/live_session_banner.dart';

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
final _playsOn = find.text(
    'Your earlier set is still running on another device or in another tab. '
    'Tap “Join” at the top to go back to it.');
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
            body: Column(
              children: [
                const LiveSessionBanner(),
                TextButton(
                  key: const Key('open-stage'),
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const LiveScreen())),
                  child: const Text('Return to session'),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }

  /// The real Home, on its own.
  Future<void> showHome() async {
    _mockWakelock();
    await world.tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildLightTheme(),
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        home: const Scaffold(body: HomeScreen()),
      ),
    ));
    await routes();
  }

  /// The whole app behind the sign-in, with its tabs and the bar above them.
  Future<void> showApp() async {
    _mockWakelock();
    await world.tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildLightTheme(),
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        home: const AppShell(),
      ),
    ));
    await routes();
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
  expect(_playsOn, findsNothing);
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

  group('a set that began without internet and must give way to one that plays '
      'on elsewhere: Home says so and offers "Join"', () {
    Future<void> expectSaid(Device d) async {
      await d.routes();
      expect(d.stage, isNull);
      expect(find.byType(LiveScreen), findsNothing);
      expect(find.text('This set is over'), findsOneWidget);
      expect(_playsOn, findsOneWidget);
      expect(_message, findsNothing);
      await d.tap(find.text('OK'));
      _expectHomeAlone();
      await d.tap(find.text('Join'));
      expect(find.byType(LiveScreen), findsOneWidget);
      await d.tap(find.byIcon(Icons.arrow_back_rounded));
    }

    offlineTest('after "Stop" and "Go live" on a device that had joined it',
        (w) async {
      final (phone, tablet) = await twoDevices(w);
      final old = phone.stage!.session.id;
      tablet.firestore.offline();
      await tablet.stop();
      await tablet.goLive();
      await tablet.openStage();
      tablet.firestore.online();
      await w.wait(const Duration(seconds: 30));
      await expectSaid(tablet);
      expect(tablet.stage!.session.id, old);
    });

    offlineTest('on a device that did not know of it', (w) async {
      final phone = await w.device('dev_phone');
      await phone.goLive();
      final tablet = await w.device('dev_tablet', offline: true);
      await tablet.goLive();
      await tablet.show();
      await tablet.openStage();
      tablet.firestore.online();
      await w.wait(const Duration(seconds: 10));
      await expectSaid(tablet);
      expect(tablet.stage!.session.id, phone.stage!.session.id);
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

  group('a set that must give way to an older one while its stage is closed', () {
    late Device phone;

    /// The tablet plays a new set without internet, while the phone plays on.
    Future<Device> begun(OfflineWorld w) async {
      phone = await w.device('dev_phone');
      await phone.goLive();
      final tablet = await w.device('dev_tablet');
      await tablet.join();
      tablet.firestore.offline();
      await tablet.stop();
      await tablet.goLive();
      await tablet.showApp();
      return tablet;
    }

    Future<void> online(OfflineWorld w, Device tablet) async {
      tablet.firestore.online();
      await w.wait(const Duration(seconds: 40));
      await tablet.routes();
      expect(tablet.stage, isNull);
    }

    offlineTest('Home says so once and offers "Join"', (w) async {
      final tablet = await begun(w);
      await online(w, tablet);
      expect(_playsOn, findsOneWidget);
      await tablet.tap(find.text('OK'));
      expect(_playsOn, findsNothing);
      await tablet.tap(find.text('Join'));
      expect(find.byType(LiveScreen), findsOneWidget);
      await tablet.tap(find.byIcon(Icons.arrow_back_rounded));
    });

    offlineTest('also after a visit to the stage', (w) async {
      final tablet = await begun(w);
      await tablet.tap(find.textContaining('Return to session'));
      expect(find.byType(LiveScreen), findsOneWidget);
      await tablet.tap(find.byIcon(Icons.arrow_back_rounded));
      expect(find.byType(LiveScreen), findsNothing);
      await online(w, tablet);
      expect(_playsOn, findsOneWidget);
    });

    offlineTest('with the stage open it is said once', (w) async {
      final tablet = await begun(w);
      await tablet.tap(find.textContaining('Return to session'));
      await online(w, tablet);
      expect(find.byType(LiveScreen), findsNothing);
      expect(_playsOn, findsOneWidget);
      await tablet.tap(find.text('OK'));
      expect(_playsOn, findsNothing);
    });

    /// The tablet's artist opens another page on top of the app.
    Future<NavigatorState> anotherPage(OfflineWorld w, Device tablet) async {
      final navigator = Navigator.of(w.tester.element(find.byType(AppShell)));
      unawaited(navigator.push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('a page')))));
      await tablet.routes();
      expect(find.text('a page'), findsOneWidget);
      return navigator;
    }

    /// The set gives way while the artist is on another page.
    Future<NavigatorState> waiting(OfflineWorld w, Device tablet) async {
      final navigator = await anotherPage(w, tablet);
      await online(w, tablet);
      expect(find.text('a page'), findsOneWidget);
      expect(_playsOn, findsNothing);
      return navigator;
    }

    offlineTest('on another page it waits until the artist is back', (w) async {
      final tablet = await begun(w);
      final navigator = await waiting(w, tablet);
      navigator.pop();
      await tablet.routes();
      expect(_playsOn, findsOneWidget);
    });

    offlineTest('nothing is said when the older set is over by then',
        (w) async {
      final tablet = await begun(w);
      final navigator = await waiting(w, tablet);
      await phone.stop();
      navigator.pop();
      await tablet.routes();
      await w.wait(const Duration(seconds: 40));
      await tablet.routes();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_playsOn, findsNothing);
      expect(find.text('Join'), findsNothing);
    });

    offlineTest('nothing is said when the server does not answer then',
        (w) async {
      final tablet = await begun(w);
      final navigator = await waiting(w, tablet);
      tablet.firestore.offline();
      navigator.pop();
      await tablet.routes();
      await w.wait(const Duration(seconds: 40));
      await tablet.routes();
      expect(_playsOn, findsNothing);
      expect(find.text('Join'), findsOneWidget);
    });

    offlineTest('it also waits when the next page opens before the answer',
        (w) async {
      final tablet = await begun(w);
      final navigator = await waiting(w, tablet);
      final answer = Completer<void>();
      tablet.firestore.beforeTransaction = () => answer.future;
      navigator.pop();
      await tablet.routes();
      expect(_playsOn, findsNothing);
      await anotherPage(w, tablet);
      tablet.firestore.beforeTransaction = null;
      answer.complete();
      await w.wait();
      await tablet.routes();
      expect(_playsOn, findsNothing);
      navigator.pop();
      await tablet.routes();
      expect(_playsOn, findsOneWidget);
    });
  });

  offlineTest('the pages around a running set are not drawn anew for a tip',
      (w) async {
    final tablet = await w.device('dev_tablet');
    await tablet.goLive();
    await tablet.showApp();
    var drawn = 0;
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is AppShell) drawn++;
    };
    try {
      for (var i = 0; i < 3; i++) {
        tablet.stripe.next.add(card('cs_$i'));
        await w.wait(const Duration(seconds: 40));
        await tablet.routes();
      }
    } finally {
      debugOnRebuildDirtyWidget = null;
    }
    expect(tablet.stage!.session.tips, hasLength(3));
    expect(drawn, 0);
  });

  group('a set that began offline, when the internet is back', () {
    /// The tablet plays a set that the account does not know, and the phone's
    /// runs there.
    Future<Device> refused(OfflineWorld w, {required bool older}) async {
      final tablet = await w.device('dev_tablet');
      tablet.firestore.offline();
      await tablet.goLive();
      await tablet.show();
      await tablet.openStage();
      final began = tablet.stage!.session.startedAt.millisecondsSinceEpoch;
      await w.live.set({
        'active': true,
        'bandId': band,
        'sessionId': 'ses_phone',
        'startedAtMs': began + (older ? -60000 : 1),
        'currency': 'usd',
        'goalMinor': 1000,
        'leaderDeviceId': 'dev_phone',
        'leaderLeaseUntilMs':
            DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch,
      });
      tablet.firestore.online();
      await w.wait(const Duration(seconds: 40));
      await tablet.routes();
      expect(tablet.stage, isNull);
      expect((await w.liveData())['active'], isTrue);
      return tablet;
    }

    offlineTest('and an older one still runs: Home says that, and not that this '
        'one was ended elsewhere', (w) async {
      await refused(w, older: true);
      expect(_playsOn, findsOneWidget);
      expect(_message, findsNothing);
    });

    offlineTest('and a newer one runs: Home says so', (w) async {
      await refused(w, older: false);
      expect(_message, findsOneWidget);
    });
  });

  group('a set that was resumed offline, when the internet is back', () {
    Future<Device> resumed(
        OfflineWorld w, Future<void> Function() meanwhile) async {
      var tablet = await w.device('dev_tablet');
      await tablet.goLive();
      tablet = await tablet.restart('dev_tablet');
      tablet.firestore.offline();
      unawaited(tablet.controller.resumeStored());
      await w.wait(const Duration(seconds: 12));
      await tablet.show();
      await tablet.openStage();
      await meanwhile();
      tablet.firestore.online();
      await w.wait(const Duration(seconds: 40));
      await tablet.routes();
      expect(tablet.stage, isNull);
      return tablet;
    }

    offlineTest('and it was stopped elsewhere: Home says so', (w) async {
      await resumed(
          w,
          () => w.live.update({
                'active': false,
                'endedAtMs': DateTime.now().millisecondsSinceEpoch,
              }));
      expect(_message, findsOneWidget);
    });

    offlineTest('and the account has no word of any set: no message',
        (w) async {
      await resumed(w, w.live.delete);
      _expectHomeAlone();
    });
  });

  group('"Resume session" on Home', () {
    final resume = find.text('Resume session');

    /// The tablet's app was closed during a set. [meanwhile] happens in the
    /// account before the artist opens it again.
    Future<Device> reopened(
        OfflineWorld w, Future<void> Function(String id) meanwhile) async {
      var tablet = await w.device('dev_tablet');
      await tablet.goLive();
      final id = tablet.stage!.session.id;
      tablet = await tablet.restart('dev_tablet');
      await meanwhile(id);
      await tablet.showHome();
      expect(resume, findsOneWidget);
      return tablet;
    }

    Future<void> stoppedOnPhone(OfflineWorld w) async {
      final phone = await w.device('dev_phone');
      await phone.join();
      await phone.stop();
    }

    Future<void> newer(OfflineWorld w, {required bool active}) async {
      await w.moment();
      final now = DateTime.now().millisecondsSinceEpoch;
      await w.live.set({
        'active': active,
        'bandId': band,
        'sessionId': 'ses_newer',
        'startedAtMs': now,
        'currency': 'usd',
        'goalMinor': 1000,
        'leaderDeviceId': 'dev_phone',
        'leaderLeaseUntilMs': now + 3600000,
      });
    }

    Future<void> expectSaid(Device tablet) async {
      expect(find.text('This set is over'), findsOneWidget);
      expect(_message, findsOneWidget);
      await tablet.tap(find.text('OK'));
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(LiveScreen), findsNothing);
      expect(resume, findsNothing);
      expect(find.text('Go live').hitTestable(), findsOneWidget);
    }

    offlineTest('it was stopped on another device: Home says so', (w) async {
      final tablet = await reopened(w, (_) => stoppedOnPhone(w));
      await tablet.tap(resume);
      await w.wait(OfflineWorld.second);
      await expectSaid(tablet);
    });

    offlineTest('from the question of "Go live", too', (w) async {
      final tablet = await reopened(w, (_) => stoppedOnPhone(w));
      await tablet.tap(find.text('Go live'));
      await tablet.tap(find.text('Resume it'));
      await w.wait(OfflineWorld.second);
      await tablet.routes();
      await expectSaid(tablet);
    });

    offlineTest('a newer one has ended since: Home says so', (w) async {
      final tablet = await reopened(w, (_) => newer(w, active: false));
      await tablet.tap(resume);
      await w.wait(OfflineWorld.second);
      await expectSaid(tablet);
    });

    offlineTest('the stage was opened meanwhile: Home says so once',
        (w) async {
      final tablet = await reopened(w, (_) => stoppedOnPhone(w));
      final gate = tablet.firestore.silence = Completer<void>();
      await tablet.tap(resume);
      await tablet.tap(find.textContaining('Return to session'));
      expect(find.byType(LiveScreen), findsOneWidget);
      gate.complete();
      await w.wait(OfflineWorld.second);
      await tablet.routes();
      await expectSaid(tablet);
    });

    offlineTest('it still runs on another device: the stage, no message',
        (w) async {
      final tablet = await reopened(
          w,
          (_) => w.live.update({
                'leaderDeviceId': 'dev_phone',
                'leaderLeaseUntilMs':
                    DateTime.now().millisecondsSinceEpoch + 3600000,
              }));
      await tablet.tap(resume);
      await w.wait(OfflineWorld.second);
      await tablet.routes();
      expect(find.byType(LiveScreen), findsOneWidget);
      expect(_message, findsNothing);
      await w.tester.pumpWidget(const SizedBox());
    });

    offlineTest('a newer one runs on another device: "already running"',
        (w) async {
      final tablet = await reopened(w, (_) => newer(w, active: true));
      await tablet.tap(resume);
      await w.wait();
      expect(find.textContaining('already running'), findsOneWidget);
      expect(_message, findsNothing);
    });

    offlineTest('no internet: the stage, no message', (w) async {
      final tablet = await reopened(w, (_) => stoppedOnPhone(w));
      tablet.firestore.offline();
      await tablet.tap(resume);
      await w.wait(const Duration(seconds: 12));
      await tablet.routes();
      expect(find.byType(LiveScreen), findsOneWidget);
      expect(_message, findsNothing);
      await w.tester.pumpWidget(const SizedBox());
    });

    offlineTest('the account refuses: another message', (w) async {
      final tablet = await reopened(w, (_) => stoppedOnPhone(w));
      tablet.firestore.refuse = firestoreError('permission-denied');
      await tablet.tap(resume);
      await w.wait(OfflineWorld.second);
      expect(find.textContaining('could not do this right now'),
          findsOneWidget);
      expect(_message, findsNothing);
      expect(resume, findsOneWidget);
    });

    offlineTest('the account changed meanwhile: no message', (w) async {
      final tablet = await reopened(w, (_) => stoppedOnPhone(w));
      final gate = tablet.firestore.silence = Completer<void>();
      await tablet.tap(resume);
      await tablet.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
      gate.complete();
      await w.wait(OfflineWorld.second);
      expect(tablet.stage, isNull);
      expect(_message, findsNothing);
    });

    for (final finished in [true, false]) {
      offlineTest(
          'the app was closed during a "Stop" here, which is '
          '${finished ? '' : 'not '}finished before the tap: no message',
          (w) async {
        var tablet = await w.device('dev_tablet');
        await tablet.goLive();
        tablet.firestore.silence = Completer<void>();
        // It dies with the app.
        unawaited(tablet.controller.stop().then((_) {}, onError: (_) {}));
        await w.wait();
        tablet = await tablet.restart('dev_tablet');
        if (finished) {
          await tablet.container.read(setSettlerProvider).run();
          await w.wait();
          expect((await w.liveData())['active'], isFalse);
          expect(tablet.store.readStoppedSets(), isEmpty);
        }
        await tablet.showHome();
        await tablet.tap(resume);
        await w.wait(OfflineWorld.second);
        expect((await w.liveData())['active'], isFalse);
        expect(tablet.stage, isNull);
        expect(resume, findsNothing);
        expect(_message, findsNothing);
      });
    }
  });

  group('a sign-out during a stop', () {
    final late = fanTip('relay_late');

    /// Signs out while the first stop still waits. [meanwhile] happens in the
    /// account before the stop gets there.
    Future<({String id, Object? error})> signOut(
      OfflineWorld w, {
      Future<Map<String, dynamic>> Function(String id)? onSettle,
      Future<void> Function(String id)? meanwhile,
      bool offline = false,
    }) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      if (onSettle != null) a.onSettle = (_) => onSettle(id);
      final gate = a.firestore.silence = Completer<void>();
      unawaited(a.controller.stop());
      await w.wait();
      Object? error;
      var done = false;
      unawaited(a.controller.stop(durable: true).then((_) => done = true,
          onError: (Object e) {
        error = e;
        done = true;
      }));
      await w.wait();
      expect(done, isFalse, reason: 'it waits for the first stop');
      await meanwhile?.call(id);
      if (offline) a.firestore.offline();
      gate.complete();
      a.firestore.silence = null;
      await w.wait(const Duration(seconds: 30));
      expect(done, isTrue);
      expect(a.stage, isNull);
      return (id: id, error: error);
    }

    Future<void> serverAdds(OfflineWorld w, String id) =>
        w.setDoc(id).update({
          'tips': [late.toJson()],
        });

    final answers = {
      'answers at once': () async => {'more': false},
      'answers late': () => Future.delayed(
          const Duration(seconds: 20), () => {'more': false}),
      'answer is lost': () async => throw TimeoutException('lost'),
    };
    for (final MapEntry(key: name, value: answer) in answers.entries) {
      offlineTest('keeps the tips the server has added: the $name', (w) async {
        var added = false;
        final (:id, :error) = await signOut(w, onSettle: (id) async {
          // Only once: a second time would hide that the tip was lost.
          if (!added) await serverAdds(w, id);
          added = true;
          return answer();
        });
        expect(error, isNull);
        expect((await w.setData(id))!['endedAt'], isNotNull);
        expect(await w.listOf(id), ['relay_late']);
      });
    }

    offlineTest('keeps the longer list of the device that ended the set first',
        (w) async {
      final (:id, :error) = await signOut(
        w,
        onSettle: (_) async => throw TimeoutException('lost'),
        meanwhile: (id) async {
          final end = DateTime.now().millisecondsSinceEpoch - 1;
          await w.live.update({
            'active': false,
            'endedAtMs': end,
            'leaderDeviceId': 'dev_other',
          });
          await w.setDoc(id).update({'endedAt': end});
          await serverAdds(w, id);
        },
      );
      expect(error, isNull);
      expect(await w.listOf(id), ['relay_late']);
    });

    offlineTest('gets the error when the set cannot be saved', (w) async {
      final (:id, :error) = await signOut(w, offline: true);
      expect(error, isA<ArchiveNotCommittedException>());
      expect((await w.setData(id))!['endedAt'], isNull);
    });
  });
}
