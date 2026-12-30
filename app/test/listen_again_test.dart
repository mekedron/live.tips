import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'offline_world.dart' show fanTip;
import 'refusing_firestore.dart';

const _uid = 'uid_cloud';
const _band = 'users/$_uid/bands/b1';

class _Auth extends FakeAuthService {
  _Auth() : super(user: const AuthUser(uid: _uid, kind: AccountKind.google));

  final news = StreamController<AuthUser?>.broadcast();

  @override
  Stream<AuthUser?> userChanges() async* {
    yield user;
    yield* news.stream;
  }
}

/// After "Sign out everywhere else" the device that tapped it is signed in with a
/// new session. What the server refused in between has to be heard again.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore server;
  late RefusingFirestore db;
  late _Auth auth;
  late ProviderContainer app;

  FirestoreRepository repo() =>
      app.read(accountDataRepositoryProvider) as FirestoreRepository;
  Future<bool> newSession() => app
      .read(authControllerProvider.notifier)
      .signInAgain(auth, _uid, kOwnToken);

  /// What another device does. [n] is in all of it.
  Future<void> change(int n) async {
    Map<String, dynamic> set(String id, {bool ended = true}) => {
          ...LiveSession(
            id: id,
            startedAt: DateTime.fromMillisecondsSinceEpoch(n * 1000),
            currency: 'usd',
            goalMinor: 100,
          ).toJson(),
          if (ended) 'endedAt': n * 1000 + 1,
        };
    await server.doc('users/$_uid/bands/new$n').set(
        {'name': 'Profile $n', 'createdAtMs': n});
    await server.doc(_band).set({'name': 'Foxes $n', 'createdAtMs': 0});
    await server.doc('$_band/secrets/v1').set({'relaySecret': 'secret $n'});
    await server.doc('$_band/sessions/set$n').set(set('set$n'));
    await server.doc('$_band/sessions/open').set(set('open', ended: false));
    await server
        .doc('$_band/sessions/open/tips/in$n')
        .set(fanTip('in$n').toJson());
    await server.doc('$_band/relayTips/tip$n').set(fanTip('tip$n').toJson());
    await server
        .doc('users/$_uid/bands/other/relayTips/tip$n')
        .set(fanTip('tip$n').toJson());
    await server.doc('users/$_uid/settings/app').set(
        const AppSettings().copyWith(pollIntervalSec: 10 + n).toJson());
    await server.doc('users/$_uid/live/current').set({
      'active': true,
      'sessionId': 'set$n',
      'bandId': 'b1',
    });
    await pumpEventQueue();
  }

  /// Which change is the last one that each listener brought.
  Future<Map<String, String>> heard() async {
    String last(Iterable<String> ids) =>
        '${ids.map((id) => int.parse(id.replaceAll(RegExp(r'\D'), ''))).fold(0, (a, b) => a > b ? a : b)}';
    final sets = repo().readSessionHistory('b1');
    return {
      'bands': repo().listBands().first.name.split(' ').last,
      'settings': '${repo().readSettings().pollIntervalSec - 10}',
      'secrets': (await app.read(secureStoreProvider).readRelaySecret('b1'))!
          .split(' ')
          .last,
      'history': last([for (final s in sets) if (s.id != 'open') s.id]),
      'tips of an older set': last(
          [for (final t in sets.firstWhere((s) => s.id == 'open').tips) t.id]),
      'waiting tips':
          last([for (final t in repo().readRelayHistory('b1')) t.id]),
      'running set':
          '${app.read(activeSessionProvider).value?.sessionId.substring(3)}',
    };
  }

  Map<String, String> all(int n) => {
        for (final what in [
          'bands',
          'settings',
          'secrets',
          'history',
          'tips of an older set',
          'waiting tips',
          'running set',
        ])
          what: '$n',
      };

  setUp(() async {
    server = FakeFirebaseFirestore();
    db = RefusingFirestore(server);
    auth = _Auth();
    await server
        .doc('users/$_uid/bands/other')
        .set({'name': 'Other', 'createdAtMs': 5});
    final store = await seededStore();
    await store.saveAccountsDirectory(AccountsDirectory.initial()
        .withAccount(const AppAccount(
            id: _uid, name: 'Casey', kind: AccountKind.google))
        .withActive(_uid));
    app = ProviderContainer(
      // Riverpod itself tries a failed provider again for half a minute. The
      // new session can come later than that.
      retry: (_, _) => null,
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        authServiceProvider.overrideWithValue(auth),
        firestoreProvider.overrideWithValue(db),
      ],
    );
    addTearDown(app.dispose);
    app.listen(activeSessionProvider, (_, _) {});
    repo().keepNewestTips('other');
    await change(1);
    repo()
      ..readSessionHistory('b1')
      ..readRelayHistory('b1');
    await pumpEventQueue();
    expect(await heard(), all(1));
  });

  test('every listener is heard again, and none runs twice', () async {
    final before = [...db.open];
    expect(before, contains('users/$_uid/bands/other/relayTips, 100'));
    db.refuse();
    expect(db.open, isEmpty);
    await change(2);
    expect(await heard(), all(1));

    db.allow();
    expect(await newSession(), isTrue);
    await pumpEventQueue();
    expect(await heard(), all(2));
    await change(3);
    expect(await heard(), all(3));
    expect(db.open, containsAll(before));
    expect(db.open.toSet(), hasLength(db.open.length));

    await newSession();
    await pumpEventQueue();
    expect(db.open.toSet(), hasLength(db.open.length));
  });

  group('the lists beside the profiles', () {
    Map<String, int?> shown() => {
          'the bell': app.read(unreadNotificationsProvider),
          'its open list': app.read(notificationsFeedProvider).value?.length,
          'the devices': app.read(devicesProvider).value?.length,
        };

    Future<void> add(int n) async {
      await server.doc('users/$_uid/notifications/n$n').set({
        'kind': 'tip',
        'bandId': 'b1',
        'tipId': 'tip$n',
        'amountMinor': 500,
        'currency': 'usd',
        'createdAtMs': n * 1000,
      });
      await server.doc('users/$_uid/devices/d$n').set(
          {'name': 'Phone $n', 'platform': 'ios', 'lastSeenAtMs': n});
      await server.doc('users/$_uid/settings/notifications').set(
          {'tips': n.isEven, 'lastSeenAtMs': 0});
      await server.doc('users/$_uid/private/security').set({
        'signInMethods': {
          'google': {'id': 'g$n'},
        },
      });
      await pumpEventQueue();
    }

    Map<String, int> all(int n) =>
        {for (final what in shown().keys) what: n};
    String? kept() =>
        app.read(keptMethodsProvider).value?[AccountKind.google];
    bool? tipsOn() => app.read(notificationPrefsProvider).value?.tips;

    setUp(() async {
      app
        ..listen(unreadNotificationsProvider, (_, _) {})
        ..listen(notificationsFeedProvider, (_, _) {})
        ..listen(devicesProvider, (_, _) {})
        ..listen(keptMethodsProvider, (_, _) {});
      await add(1);
      await pumpEventQueue();
      expect(shown(), all(1));
      expect(tipsOn(), isFalse);
    });

    test('go on with the new session, and none runs twice', () async {
      final before = [...db.open];
      db.refuse();
      await add(2);
      expect(shown(), all(1), reason: 'what was there stays');
      expect(kept(), 'g1');
      expect(tipsOn(), isFalse);

      db.allow();
      await newSession();
      await pumpEventQueue();
      expect(shown(), all(2));
      expect(tipsOn(), isTrue);
      expect(kept(), 'g2');
      await add(3);
      expect(shown(), all(3));
      expect(db.open, unorderedEquals(before));
    });

    test('do not keep trying without one', () async {
      db.refuse();
      await add(2);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(db.refused, 0);
      expect(db.open, isEmpty);
    });
  });

  test('also when the refusal is heard only after the new session began',
      () async {
    await newSession();
    db.endListeners();
    await pumpEventQueue();
    await change(2);
    expect(await heard(), all(2));
    expect(db.open.toSet(), hasLength(db.open.length));
  });

  test('also in another tab, which only hears of the session', () async {
    db.refuse();
    await pumpEventQueue();
    db.allow();
    auth.news.add(auth.user);
    await pumpEventQueue();
    await change(2);
    expect(await heard(), all(2));
  });

  test('what was deleted meanwhile is gone', () async {
    db.refuse();
    await pumpEventQueue();
    for (final path in ['relayTips', 'sessions']) {
      for (final doc in (await server.collection('$_band/$path').get()).docs) {
        await doc.reference.delete();
      }
    }
    db.allow();
    await newSession();
    await pumpEventQueue();
    expect(repo().readRelayHistory('b1'), isEmpty);
    expect(repo().readSessionHistory('b1'), isEmpty);

    db.refuse();
    await pumpEventQueue();
    for (final doc in (await server.collection('users/$_uid/bands').get()).docs) {
      await doc.reference.delete();
    }
    db.allow();
    await newSession();
    await pumpEventQueue();
    expect(repo().listBands(), isEmpty);
    expect(repo().stoppedListening, isFalse);
  });

  test('a device that is really signed out does not keep trying', () async {
    final before = db.open.length;
    db.refuse();
    await pumpEventQueue();
    await change(2);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(db.refused, 0);
    expect(repo().stoppedListening, isTrue);

    // One new session that is refused, too: one more try each, no more.
    await newSession();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(db.refused, before);
    expect(db.open, isEmpty);
  });

  test('an account that is no longer open is not listened to', () async {
    final before = repo();
    db.refuse();
    await pumpEventQueue();
    await app
        .read(accountsDirectoryProvider.notifier)
        .setActive(kLocalAccountId);
    app.read(accountDataRepositoryProvider);
    app.read(activeSessionProvider);
    await pumpEventQueue();
    db.allow();
    await newSession();
    before.listenAgain();
    await pumpEventQueue();
    expect(db.open, isEmpty);
  });
}
