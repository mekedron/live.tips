import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/account/delete_account.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
import 'package:live_tips/widgets/live_session_banner.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// What this phone does with sets and profiles from the moment an account is
/// being deleted.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const uid = StripeWorld.uid;
  final key = fakeKey('abcd');

  Future<(StripeWorld, StripeDevice, _Account)> connected(
      WidgetTester tester,
      {EndableSession Function(StripeWorld)? through}) async {
    final w = StripeWorld()..stripe.allow(key);
    w.exists[uid] = true;
    final account = _Account();
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device(through: through?.call(w), also: [
        accountServiceProvider.overrideWithValue((_) => account),
      ]);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
    });
    expect(phone.app.connected, isTrue);
    return (w, phone, account);
  }

  /// Sends the deletion of the open account. It ends when the server answers,
  /// here with the error, if there was one.
  Future<({Future<Object?> ended})> delete(
      WidgetTester tester, StripeDevice phone, _Account account) async {
    late WidgetRef page;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: Consumer(builder: (_, ref, _) {
        page = ref;
        return const SizedBox();
      }),
    ));
    return (await tester.runAsync(() async {
      // In here: outside of it nobody would hear of the answer.
      account.answers = Completer<void>();
      final ended = accountDeletion(page)!
          .run()
          .then<Object?>((_) => null, onError: (Object e) => e);
      await pumpEventQueue();
      return (ended: ended);
    }))!;
  }

  final entry = {
    'active': true,
    'bandId': StripeWorld.band,
    'sessionId': 'ses_1',
    'currency': 'eur',
    'goalMinor': 1000,
    'startedAtMs': DateTime.now().millisecondsSinceEpoch,
    'leaderDeviceId': 'tablet',
    'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch + 45000,
  };
  final info = ActiveSessionInfo.fromData(entry)!;

  final starts = <String, Future<Object?> Function(LiveSessionController)>{
    'Go live': (set) => set.start(goalMinor: 1000),
    'Resume session': (set) => set.resumeStored(),
    'Join': (set) => set.join(info),
  };

  for (final MapEntry(key: how, value: go) in starts.entries) {
    testWidgets('"$how" while the account is being deleted, and after no answer',
        (tester) async {
      final (_, phone, account) = await connected(tester);
      final set = phone.container.read(liveSessionProvider.notifier);
      // A set that was cut off.
      if (how == 'Resume session') {
        await tester.runAsync(() => phone.container
            .read(accountDataRepositoryProvider)
            .saveActiveSession(
                StripeWorld.band,
                LiveSession(
                  id: 'ses_cut_off',
                  startedAt: DateTime.now(),
                  currency: 'eur',
                  goalMinor: 1000,
                ),
                null));
      }
      final deletion = await delete(tester, phone, account);
      expect(account.asked, 1);
      await tester.runAsync(() async {
        await expectLater(go(set), throwsA(isA<AccountClosingException>()));
        await pumpEventQueue();
      });
      expect(phone.container.read(liveSessionProvider), isNull);

      // No answer: nobody knows whether the account is still there, and the
      // artist can play again.
      account.fails = AccountCallErrorKind.network;
      account.answers!.complete();
      await tester.runAsync(() async {
        expect(await deletion.ended, isA<AccountCallError>());
        await go(set);
        await pumpEventQueue();
      });
      expect(phone.container.read(liveSessionProvider), isNotNull);
      await tester.runAsync(set.stop);
    });
  }

  testWidgets('no set starts until the last of two deletions has ended',
      (tester) async {
    final (_, phone, account) = await connected(tester);
    final set = phone.container.read(liveSessionProvider.notifier);
    account.fails = AccountCallErrorKind.network;
    final first = await delete(tester, phone, account);
    final firstAnswer = account.answers!;
    final second = await delete(tester, phone, account);
    expect(account.asked, 2);
    await tester.runAsync(() async {
      firstAnswer.complete();
      expect(await first.ended, isA<AccountCallError>());
      await expectLater(set.start(goalMinor: 1000),
          throwsA(isA<AccountClosingException>()));
      account.answers!.complete();
      expect(await second.ended, isA<AccountCallError>());
      await set.start(goalMinor: 1000);
      await pumpEventQueue();
    });
    expect(phone.container.read(liveSessionProvider), isNotNull);
    await tester.runAsync(set.stop);
  });

  testWidgets('"Join" says that it does not work right now', (tester) async {
    final (w, phone, _) = await connected(tester);
    await tester.runAsync(() => w.db.doc('users/$uid/live/current').set(entry));
    unawaited(phone.container
        .read(closedToSetsProvider)
        .during(uid, () => Completer<void>().future));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: MaterialApp(
        theme: buildLightTheme(),
        localizationsDelegates: kTestL10nDelegates,
        home: const Scaffold(body: LiveSessionBanner()),
      ),
    ));
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not do this right now'), findsOneWidget);
    expect(phone.container.read(liveSessionProvider), isNull);
  });

  group('Home without the deleted account', () {
    void expectGone(StripeDevice phone) {
      expect(phone.container.read(accountsDirectoryProvider).activeAccountId,
          kLocalAccountId);
      expect(phone.container.read(liveSessionProvider), isNull);
      expect(phone.app.accountId, isNot(StripeWorld.band));
      expect(phone.app.accounts.map((band) => band.id),
          isNot(contains(StripeWorld.band)));
      expect(phone.app.activeQrUrl, isNull);
      expect(phone.app.switching, isFalse);
    }

    Future<void> erase(StripeWorld w) async {
      await w.bandDoc().delete();
      await w.db.doc('users/$uid').delete();
      w.exists[uid] = false;
      await pumpEventQueue();
    }

    testWidgets('it was gone after all, and a set runs since', (tester) async {
      final (w, phone, _) = await connected(tester);
      expect(phone.app.activeQrUrl, isNotNull);
      final leftovers = phone.container.read(stripeLeftoversProvider.notifier);
      await tester.runAsync(() async {
        // No answer came.
        await leftovers.unclear(
            await leftovers.begin(StripeLeaving.account, const [], of: uid),
            ask: false);
        await phone.container
            .read(liveSessionProvider.notifier)
            .start(goalMinor: 1000);
        await erase(w);
        await phone.stripe.settleLeftovers(ask: true);
        await pumpEventQueue();
      });
      expectGone(phone);
    });

    testWidgets('the account goes while a set is starting', (tester) async {
      late final EndableSession session;
      final (_, phone, _) = await connected(tester,
          through: (w) => session = EndableSession(w.db));
      session.silent = true;
      final set = phone.container.read(liveSessionProvider.notifier);
      await tester.runAsync(() async {
        final starts = set
            .start(goalMinor: 1000)
            .then<Object?>((_) => null, onError: (Object e) => e);
        await pumpEventQueue();
        expect(phone.container.read(liveSessionProvider), isNotNull);
        await phone.container.read(leaveAccountProvider)(uid);
        // The server does not know the account any more.
        session.answered.completeError(EndableSession.refused);
        expect(await starts, isNotNull);
        await pumpEventQueue();
      });
      expectGone(phone);
    });

    testWidgets('no set starts while the phone leaves it', (tester) async {
      final (_, phone, _) = await connected(tester);
      final set = phone.container.read(liveSessionProvider.notifier);
      await tester.runAsync(() async {
        // This phone has not heard yet that the profiles are gone.
        final leaves = phone.stripe.leaveAccount(uid);
        await expectLater(set.start(goalMinor: 1000),
            throwsA(isA<AccountClosingException>()));
        await leaves;
        await pumpEventQueue();
      });
      expectGone(phone);
    });

    testWidgets('its last profile is still being opened', (tester) async {
      final (w, phone, _) = await connected(tester);
      await tester.runAsync(() async {
        await w.addBand(id: 'acc_two', name: 'Two');
        await pumpEventQueue();
        // The server deletes the profiles one by one, and this phone opens the
        // one that is left. Its key storage is slow.
        final opens = Completer<void>();
        phone.secure.afterRead = () => opens.future;
        await w.bandDoc().delete();
        await pumpEventQueue();
        phone.secure.afterRead = null;
        await phone.container.read(leaveAccountProvider)(uid);
        await pumpEventQueue();
        opens.complete();
        await pumpEventQueue();
      });
      expect(phone.app.accounts.map((band) => band.id),
          isNot(contains('acc_two')));
      expectGone(phone);
    });

    /// Holds the key storage back while [act] runs into it, lets the phone
    /// leave the account then, and lets [act] go on.
    Future<void> leaveDuring(StripeDevice phone, Future<Object?> Function() act,
        {required bool Function() waits}) async {
      final reads = Completer<void>();
      phone.secure.afterRead = () => reads.future;
      final done = act();
      await pumpEventQueue();
      expect(waits(), isTrue);
      phone.secure.afterRead = null;
      await phone.container.read(leaveAccountProvider)(uid);
      await pumpEventQueue();
      reads.complete();
      await done;
      await pumpEventQueue();
    }

    testWidgets('the artist is just opening another of its profiles',
        (tester) async {
      final (w, phone, _) = await connected(tester);
      await tester.runAsync(() async {
        await w.addBand(id: 'acc_two', name: 'Two');
        await pumpEventQueue();
        bool? opened;
        await leaveDuring(phone, () async {
          opened = await phone.container
              .read(appStateProvider.notifier)
              .switchAccount('acc_two');
          return null;
        }, waits: () => phone.app.switching);
        expect(opened, isFalse);
      });
      expect(phone.app.accounts.map((band) => band.id),
          isNot(contains('acc_two')));
      expect(phone.app.accountId, isNot('acc_two'));
      expectGone(phone);
    });

    testWidgets('the artist is just deleting one of its profiles',
        (tester) async {
      final (w, phone, _) = await connected(tester);
      await tester.runAsync(() async {
        await w.addBand(id: 'acc_two', name: 'Two');
        await pumpEventQueue();
        await leaveDuring(
            phone,
            () => phone.container
                .read(appStateProvider.notifier)
                .removeAccount(StripeWorld.band),
            waits: () => phone.app.switching);
      });
      expect(phone.app.accounts.map((band) => band.id),
          isNot(contains('acc_two')));
      expect(phone.app.accountId, isNot('acc_two'));
      expectGone(phone);
    });

    testWidgets('its deletion of a profile leaves the copy on this phone alone',
        (tester) async {
      final (_, phone, _) = await connected(tester);
      await tester.runAsync(() async {
        await phone.local.saveAccountsRegistry(AccountsRegistry(accounts: const [
          BandAccount(id: StripeWorld.band, name: 'Neon Foxes', createdAtMs: 1),
        ], activeId: StripeWorld.band));
        await phone.secure.writeApiKey(StripeWorld.band, key);
        final repo = phone.container.read(accountDataRepositoryProvider)
            as FirestoreRepository;
        // The server is slow to say what the profile has.
        final lists = Completer<void>();
        repo.serverGetOverride = (query) async {
          await lists.future;
          return query.get();
        };
        final done = phone.container
            .read(appStateProvider.notifier)
            .removeAccount(StripeWorld.band);
        await pumpEventQueue();
        expect(phone.app.switching, isTrue);
        await phone.container.read(leaveAccountProvider)(uid);
        await pumpEventQueue();
        lists.complete();
        await done;
        await pumpEventQueue();
        expect(await phone.secure.readApiKey(StripeWorld.band), key);
      });
      expect(phone.app.accounts.map((band) => band.id), [StripeWorld.band]);
      expect(phone.app.switching, isFalse);
    });
  });
}

class _Account extends AccountService {
  Completer<void>? answers;
  AccountCallErrorKind? fails;
  int asked = 0;

  @override
  Future<List<String>> deleteAccount() async {
    asked++;
    await answers?.future;
    if (fails case final kind?) throw AccountCallError(kind);
    return const [];
  }
}
