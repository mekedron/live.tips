import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/sign_in_error.dart';

import 'helpers.dart';

/// Adding Apple or Google changes the account that the artist sees, and no
/// other. When that account is not signed in here any more, nothing is linked
/// and nobody is signed in.

const _guest = 'uid_guest';
const _other = 'uid_other';
const _onDefault = 'uid_default';

UserInfo _google(String uid) => UserInfo.fromJson({
      'providerId': 'google.com',
      'uid': uid,
      'isAnonymous': false,
      'isEmailVerified': true,
    });

/// The sign-in of one app: whoever it is for, a token signs [uid] in with
/// Google added, as the sign-in page left the account.
class _Auth extends MockFirebaseAuth {
  _Auth(this.uid, {bool guest = false})
      : super(
            signedIn: true,
            mockUser: MockUser(
                uid: uid,
                providerData: [if (!guest) _google(uid)]));

  final String uid;
  final redeemed = <String>[];

  /// While the server is asked about a token.
  void Function()? meanwhile;

  /// Sign-ins that would put somebody in anew.
  int signIns = 0;

  @override
  Future<UserCredential> signInWithCustomToken(String token) async {
    redeemed.add(token);
    meanwhile?.call();
    mockUser = MockUser(uid: uid, providerData: [_google(uid)]);
    return super.signInWithCustomToken(token);
  }

  @override
  Future<UserCredential> signInWithCredential(AuthCredential? credential) {
    if (credential != null) signIns++;
    return super.signInWithCredential(credential);
  }
}

class _World {
  _World(this.container, this.sessions, this.auths, this.launched, this.asked);

  final ProviderContainer container;
  final AccountSessions sessions;
  final Map<String, _Auth> auths;
  final List<Uri> launched;

  /// The accounts whose session was to send a request.
  final List<String> asked;

  AuthController get auth => container.read(authControllerProvider.notifier);
  AuthState get state => container.read(authControllerProvider);
  AccountsDirectory get directory => container.read(accountsDirectoryProvider);

  void expectNobodySignedIn() {
    expect([for (final auth in auths.values) ...auth.redeemed], isEmpty);
    expect([for (final auth in auths.values) auth.signIns], everyElement(0));
    expect(state.busy, isFalse);
    expect(state.error?.kind, SignInErrorKind.failed);
    expect(directory.accounts.firstWhere((a) => a.id == _guest).kind,
        AccountKind.anonymous);
  }
}

/// A device with a guest, another account and, in the default app, a third one.
/// The guest is open.
Future<_World> _world({
  bool web = true,
  PendingRedirect? pending,
  BridgeResponse? bridge,
  bool realMinter = false,
}) async {
  final local = await seededStore();
  await local.saveAccountsDirectory(AccountsDirectory.initial()
      .withAccount(const AppAccount(
          id: _other, name: 'Owls', kind: AccountKind.google))
      .withAccount(const AppAccount(
          id: _guest, name: 'Foxes', kind: AccountKind.anonymous))
      .withActive(_guest));
  if (pending != null) await local.savePendingRedirect(pending);
  final auths = {
    'acct_slot_0': _Auth(_guest, guest: true),
    'acct_slot_1': _Auth(_other),
    AccountSessions.defaultSlot: _Auth(_onDefault),
  };
  final asked = <String>[];
  SessionHandles handles(String app) => SessionHandles(
      auth: auths[app]!,
      functionsFor: (_) {
        asked.add(auths[app]!.uid);
        throw StateError('no server');
      });
  var slots = {_guest: 'acct_slot_0', _other: 'acct_slot_1'};
  final sessions = AccountSessions(
    defaultHandles: handles(AccountSessions.defaultSlot),
    readSlots: () => slots,
    saveSlots: (next) async => slots = Map.of(next),
    openApp: (name) async => handles(name),
    closeApp: (_) async {},
  );
  await sessions.restore();
  expect(sessions.liveUids, [_guest, _other]);
  final launched = <Uri>[];
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(local),
    secureStoreProvider.overrideWithValue(FakeSecureStore()),
    initialApiKeyProvider.overrideWithValue(null),
    accountSessionsProvider.overrideWithValue(sessions),
    webRedirectSignInProvider.overrideWithValue(web),
    bridgeResponseProvider.overrideWithValue(bridge),
    bridgeLauncherProvider.overrideWithValue((uri) async => launched.add(uri)),
    if (!realMinter)
      linkTokenMinterProvider.overrideWithValue((uid) async {
        asked.add(uid);
        return 'token_out';
      }),
  ]);
  addTearDown(container.dispose);
  // As the app does, which hears of every change at once.
  container.listen(authControllerProvider, (_, _) {});
  final world = _World(container, sessions, auths, launched, asked);
  expect(world.state.user?.uid, _guest);
  return world;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the start on the web', () {
    test('goes to the sign-in page as the guest', () async {
      final w = await _world();
      await w.auth.signInWithGoogle(linkTo: _guest);
      expect(w.asked, [_guest]);
      expect(w.launched, hasLength(1));
      final record = w.container.read(localStoreProvider).readPendingRedirect()!;
      expect(record.link, isTrue);
      expect(record.uid, _guest);
      expect(record.appName, 'acct_slot_0');
    });

    void refused(String what, Future<void> Function(_World w) before) =>
        test('does not leave the app when $what', () async {
          final w = await _world();
          await before(w);
          await w.auth.signInWithGoogle(linkTo: _guest);
          expect(w.asked, isEmpty);
          expect(w.launched, isEmpty);
          expect(w.container.read(localStoreProvider).readPendingRedirect(),
              isNull);
          w.expectNobodySignedIn();
        });
    refused('the session of the guest is gone', (w) async {
      await w.sessions.remove(_guest);
      await pumpEventQueue();
      expect(w.state.user?.uid, _onDefault);
    });
    refused('it has ended by itself', (w) async {
      await w.auths['acct_slot_0']!.signOut();
    });
    refused('another account was opened meanwhile', (w) async {
      await w.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(_other);
      expect(w.state.user?.uid, _other);
    });

    test('nobody else signs the request for it', () async {
      final w = await _world(realMinter: true);
      final mint = w.container.read(linkTokenMinterProvider);
      await expectLater(mint(_guest), throwsStateError);
      expect(w.asked, [_guest]);
      await w.sessions.remove(_guest);
      w.asked.clear();
      await expectLater(mint(_guest), throwsException);
      expect(w.asked, isEmpty);
    });
  });

  group('the way back on the web', () {
    const answer = BridgeResponse(nonce: 'n1', token: 'token_back');
    PendingRedirect record({String? uid = _guest}) => PendingRedirect(
          appName: 'acct_slot_0',
          provider: 'google',
          link: true,
          uid: uid,
          origin: RedirectOrigin.settings,
          nonce: 'n1',
        );

    test('the guest has Google now', () async {
      final w = await _world(pending: record(), bridge: answer);
      final resume = await w.auth.consumePendingRedirect();
      expect(resume?.user?.uid, _guest);
      expect(w.auths['acct_slot_0']!.redeemed, ['token_back']);
      expect(w.state.user?.kind, AccountKind.google);
      expect(w.directory.active.id, _guest);
      expect(w.directory.active.kind, AccountKind.google);
    });

    test('the guest gets it also with another account open', () async {
      final w = await _world(pending: record(), bridge: answer);
      await w.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(_other);
      await w.auth.consumePendingRedirect();
      expect(w.auths['acct_slot_0']!.redeemed, ['token_back']);
      expect(w.auths['acct_slot_1']!.redeemed, isEmpty);
      expect(w.auths['acct_slot_1']!.currentUser?.uid, _other);
      expect(w.directory.active.id, _guest);
      expect(w.state.user?.kind, AccountKind.google);
    });

    void refused(String what, String? uid, Future<void> Function(_World) before) =>
        test('signs nobody in when $what', () async {
          final w = await _world(pending: record(uid: uid), bridge: answer);
          await before(w);
          final open = w.directory.activeAccountId;
          final resume = await w.auth.consumePendingRedirect();
          expect(resume?.user, isNull);
          expect(resume?.error?.kind, SignInErrorKind.failed);
          expect(w.directory.activeAccountId, open);
          expect(w.container.read(localStoreProvider).readPendingRedirect(),
              isNull);
          w.expectNobodySignedIn();
        });
    refused('the guest is signed out by now', _guest, (w) async {
      await w.sessions.remove(_guest);
      await pumpEventQueue();
    });
    refused('and another account is open', _guest, (w) async {
      await w.sessions.remove(_guest);
      await w.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(_other);
      await pumpEventQueue();
    });
    refused('nobody knows for whom it was', null, (_) async {});

    test('opens nothing when the guest is signed out during the answer',
        () async {
      final w = await _world(pending: record(), bridge: answer);
      w.auths['acct_slot_0']!.meanwhile = () => w.sessions.remove(_guest);
      final resume = await w.auth.consumePendingRedirect();
      expect(resume?.user, isNull);
      expect(resume?.error?.kind, SignInErrorKind.failed);
      expect(w.directory.active.kind, AccountKind.anonymous);
    });
  });

  group('the app on a phone', () {
    const channel =
        MethodChannel('com.aboutyou.dart_packages.sign_in_with_apple');

    /// The artist agrees on Apple's sheet, and [meanwhile] happens behind it.
    void onSheet(Future<void> Function() meanwhile) {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async {
        await meanwhile();
        return {
          'type': 'appleid',
          'userIdentifier': 'apple_1',
          'identityToken': 'id',
          'authorizationCode': 'code',
        };
      });
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        messenger.setMockMethodCallHandler(channel, null);
      });
    }

    test('adds Apple to the guest', () async {
      final w = await _world(web: false);
      onSheet(() async {});
      final user = await w.auth.signInWithApple(linkTo: _guest);
      expect(user?.uid, _guest);
      expect(w.state.error, isNull);
      expect([for (final auth in w.auths.values) auth.signIns],
          everyElement(0));
    });

    void refused(String what,
            {Future<void> Function(_World)? before,
            Future<void> Function(_World)? meanwhile}) =>
        test('signs nobody in when $what', () async {
          final w = await _world(web: false);
          var sheets = 0;
          onSheet(() async {
            sheets++;
            await meanwhile?.call(w);
          });
          await before?.call(w);
          expect(await w.auth.signInWithApple(linkTo: _guest), isNull);
          expect(sheets, before == null ? 1 : 0);
          w.expectNobodySignedIn();
        });
    refused('the guest is signed out',
        before: (w) => w.sessions.remove(_guest));
    refused('its session has ended by itself',
        before: (w) => w.auths['acct_slot_0']!.signOut());
    refused('it is signed out behind the sheet',
        meanwhile: (w) => w.sessions.remove(_guest));
  });
}
