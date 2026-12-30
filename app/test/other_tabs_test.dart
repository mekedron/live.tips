import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/other_tabs.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/account/other_tabs_guard.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/route_depth.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'stripe_world.dart' show fakeKey;

/// live.tips open in two tabs of one browser: they share the storage, and each
/// keeps in memory what it read at its start.

const _uid = 'uid_1';
const _other = 'uid_2';

/// The browser: its storage, and the one lock.
class _Browser {
  _Browser(this.prefs);

  final SharedPreferences prefs;
  final tabs = <_Tab>[];
  _Tab? leaving;
  Completer<void>? _over;

  void begin(_Tab tab) {
    leaving = tab;
    _over = Completer();
  }

  void end(_Tab tab) {
    if (leaving != tab) return;
    leaving = null;
    _over!.complete();
  }
}

class _Tab implements OtherTabs {
  _Tab(this.browser) {
    browser.tabs.add(this);
  }

  final _Browser browser;
  final _news = StreamController<void>.broadcast();

  /// The browser has put this tab to sleep: nothing reaches it.
  bool asleep = false;

  void wake() {
    asleep = false;
    _news.add(null);
  }

  @override
  bool get possible => true;

  @override
  Stream<void> get news => _news.stream;

  @override
  String? stored(String key) => browser.prefs.getString(key);

  @override
  Future<void Function()> startLeaving() async {
    browser.begin(this);
    return () => browser.end(this);
  }

  @override
  Future<T?> unlessLeaving<T>(Future<T> Function() work) async =>
      browser.leaving == null ? work() : null;

  @override
  Future<bool> leavingOver() async {
    if (browser.leaving != null) await browser._over!.future;
    return true;
  }
}

/// The server has every change once [through] completes.
class _Copy extends Fake implements StoredCopy {
  _Copy(this.through, this.ending);

  final Future<void> Function() through;
  final Future<void> Function() ending;

  @override
  bool get hasFiles => false;
  @override
  Future<void> flush() => through();
  @override
  Future<void> stop() => ending();
  @override
  Future<void> clear() async {}
  @override
  Future<void>? get underWay => null;
}

/// The sign-out fails before the session has ended.
class _BrokenStore extends LocalStore {
  _BrokenStore(super.prefs, {super.tabs});

  @override
  Future<void> forgetStoppedSets(String uid, {bool leaveNotes = false}) =>
      Future.error(StateError('storage'));
}

class _LiveState extends Fake implements LiveState {}

class _Set extends LiveSessionController {
  @override
  LiveState? build() => _LiveState();

  void close() => state = null;
}

/// One open tab.
class _App {
  _App(this.tab, this.container, this.widget);

  final _Tab tab;
  final ProviderContainer container;
  final Widget widget;
  int reloads = 0;
}

void main() {
  late FakeFirebaseFirestore server;
  late _Browser browser;

  /// What a sign-out waits for: nothing, until a test says so.
  Completer<void>? sent;

  /// What the end of a session waits for.
  Completer<void>? ended;

  setUp(() async {
    server = FakeFirebaseFirestore();
    final store =
        await seededStore(values: {LocalStore.kDeviceKind: 'performer'});
    browser = _Browser(store.prefs);
    sent = null;
    ended = null;
    store.deviceId();
  });

  String device() => LocalStore(browser.prefs).deviceId();
  Future<Map<String, dynamic>?> entry(String id) async =>
      (await server.doc('users/$_uid/devices/$id').get()).data();

  Future<void> signedIn(Map<String, String> slots, {String? open}) async {
    final local = LocalStore(browser.prefs);
    await local.saveAccountSessionSlots(slots);
    await local.saveAccountsDirectory(AccountsDirectory(
      accounts: [
        AppAccount.localProfile(),
        for (final uid in slots.keys)
          AppAccount(id: uid, name: uid, kind: AccountKind.google),
      ],
      activeAccountId: open ?? slots.keys.firstOrNull ?? kLocalAccountId,
    ));
  }

  /// The names of the sessions that asked whether this browser may stay. Only the
  /// new one may.
  final asked = <String?>[];
  Completer<void>? answered;

  Future<_App> start({bool broken = false, bool set = false, String? key}) async {
    final tab = _Tab(browser);
    final local = broken
        ? _BrokenStore(browser.prefs, tabs: tab)
        : LocalStore(browser.prefs, tabs: tab);
    final at = {
      for (final MapEntry(:key, :value)
          in local.readAccountSessionSlots().entries)
        value: key,
    };
    final sessions = AccountSessions(
      readSlots: local.readAccountSessionSlots,
      saveSlots: local.saveAccountSessionSlots,
      openApp: (name) async => SessionHandles(
        auth: MockFirebaseAuth(
            mockUser: MockUser(uid: at[name] ?? _uid),
            signedIn: at.containsKey(name)),
        firestore: server,
        storedCopy: _Copy(() async => sent?.future, () async => ended?.future),
      ),
      closeApp: (_) async {},
    );
    await sessions.restore();
    late final _App app;
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(key),
      accountSessionsProvider.overrideWithValue(sessions),
      otherTabsProvider.overrideWithValue(tab),
      pageReloaderProvider.overrideWithValue(() => app.reloads++),
      accountStandingProvider
          .overrideWithValue((_) async => AccountStanding.stands),
      mayStayProvider.overrideWithValue((uid) async {
        final name = sessions.sessionFor(uid)?.appName;
        asked.add(name);
        await answered?.future;
        if (name != 'acct_slot_new') return false;
        await server
            .doc('users/$uid/devices/${local.deviceId()}')
            .update({'revoked': false});
        return true;
      }),
      describeDeviceProvider.overrideWithValue(() async =>
          const DeviceDescription(name: 'Chrome', platform: 'web')),
      askFirestoreProvider
          .overrideWithValue((_) async => throw StateError('no answer')),
      if (set) liveSessionProvider.overrideWith(_Set.new),
    ]);
    addTearDown(container.dispose);
    container.read(accountsDirectoryProvider);
    app = _App(
      tab,
      container,
      UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          locale: const Locale('en'),
          home: const OtherTabsGuard(
              child: DeviceSessionGuard(child: Scaffold(body: SizedBox()))),
        ),
      ),
    );
    return app;
  }

  Future<void> show(WidgetTester tester, List<_App> apps) async {
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Column(children: [
        for (final app in apps) Expanded(child: app.widget),
      ]),
    ));
    await tester.pumpAndSettle();
  }

  /// Everybody who is awake hears that the storage changed, or comes to the
  /// front.
  Future<void> news(WidgetTester tester) async {
    for (final tab in browser.tabs) {
      if (!tab.asleep) tab._news.add(null);
    }
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  Future<void> pass(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }
  }

  Future<void> end(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  /// Signs out in [app] and stops in the middle of it, until [sent] completes.
  Future<({Future<void> through})> signOutSlowly(WidgetTester tester, _App app) async {
    sent = Completer();
    final done = app.container.read(signOutProvider)();
    await tester.pumpAndSettle();
    expect((await entry(device()))!['signedOut'], isTrue);
    return (through: done);
  }

  group('a sign-out in one tab', () {
    testWidgets('keeps the device out of the list when the other one comes to '
        'the front, and that one follows', (tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final first = await start();
      final second = await start();
      await show(tester, [first, second]);

      final done = await signOutSlowly(tester, first);
      await news(tester);
      expect((await entry(device()))!['signedOut'], isTrue);
      expect(second.reloads, 0, reason: 'the sign-out is not through');

      sent!.complete();
      await pass(tester, 1);
      await done.through;
      await news(tester);
      await pass(tester, 60);
      expect((await entry(device()))!['signedOut'], isTrue);
      expect(second.reloads, greaterThan(0));
      expect(first.reloads, 0);
      await end(tester);
    });

    testWidgets('keeps the notifications off when a tab opens during it',
        (tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final first = await start();
      await show(tester, [first]);
      await server
          .doc('users/$_uid/devices/${device()}')
          .update({'pushEnabled': true});

      final done = await signOutSlowly(tester, first);
      final second = await start();
      await show(tester, [first, second]);
      await pass(tester, 2);
      expect((await entry(device()))!['pushEnabled'], isFalse);

      sent!.complete();
      await pass(tester, 2);
      await done.through;
      await news(tester);
      await pass(tester, 60);
      expect((await entry(device()))!['pushEnabled'], isFalse);
      expect((await entry(device()))!['pushAfterSignIn'], isTrue);
      expect((await entry(device()))!['signedOut'], isTrue);
      expect(second.reloads, greaterThan(0));
      await end(tester);
    });

    testWidgets('that fails brings the device back, and nobody starts anew',
        (tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final first = await start(broken: true);
      final second = await start();
      await show(tester, [first, second]);
      unawaited(
          first.container.read(signOutProvider)().catchError((Object _) {}));
      await pass(tester, 1);
      await news(tester);
      expect(await entry(device()), isNot(contains('signedOut')));
      expect(first.reloads + second.reloads, 0);
      await end(tester);
    });

    testWidgets('that ends with its tab does so, too', (tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final first = await start();
      final second = await start();
      await show(tester, [first, second]);
      unawaited(await signOutSlowly(tester, first)
          .then((done) => done.through.catchError((Object _) {})));

      // The browser frees the lock with the page.
      browser.end(first.tab);
      await show(tester, [second]);
      await news(tester);
      expect(await entry(device()), isNot(contains('signedOut')));
      expect(second.reloads, 0);
      await pass(tester, 10);
      await end(tester);
    });

    testWidgets('is found out by one that slept, before it writes anything',
        (tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final first = await start();
      final second = await start();
      await show(tester, [first, second]);
      second.tab.asleep = true;
      unawaited(first.container.read(signOutProvider)());
      await pass(tester, 1);
      // Its timers run a moment before it hears anything.
      await pass(tester, 600);
      expect(
          await second.container
              .read(accountRegistryProvider)(_uid)
              .register(_uid),
          DeviceEntry.refused);
      expect((await entry(device()))!['signedOut'], isTrue);
      expect(second.reloads, 0);
      second.tab.wake();
      await tester.pumpAndSettle();
      expect(second.reloads, greaterThan(0));
      await end(tester);
    });

    testWidgets('leaves the account alone that is open in the other one',
        (tester) async {
      await signedIn({_uid: 'acct_slot_0', _other: 'acct_slot_1'},
          open: _other);
      final second = await start(set: true);
      await signedIn({_uid: 'acct_slot_0', _other: 'acct_slot_1'});
      final first = await start();
      await show(tester, [first, second]);
      unawaited(first.container.read(signOutProvider)());
      await pass(tester, 1);
      await news(tester);
      expect(second.reloads, 0, reason: 'a set runs there');

      // The summary opens on top of the stage.
      final depth = second.container.read(routeDepthProvider.notifier)
        ..push()
        ..push();
      (second.container.read(liveSessionProvider.notifier) as _Set).close();
      await tester.pumpAndSettle();
      depth.pop();
      await tester.pumpAndSettle();
      expect(second.reloads, 0, reason: 'the summary is on screen');
      depth.pop();
      await tester.pumpAndSettle();
      expect(second.reloads, greaterThan(0));
      final next = LocalStore(browser.prefs).readAccountsDirectory()!;
      expect(next.activeAccountId, _other);
      expect(next.contains(_uid), isFalse);
      await end(tester);
    });
  });

  group('a sign-out of an account that is not open in the other tab', () {
    for (final (name, open) in [
      ('another account', _other),
      ('a profile without an account', kLocalAccountId),
    ]) {
      testWidgets('leaves a form alone there, with $name', (tester) async {
        const slots = {_uid: 'acct_slot_0', _other: 'acct_slot_1'};
        await signedIn(slots, open: open);
        final second = await start();
        await signedIn(slots);
        final first = await start();
        await show(tester, [first, second]);
        second.container.read(routeDepthProvider.notifier).push();
        unawaited(first.container.read(signOutProvider)());
        await pass(tester, 1);
        await news(tester);
        await pass(tester, 600);
        await news(tester);
        expect(second.reloads, 0);

        // Meanwhile it does not bring the device back into the list.
        expect(
            await second.container
                .read(accountRegistryProvider)(_uid)
                .register(_uid),
            DeviceEntry.refused);
        expect((await entry(device()))!['signedOut'], isTrue);

        second.container.read(routeDepthProvider.notifier).pop();
        await tester.pumpAndSettle();
        expect(second.reloads, greaterThan(0));
        expect((await entry(device()))!['signedOut'], isTrue);
        await end(tester);
      });
    }

    testWidgets('leaves the setup of the tip link alone, which is the first '
        'page', (tester) async {
      const slots = {_uid: 'acct_slot_0', _other: 'acct_slot_1'};
      await signedIn(slots, open: kLocalAccountId);
      final second = await start(key: fakeKey('aaaa'));
      await signedIn(slots);
      final first = await start();
      await show(tester, [first, second]);
      final app = second.container.read(appStateProvider.notifier);
      expect(second.container.read(appStateProvider).opensStripeSetup, isTrue);
      unawaited(first.container.read(signOutProvider)());
      await pass(tester, 1);
      await news(tester);
      await pass(tester, 600);
      expect(second.reloads, 0);

      await app.leaveStripeSetup();
      await tester.pumpAndSettle();
      expect(second.reloads, greaterThan(0));
      await end(tester);
    });

    testWidgets('is followed at once when the artist opens that account',
        (tester) async {
      const slots = {_uid: 'acct_slot_0', _other: 'acct_slot_1'};
      await signedIn(slots, open: _other);
      final second = await start();
      await signedIn(slots);
      final first = await start();
      await show(tester, [first, second]);
      second.container.read(routeDepthProvider.notifier).push();
      unawaited(first.container.read(signOutProvider)());
      await pass(tester, 1);
      await news(tester);
      expect(second.reloads, 0);
      unawaited(second.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(_uid));
      await tester.pumpAndSettle();
      expect(second.reloads, greaterThan(0));
      expect((await entry(device()))!['signedOut'], isTrue);
      await end(tester);
    });
  });

  testWidgets('a sign-out of the open account is followed at once, also from a '
      'form', (tester) async {
    await signedIn({_uid: 'acct_slot_0'});
    final first = await start();
    final second = await start();
    await show(tester, [first, second]);
    second.container.read(routeDepthProvider.notifier).push();
    unawaited(first.container.read(signOutProvider)());
    await pass(tester, 1);
    await news(tester);
    expect(second.reloads, greaterThan(0));
    await end(tester);
  });

  testWidgets('a wipe in one tab: the other one follows when it is through, and '
      'the old entry stays out of the list', (tester) async {
    await signedIn({_uid: 'acct_slot_0'});
    final old = device();
    final first = await start();
    final second = await start();
    await show(tester, [first, second]);
    sent = Completer();
    final done =
        first.container.read(deviceKindProvider.notifier).wipeDevice();
    await tester.pumpAndSettle();
    await news(tester);
    expect((await entry(old))!['signedOut'], isTrue);
    expect(second.reloads, 0);

    sent!.complete();
    await pass(tester, 1);
    await done;
    await news(tester);
    expect(second.reloads, greaterThan(0));
    // Signed in again under a new id and in the slot from before: all that the
    // other tab could see of it is the id.
    await signedIn({_uid: 'acct_slot_0'});
    expect(device(), isNot(old));
    expect(
        await second.container
            .read(accountRegistryProvider)(_uid)
            .register(_uid),
        DeviceEntry.refused);
    expect((await entry(old))!['signedOut'], isTrue);
    expect(first.reloads, 0);
    await end(tester);
  });

  testWidgets('nobody starts anew while the other tab still puts things away',
      (tester) async {
    await signedIn({_uid: 'acct_slot_0'});
    final second = await start();
    await show(tester, [second]);
    final through = await _Tab(browser).startLeaving();
    await signedIn({});
    await news(tester);
    expect(second.reloads, 0);
    through();
    await tester.pumpAndSettle();
    expect(second.reloads, 1);
    await end(tester);
  });

  group('the browser was signed out from another device, and two tabs see it', () {
    Future<void> mark() =>
        server.doc('users/$_uid/devices/${device()}').update({'revoked': true});
    Map<String, String> slots() =>
        LocalStore(browser.prefs).readAccountSessionSlots();
    bool inList() => LocalStore(browser.prefs)
        .readAccountsDirectory()!
        .contains(_uid);
    final notice = find.textContaining('This device was signed out');

    setUp(() {
      asked.clear();
      answered = null;
    });

    /// One tab with the session from before, and one with a new sign-in in its
    /// place, which the first one has not heard of.
    Future<(_App, _App)> begin(WidgetTester tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final old = await start();
      await signedIn({_uid: 'acct_slot_new'});
      final fresh = await start();
      old.tab.asleep = true;
      await show(tester, [old, fresh]);
      return (old, fresh);
    }

    Future<void> expectNew(_App old, _App fresh) async {
      expect(slots(), {_uid: 'acct_slot_new'});
      expect(inList(), isTrue);
      expect(fresh.container.read(authControllerProvider).user?.uid, _uid);
      expect((await entry(device()))!['revoked'], isFalse);
      expect(fresh.reloads, 0);
      expect(old.reloads, greaterThan(0));
      expect(notice, findsNothing);
      expect(asked, isNot(contains('acct_slot_0')));
    }

    testWidgets('one of them after a new sign-in: that stays, and the other one '
        'starts anew with it', (tester) async {
      final (old, fresh) = await begin(tester);
      await mark();
      await pass(tester, 5);
      old.tab.wake();
      await pass(tester, 5);
      await expectNew(old, fresh);
      await end(tester);
    });

    testWidgets('and the old one hears of the new sign-in first',
        (tester) async {
      final (old, fresh) = await begin(tester);
      answered = Completer();
      await mark();
      await pass(tester, 1);
      old.tab.wake();
      await pass(tester, 1);
      expect(slots(), {_uid: 'acct_slot_new'});
      answered!.complete();
      await pass(tester, 5);
      await expectNew(old, fresh);
      await end(tester);
    });

    testWidgets('the new sign-in comes while the old one is asking: it stays',
        (tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final old = await start();
      old.tab.asleep = true;
      await show(tester, [old]);
      answered = Completer();
      await mark();
      await pass(tester, 1);
      expect(asked, ['acct_slot_0']);
      await signedIn({_uid: 'acct_slot_new'});
      answered!.complete();
      await pass(tester, 5);
      expect(slots(), {_uid: 'acct_slot_new'});
      expect(inList(), isTrue);
      expect(notice, findsNothing);
      old.tab.wake();
      await pass(tester, 5);
      expect(old.reloads, greaterThan(0));
      await end(tester);
    });

    testWidgets('the new sign-in comes while the old session ends: it stays, '
        'and the old one starts anew with it', (tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final old = await start();
      await show(tester, [old]);
      ended = Completer();
      await mark();
      await pass(tester, 1);
      expect(old.container.read(accountSessionsProvider).isAlive(_uid), isFalse);
      expect(inList(), isTrue);
      await signedIn({_uid: 'acct_slot_new'});
      ended!.complete();
      await pass(tester, 5);
      await news(tester);
      expect(slots(), {_uid: 'acct_slot_new'});
      expect(inList(), isTrue);
      expect(notice, findsNothing);
      expect(old.reloads, greaterThan(0));
      await end(tester);
    });

    testWidgets('and nobody has signed in again: both leave', (tester) async {
      await signedIn({_uid: 'acct_slot_0'});
      final first = await start();
      final second = await start();
      await show(tester, [first, second]);
      await mark();
      await pass(tester, 5);
      await news(tester);
      await pass(tester, 5);
      expect(slots(), isEmpty);
      expect(inList(), isFalse);
      for (final app in [first, second]) {
        expect(
            app.reloads > 0 ||
                app.container.read(authControllerProvider).user == null,
            isTrue);
        await app.container.read(deletedAccountsProvider).look();
      }
      expect(slots(), isEmpty);
      await end(tester);
    });
  });

  group('a sign-in in one tab', () {
    testWidgets('is followed by one that rests without an account',
        (tester) async {
      await signedIn({});
      final second = await start();
      await show(tester, [second]);
      await signedIn({_uid: 'acct_slot_0'});
      await news(tester);
      expect(second.reloads, greaterThan(0));
      await end(tester);
    });

    testWidgets('that came through while the other one started counts, too',
        (tester) async {
      await signedIn({});
      final second = await start();
      await signedIn({_uid: 'acct_slot_0'});
      await show(tester, [second]);
      expect(second.reloads, greaterThan(0));
      await end(tester);
    });

    testWidgets('does not disturb what the artist does in the other one',
        (tester) async {
      await signedIn({});
      final second = await start();
      await show(tester, [second]);
      second.container.read(routeDepthProvider.notifier).push();
      await signedIn({_uid: 'acct_slot_0'});
      await news(tester);
      expect(second.reloads, 0);
      second.container.read(routeDepthProvider.notifier).pop();
      await tester.pumpAndSettle();
      expect(second.reloads, greaterThan(0));
      await end(tester);
    });
  });

  test('a browser that stores nothing is not taken for a wiped one', () async {
    final local = LocalStore(browser.prefs, tabs: _EmptyTab(browser));
    expect(local.lostDeviceId(local.deviceId()), isFalse);
  });

  test('a session that is gone takes only its own slot away', () async {
    // Between the two, another tab has signed in.
    var slots = {_uid: 'acct_slot_0'};
    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (name) async {
        slots = {...slots, _other: 'acct_slot_1'};
        return SessionHandles(auth: MockFirebaseAuth());
      },
      closeApp: (_) async {},
    );
    await sessions.restore();
    expect(slots, {_other: 'acct_slot_1'});
    expect(sessions.anyBegunElsewhere, isTrue);
    expect(sessions.anyEndedElsewhere, isFalse);
  });
}

class _EmptyTab extends _Tab {
  _EmptyTab(super.browser);

  @override
  String? stored(String key) => null;
}
