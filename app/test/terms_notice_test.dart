import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/features/account/terms_notice_gate.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/terms_notice.dart';

import 'helpers.dart';

/// The Terms promise that the app tells people about a change, that a month
/// runs from the first showing, and that closing the notice accepts nothing.
/// These tests hold the app to it, and hold the notice off everybody it is not
/// for.
const _uid = 'uid_test'; // FakeAuthService's default user
const _doc = 'users/$_uid';
const _old = '2026-12-22';

const _jar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'Solo Act',
  currency: 'eur',
  revolutUsername: 'solo',
  createdAtMs: 0,
);

/// A Firestore whose users/{uid} doc can lose its server.
class _Db extends FakeFirebaseFirestore {
  /// Runs before each read of the doc; throw to be offline, wait to be slow.
  Future<void> Function()? onRead;

  /// Runs before each write of the doc, in a transaction or not.
  Future<void> Function()? onWrite;

  /// What the app itself is writing to the doc. Until the server confirms it, a
  /// plain read answers with these fields alone, also with [Source.server], and
  /// does not call that the cache. Only a transaction sees the doc.
  Map<String, dynamic>? unconfirmed;

  /// How often the doc was read in a transaction.
  int asked = 0;

  /// How many attempts of a transaction fail because the doc changed between
  /// its read and its end.
  int changes = 0;

  DocumentReference<Map<String, dynamic>> get inner => super.doc(_doc);

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      path == _doc ? _UserDoc(this) : super.doc(path);

  // The fake neither awaits a transaction's writes nor reports their failure;
  // a real one does both.
  @override
  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler,
      {Duration timeout = const Duration(seconds: 30),
      int maxAttempts = 5}) async {
    var tx = _UserTransaction(this);
    var result = await transactionHandler(tx);
    for (var attempt = 1; changes > 0; attempt++) {
      changes--;
      if (attempt == maxAttempts) {
        throw FirebaseException(
            plugin: 'cloud_firestore', code: 'failed-precondition');
      }
      tx = _UserTransaction(this);
      result = await transactionHandler(tx);
    }
    if (tx.writes.isNotEmpty) await onWrite?.call();
    for (final write in tx.writes) {
      await write();
    }
    return result;
  }
}

/// Of the doc only, which is all this file's transactions are about.
class _UserTransaction extends Fake implements Transaction {
  _UserTransaction(this._db);

  final _Db _db;
  final writes = <Future<void> Function()>[];

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
      DocumentReference<T> document) async {
    _db.asked++;
    await _db.onRead?.call();
    return await _db.inner.get() as DocumentSnapshot<T>;
  }

  @override
  Transaction update(
      DocumentReference<Object?> document, Map<Object, Object?> data) {
    writes.add(() => _db.inner.update(data));
    return this;
  }

  @override
  Transaction set<T>(DocumentReference<T> document, T data,
      [SetOptions? options]) {
    writes.add(() => _db.inner.set(data as Map<String, dynamic>, options));
    return this;
  }
}

// ignore: subtype_of_sealed_class
class _UserDoc extends Fake implements DocumentReference<Map<String, dynamic>> {
  _UserDoc(this._db);

  final _Db _db;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    await _db.onRead?.call();
    final unconfirmed = _db.unconfirmed;
    if (unconfirmed == null) return _db.inner.get(options);
    final own = FakeFirebaseFirestore().doc(_doc);
    await own.set(unconfirmed);
    return own.get();
  }

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    await _db.onWrite?.call();
    await _db.inner.set(data, options);
  }

  @override
  Future<void> update(Map<Object, Object?> data) => _db.inner.update(data);
}

class _Live extends LiveSessionController {
  @override
  LiveState? build() => null;

  // ignore: use_setters_to_change_properties
  void put(LiveState? next) => state = next;
}

LiveState _running() => LiveState(
      session: LiveSession(
        id: 'ses_1',
        startedAt: DateTime(2026),
        currency: 'eur',
        goalMinor: 1000,
      ),
      health: PollHealth.ok,
    );

/// A signed-in device: one account, one profile, and [accepted] as the version
/// its doc carries.
Future<(LocalStore, _Db)> _account({
  AccountKind kind = AccountKind.google,
  String? accepted = _old,
}) async {
  final local = await seededStore();
  await local.saveAccountsDirectory(AccountsDirectory.initial()
      .withAccount(AppAccount(id: _uid, name: 'Casey', kind: kind))
      .withActive(_uid));
  final db = _Db();
  await db.inner.set({
    'name': 'Casey',
    if (accepted != null)
      'termsAcceptance': {'version': accepted, 'language': 'en'},
  });
  await db.doc('$_doc/bands/acc_a').set({'name': 'Foxes', 'createdAtMs': 1});
  return (local, db);
}

/// A device without an account.
Future<LocalStore> _noAccount({bool relay = true, String? accepted}) async {
  final local = await seededStore(
    bandName: 'Solo Act',
    termsAccepted: false,
    accountValues: {
      if (relay) LocalStore.kRelayJarBase: jsonEncode(_jar.toJson()),
    },
  );
  if (accepted != null) {
    await local.saveTermsAcceptance(
        version: accepted, language: 'en', acceptedAtMs: 0);
  }
  return local;
}

ProviderContainer _container(
  LocalStore local, {
  _Db? db,
  AccountKind kind = AccountKind.google,
  bool signedIn = true,
  String? apiKey,
}) =>
    ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(apiKey),
      liveSessionProvider.overrideWith(() => _Live()),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
      if (db != null) ...[
        firestoreProvider.overrideWithValue(db),
        authServiceProvider.overrideWithValue(FakeAuthService(
          user: signedIn
              ? AuthUser(uid: _uid, kind: kind, displayName: 'Casey')
              : null,
        )),
      ],
    ]);

/// One start of the app. The previous one, if any, is gone with its memory.
Future<ProviderContainer> _start(
  WidgetTester tester,
  LocalStore local, {
  _Db? db,
  bool signedIn = true,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.binding.setSurfaceSize(const Size(700, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final container = _container(local, db: db, signedIn: signedIn);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
      container: container, child: const LiveTipsApp()));
  await tester.pumpAndSettle();
  expect(find.byType(AppShell), findsOneWidget);
  return container;
}

final _notice = find.byType(TermsNoticeDialog);

Future<Map<String, dynamic>> _read(_Db db) async =>
    (await db.inner.get()).data()!;

NavigatorState _nav(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

void main() {
  group('who', () {
    /// What the app decides on its own, with no screen in the way.
    Future<TermsNoticeTarget?> ask(ProviderContainer container) async {
      addTearDown(container.dispose);
      container.listen(termsNoticeProvider, (_, _) {});
      await pumpEventQueue();
      return container.read(termsNoticeProvider).value;
    }

    for (final kind in [
      AccountKind.apple,
      AccountKind.google,
      AccountKind.anonymous,
    ]) {
      test('${kind.name} account on earlier terms: yes', () async {
        final (local, db) = await _account(kind: kind);
        final target = await ask(_container(local, db: db, kind: kind));
        expect(target?.accountId, _uid);
        expect(target?.hasAccount, isTrue);
      });
    }

    test('an account that never accepted anything: yes', () async {
      final (local, db) = await _account(accepted: null);
      expect((await ask(_container(local, db: db)))?.accountId, _uid);
    });

    test('an account on the current version: no', () async {
      final (local, db) = await _account(accepted: kTermsVersion);
      expect(await ask(_container(local, db: db)), isNull);
    });

    test('an account that accepted a newer version elsewhere: no', () async {
      final (local, db) = await _account(accepted: '2999-01-01');
      expect(await ask(_container(local, db: db)), isNull);
    });

    test('an account whose session is gone: no', () async {
      final (local, db) = await _account();
      expect(await ask(_container(local, db: db, signedIn: false)), isNull);
    });

    test('no account, with a tip page, on earlier or no terms: yes', () async {
      for (final accepted in [_old, null]) {
        final target =
            await ask(_container(await _noAccount(accepted: accepted)));
        expect(target?.accountId, kLocalAccountId);
        expect(target?.hasAccount, isFalse);
      }
    });

    test('no account, with a tip page, on the current version: no', () async {
      expect(
          await ask(_container(await _noAccount(accepted: kTermsVersion))),
          isNull);
    });

    test('no account, only a Stripe key: no', () async {
      final container = _container(await _noAccount(relay: false),
          apiKey: 'rk_test_0123456789abcdef');
      expect(container.read(appStateProvider).hasStripe, isTrue);
      expect(await ask(container), isNull);
    });

    test('a shared device: no', () async {
      final (local, db) = await _account();
      await local.saveDeviceKind(DeviceKind.venue);
      expect(await ask(_container(local, db: db)), isNull);
      expect(db.asked, 0);
    });

    test('demo: no, whichever way it was entered', () async {
      final playing = _container(await _noAccount());
      playing.read(appStateProvider.notifier).enterDemo();
      expect(await ask(playing), isNull);

      final (local, db) = await _account();
      await local.saveDeviceKind(DeviceKind.demo);
      expect(await ask(_container(local, db: db)), isNull);
    });

    test('while the name of the account is on its way to the server, it is '
        'the server that is asked', () async {
      // As it is after every sign-in, also after a guest linked Google.
      for (final (accepted, owed) in [(kTermsVersion, false), (_old, true)]) {
        final (local, db) = await _account(accepted: accepted);
        db.unconfirmed = {'name': 'Casey', 'authProvider': 'google'};
        expect((await ask(_container(local, db: db)))?.accountId,
            owed ? _uid : null);
        expect(db.asked, 1);
      }
    });

    test('the name arrives while the terms are read: yes', () async {
      final (local, db) = await _account();
      db.changes = 1;
      expect((await ask(_container(local, db: db)))?.accountId, _uid);
      expect(db.asked, 2);
    });

    test('server unreachable: no', () async {
      final (local, db) = await _account(accepted: null);
      db.onRead = () async => throw FirebaseException(
          plugin: 'cloud_firestore', code: 'unavailable');
      expect(await ask(_container(local, db: db)), isNull);
      expect(db.asked, 1);
    });
  });

  group('when', () {
    testWidgets('while the server has not answered, nothing shows',
        (tester) async {
      final (local, db) = await _account();
      final answer = Completer<void>();
      db.onRead = () => answer.future;
      await _start(tester, local, db: db);
      expect(_notice, findsNothing);
      answer.complete();
      await tester.pumpAndSettle();
      expect(_notice, findsOneWidget);
    });

    testWidgets('a slow server is waited for as by the call that records it',
        (tester) async {
      final (local, db) = await _account();
      db.onRead = () => Future<void>.delayed(const Duration(seconds: 20));
      await _start(tester, local, db: db);
      await tester.pump(const Duration(seconds: 19));
      expect(_notice, findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_notice, findsOneWidget);
      await tester.pump(const Duration(seconds: 30));
    });

    testWidgets('never on top of another dialog or an onboarding step',
        (tester) async {
      final (local, db) = await _account();
      final answer = Completer<void>();
      db.onRead = () => answer.future;
      await _start(tester, local, db: db);

      unawaited(_nav(tester).push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('a step')))));
      await tester.pumpAndSettle();
      unawaited(showDialog<void>(
          context: tester.element(find.text('a step')),
          builder: (_) => const AlertDialog(content: Text('a question'))));
      await tester.pumpAndSettle();
      answer.complete();
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);

      _nav(tester).pop();
      await tester.pumpAndSettle();
      expect(find.text('a step'), findsOneWidget);
      expect(_notice, findsNothing);

      _nav(tester).pop();
      await tester.pumpAndSettle();
      expect(_notice, findsOneWidget);
    });

    testWidgets('waits for the end of a live session on this device',
        (tester) async {
      final (local, db) = await _account();
      final answer = Completer<void>();
      db.onRead = () => answer.future;
      final container = await _start(tester, local, db: db);
      (container.read(liveSessionProvider.notifier) as _Live).put(_running());
      answer.complete();
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);
      expect((await _read(db))['termsNotice'], isNull);

      (container.read(liveSessionProvider.notifier) as _Live).put(null);
      await tester.pumpAndSettle();
      expect(_notice, findsOneWidget);
    });

    testWidgets('a session that starts takes it down; that is no answer',
        (tester) async {
      final (local, db) = await _account();
      final container = await _start(tester, local, db: db);
      expect(_notice, findsOneWidget);
      final live = container.read(liveSessionProvider.notifier) as _Live;
      live.put(_running());
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);
      live.put(null);
      await tester.pumpAndSettle();
      expect(_notice, findsOneWidget);
    });

    testWidgets('leaving the account takes its notice down', (tester) async {
      final (local, db) = await _account();
      final container = await _start(tester, local, db: db);
      expect(_notice, findsOneWidget);
      await container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(container.read(termsSettledProvider), isEmpty);
    });

    testWidgets('a sign-in that has just accepted never flashes it',
        (tester) async {
      final db = _Db();
      await db.inner.set({
        'termsAcceptance': {'version': _old},
      });
      await db.doc('$_doc/bands/acc_a').set({'name': 'Foxes', 'createdAtMs': 1});
      // The acceptance never lands, so the server keeps answering "earlier
      // terms" for as long as anybody asks.
      db.onWrite = () => Completer<void>().future;
      final local = await _noAccount(accepted: kTermsVersion);
      // Answered already: its dialog would hide the notice from this test.
      await local.markCloudUploadOffered(_uid, [kTestAccountId]);
      final container = await _start(tester, local, db: db, signedIn: false);

      unawaited(container
          .read(authControllerProvider.notifier)
          .signInWithGoogle(termsLanguage: 'en'));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(_notice, findsNothing);
      }
      expect(container.read(appStateProvider).accountId, 'acc_a');
    });
  });

  test('a sign-in beside the terms line is known as an acceptance before the '
      'account is published; one without the line is not', () async {
    for (final language in ['en', null]) {
      final (local, db) = await _account();
      await local.saveAccountsDirectory(AccountsDirectory.initial());
      final container = _container(local, db: db, signedIn: false);
      addTearDown(container.dispose);
      bool? known;
      container.listen(authControllerProvider.select((s) => s.user), (_, user) {
        if (user != null) {
          known ??= container.read(termsSettledProvider).contains(user.uid);
        }
      });
      await container
          .read(authControllerProvider.notifier)
          .signInWithGoogle(termsLanguage: language);
      expect(known, language != null);
    }
  });

  group('answers', () {
    testWidgets('account: Accept records it and the notice is gone for good',
        (tester) async {
      final (local, db) = await _account();
      await _start(tester, local, db: db);
      expect(find.text("We've updated our terms"), findsOneWidget);
      expect(find.textContaining('delete your account'), findsOneWidget);
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      expect(_notice, findsNothing);
      final data = await _read(db);
      expect(data['name'], 'Casey');
      final accepted = data['termsAcceptance'] as Map;
      expect(accepted['version'], kTermsVersion);
      expect(accepted['language'], 'en');
      expect(accepted['acceptedAt'], isA<Timestamp>());
      expect(local.readPendingTermsAcceptance(_uid), isNull);

      await _start(tester, local, db: db);
      expect(_notice, findsNothing);
    });

    testWidgets('no account: Accept is kept on the device', (tester) async {
      final local = await _noAccount(accepted: _old);
      await _start(tester, local);
      expect(find.textContaining('delete your tip page'), findsOneWidget);
      expect(find.textContaining('delete your account'), findsNothing);
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      expect(_notice, findsNothing);
      expect(local.readTermsAcceptance()?['version'], kTermsVersion);
      expect(local.readTermsAcceptance()?['language'], 'en');

      await _start(tester, local);
      expect(_notice, findsNothing);
    });

    final closings = <String, Future<void> Function(WidgetTester)>{
      'Not now': (t) => t.tap(find.text('Not now')),
      'the X': (t) => t.tap(find.byTooltip('Close')),
      'back': (t) => t.binding.handlePopRoute(),
      'a tap outside': (t) => t.tapAt(const Offset(5, 5)),
    };
    for (final MapEntry(key: name, value: close) in closings.entries) {
      testWidgets('$name accepts nothing; the next start asks again',
          (tester) async {
        final (local, db) = await _account();
        final container = await _start(tester, local, db: db);
        await close(tester);
        await tester.pumpAndSettle();
        expect(_notice, findsNothing);
        expect(((await _read(db))['termsAcceptance'] as Map)['version'], _old);
        expect(local.readPendingTermsAcceptance(_uid), isNull);

        // The rest of this run: coming back to the shell does not ask again.
        unawaited(_nav(tester).push(MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('elsewhere')))));
        await tester.pumpAndSettle();
        _nav(tester).pop();
        container.invalidate(termsNoticeProvider);
        await tester.pumpAndSettle();
        expect(_notice, findsNothing);

        await _start(tester, local, db: db);
        expect(_notice, findsOneWidget);
      });
    }

    testWidgets('a failed write: quiet now, repeated at the next start with '
        'the time of the acceptance', (tester) async {
      final (local, db) = await _account();
      final container = await _start(tester, local, db: db);
      db.onWrite = () async => throw StateError('denied');
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      container.invalidate(termsNoticeProvider);
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);
      final pending = local.readPendingTermsAcceptance(_uid);
      expect(pending?['version'], kTermsVersion);

      db.onWrite = null;
      await _start(tester, local, db: db);
      expect(_notice, findsNothing);
      final accepted = (await _read(db))['termsAcceptance'] as Map;
      expect(accepted['version'], kTermsVersion);
      expect((accepted['acceptedAt'] as Timestamp).millisecondsSinceEpoch,
          pending?['acceptedAtMs']);
      expect(local.readPendingTermsAcceptance(_uid), isNull);
    });

    test('signing out drops an unconfirmed acceptance of that account only',
        () async {
      final (local, db) = await _account();
      for (final uid in [_uid, 'uid_other']) {
        await local.savePendingTermsAcceptance(uid,
            version: kTermsVersion, language: 'en', acceptedAtMs: 1);
      }
      final container = _container(local, db: db);
      addTearDown(container.dispose);
      await container.read(signOutProvider)();
      expect(local.readPendingTermsAcceptance(_uid), isNull);
      expect(local.readPendingTermsAcceptance('uid_other'), isNotNull);
    });
  });

  group('first showing', () {
    testWidgets('account: recorded on its doc', (tester) async {
      final (local, db) = await _account();
      await _start(tester, local, db: db);
      final shown = (await _read(db))['termsNotice'] as Map;
      expect(shown['version'], kTermsVersion);
      expect(shown['language'], 'en');
      expect(shown['firstShownAt'], isA<Timestamp>());
    });

    testWidgets('account: a second device shows it and leaves the date alone',
        (tester) async {
      final first = Timestamp.fromMillisecondsSinceEpoch(1000);
      final (local, db) = await _account();
      final record = {
        'version': kTermsVersion,
        'language': 'fi',
        'firstShownAt': first,
      };
      await db.inner.set({'termsNotice': record}, SetOptions(merge: true));
      await _start(tester, local, db: db);
      expect(_notice, findsOneWidget);
      expect((await _read(db))['termsNotice'], record);
    });

    testWidgets('account: a record of earlier terms gives way', (tester) async {
      final (local, db) = await _account();
      await db.inner.set({
        'termsNotice': {
          'version': _old,
          'language': 'fi',
          'firstShownAt': Timestamp.fromMillisecondsSinceEpoch(1000),
        },
      }, SetOptions(merge: true));
      await _start(tester, local, db: db);
      final shown = (await _read(db))['termsNotice'] as Map;
      expect(shown['version'], kTermsVersion);
      expect((shown['firstShownAt'] as Timestamp).millisecondsSinceEpoch,
          greaterThan(1000));
    });

    testWidgets('account: a write that fails or hangs blocks nothing',
        (tester) async {
      for (final onWrite in <Future<void> Function()>[
        () async => throw StateError('denied'),
        () => Completer<void>().future,
      ]) {
        final (local, db) = await _account();
        db.onWrite = onWrite;
        await _start(tester, local, db: db);
        expect(_notice, findsOneWidget);
        await tester.tap(find.text('Not now'));
        await tester.pumpAndSettle();
        expect(_notice, findsNothing);
      }
      // The app gives up on the one that hangs.
      await tester.pump(const Duration(seconds: 30));
    });

    testWidgets('no account: recorded on the device, once', (tester) async {
      final local = await _noAccount();
      await _start(tester, local);
      final shown = local.readTermsNotice();
      expect(shown?['version'], kTermsVersion);
      expect(shown?['language'], 'en');
      expect(shown?['firstShownAtMs'], isA<int>());

      await local.saveTermsNotice(
          version: kTermsVersion, language: 'fi', firstShownAtMs: 1000);
      await _start(tester, local);
      expect(_notice, findsOneWidget);
      expect(local.readTermsNotice()?['firstShownAtMs'], 1000);
    });
  });

  group('the dialog', () {
    Future<List<String>> pump(
      WidgetTester tester,
      Size size, {
      double textScale = 1,
      Locale locale = const Locale('en'),
    }) async {
      final opened = <String>[];
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final local = await seededStore();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(local),
          liveSessionProvider.overrideWith(() => _Live()),
        ],
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          supportedLocales: const [Locale('en'), Locale('fi')],
          locale: locale,
          theme: buildLightTheme(),
          home: TermsNoticeDialog(
            target: const TermsNoticeTarget(accountId: kLocalAccountId),
            onOpen: opened.add,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('names the version by its date and links all three documents',
        (tester) async {
      final opened = await pump(tester, const Size(700, 1400));
      expect(find.text('Version of December 28, 2026'), findsOneWidget);
      final note = tester.widget<RichText>(find.byWidgetPredicate((w) =>
          w is RichText && w.text.toPlainText().startsWith('By choosing')));
      note.text.visitChildren((span) {
        final tap = span is TextSpan ? span.recognizer : null;
        if (tap is TapGestureRecognizer) tap.onTap!();
        return true;
      });
      expect(opened, [
        'https://live.tips/terms/',
        'https://live.tips/dpa/',
        'https://live.tips/privacy/',
      ]);
    });

    testWidgets('the date speaks the UI language', (tester) async {
      await pump(tester, const Size(700, 1400), locale: const Locale('fi'));
      // A table this size is decoded in an isolate, which the test's own
      // clock never waits for.
      final date = find.textContaining('joulukuuta 2026');
      for (var i = 0; i < 100 && date.evaluate().isEmpty; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pumpAndSettle();
      }
      expect(date, findsOneWidget);
    });

    for (final (size, scale) in [
      (const Size(360, 640), 1.0),
      (const Size(360, 640), 2.0),
      (const Size(360, 640), 3.0),
      (const Size(640, 360), 2.0),
    ]) {
      testWidgets(
          '${size.width.toInt()}x${size.height.toInt()}, text x$scale: '
          'everything can be read and tapped', (tester) async {
        await pump(tester, size, textScale: scale);
        expect(tester.takeException(), isNull);
        for (final button in ['Accept', 'Not now']) {
          expect(find.text(button).hitTestable(), findsOneWidget);
        }
        expect(find.byTooltip('Close').hitTestable(), findsOneWidget);
        final last = scale > 1.3
            ? find.textContaining('By choosing Accept', findRichText: true)
            : find.textContaining('delete your tip page');
        await tester.dragUntilVisible(
            last, find.byType(SingleChildScrollView), const Offset(0, -80));
        await tester.drag(
            find.byType(SingleChildScrollView), const Offset(0, -5000));
        await tester.pumpAndSettle();
        final view = tester.getRect(find.byType(SingleChildScrollView));
        if (scale == 1) {
          // Nothing runs under the X.
          expect(view.top,
              greaterThan(tester.getRect(find.byIcon(Icons.close_rounded)).bottom));
        }
        expect(tester.getRect(last).bottom, lessThanOrEqualTo(view.bottom));
        expect(view.height, greaterThan(60));
      });
    }
  });
}
