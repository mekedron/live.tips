import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../domain/app_account.dart';
import '../../domain/sign_in_method.dart';

/// Thrown when a sign-in cannot proceed on this device (as opposed to a silent
/// cancellation, which returns null). [message] is for the console.
class AuthUnavailableException implements Exception {
  const AuthUnavailableException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A sign-in was to be added to an account that is not signed in here (any
/// more). Nothing was linked, and nobody was signed in instead.
class LinkRefusedException implements Exception {
  const LinkRefusedException();
  @override
  String toString() => 'the account to link is not signed in here';
}

/// The federated providers the app offers. Named rather than passed as a
/// Firebase [AuthProvider] because a redirect sign-in has to name its provider
/// in local storage and rebuild it after a page reload.
enum OAuthProviderKind {
  google,
  apple;

  static OAuthProviderKind fromName(String name) =>
      values.where((v) => v.name == name).firstOrNull ?? OAuthProviderKind.google;
}

/// A signed-in Firebase user reduced to what the app actually shows.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.kind,
    this.displayName,
    this.email,
    this.methods = const [],
  });

  final String uid;
  final AccountKind kind;
  final String? displayName;
  final String? email;

  /// Every PERMANENT sign-in method attached to this account. Empty for a
  /// guest — and that emptiness is the whole of what "Link Apple or Google
  /// first" is about: nothing can sign the account back in, and unlinking the
  /// last one would put it back there (see AuthController.unlinkProvider).
  /// Always Apple before Google, so that nothing moves on a page. [kind] is the
  /// one that Firebase names first; it says which icon to draw, not how many ways
  /// back in the account has.
  final List<SignInMethod> methods;

  List<AccountKind> get providers => [for (final m in methods) m.kind];

  SignInMethod? methodOf(AccountKind kind) =>
      methods.where((m) => m.kind == kind).firstOrNull;

  bool get isGuest => methods.isEmpty;
}

/// A Google or Apple account that the artist has just picked on this phone.
/// Nothing has been done with it yet.
class PickedAccount {
  const PickedAccount({required this.method, required this.credential, this.name});

  final SignInMethod method;
  final AuthCredential credential;

  /// Apple says it exactly once, on the first sign-in.
  final String? name;
}

/// What the identity token [idToken] of Google or Apple says about the account.
/// Firebase checks the token when it is used.
@visibleForTesting
SignInMethod? methodInToken(AccountKind kind, String? idToken) {
  try {
    final claims = jsonDecode(utf8.decode(base64Url.decode(
        base64Url.normalize(idToken!.split('.')[1])))) as Map<String, dynamic>;
    return SignInMethod(
      kind: kind,
      id: claims['sub'] as String,
      email: claims['email'] as String?,
    );
  } catch (_) {
    return null;
  }
}

/// The permanent methods on [user], in Firebase's own order.
List<SignInMethod> _methodsOf(User user) {
  final methods = <SignInMethod>[];
  for (final info in user.providerData) {
    final kind = switch (info.providerId) {
      'apple.com' => AccountKind.apple,
      'google.com' => AccountKind.google,
      _ => null,
    };
    if (kind != null && !methods.any((m) => m.kind == kind)) {
      methods.add(
          SignInMethod(kind: kind, id: info.uid ?? '', email: info.email));
    }
  }
  return methods;
}

AuthUser toAuthUser(User user) {
  final methods = _methodsOf(user);
  return AuthUser(
    uid: user.uid,
    // A linked account is no longer isAnonymous, and an account with no
    // provider left is a guest again — so the list IS the answer.
    kind: methods.isEmpty ? AccountKind.anonymous : methods.first.kind,
    displayName: user.displayName,
    email: user.email,
    methods: [...methods]..sort((a, b) => a.kind.index - b.kind.index),
  );
}

/// Everything Firebase Auth, behind one seam. Constructed with a null
/// [FirebaseAuth] on platforms/builds without Firebase — then [userChanges]
/// is a steady null and every sign-in throws [AuthUnavailableException].
///
/// Sign-in methods return the signed-in [AuthUser], or null when the user
/// cancelled the provider's own UI (not an error, nothing to show).
class AuthService {
  AuthService(this._auth);

  final FirebaseAuth? _auth;
  bool _googleInitialized = false;

  bool get available => _auth != null;

  Stream<AuthUser?> userChanges() {
    final auth = _auth;
    if (auth == null) return Stream<AuthUser?>.value(null);
    return auth
        .userChanges()
        .map((user) => user == null ? null : toAuthUser(user));
  }

  AuthUser? get currentUser {
    final user = _auth?.currentUser;
    return user == null ? null : toAuthUser(user);
  }

  FirebaseAuth get _required =>
      _auth ??
      (throw const AuthUnavailableException(
          'Cloud accounts are not available on this platform.'));

  Future<AuthUser?> signInAnonymously() async {
    final credential = await _required.signInAnonymously();
    final user = credential.user;
    return user == null ? null : toAuthUser(user);
  }

  Future<AuthUser?> signInWithCustomToken(String token) async {
    final credential = await _required.signInWithCustomToken(token);
    final user = credential.user;
    return user == null ? null : toAuthUser(user);
  }

  /// On the web the provider flows leave the page for the auth bridge and the
  /// result comes back as a custom token (see auth_bridge.dart and
  /// AuthController). There is deliberately NO popup path (blocked on iOS
  /// Safari, hangs forever inside an installed PWA) and NO in-app
  /// signInWithRedirect either — Safari partitions the cross-origin iframe
  /// storage that flow needs, so it completes on Google's side and delivers
  /// nothing. Both failure modes end here, at this seam.
  static const _noWebProviderFlow = AuthUnavailableException(
      'Web sign-in runs through the auth bridge — see AuthController.');

  /// The user a link is for. With [uid] it still has to be that account: the
  /// page of the provider can stay open for minutes, and the account may be
  /// signed out meanwhile.
  static User _toLink(FirebaseAuth auth, [String? uid]) {
    final user = auth.currentUser;
    if (user == null || uid != null && user.uid != uid) {
      throw const LinkRefusedException();
    }
    return user;
  }

  /// Whether [pick] can tell which account of this [kind] the artist chose
  /// before anything happens with it. Not for Apple on Android: there the
  /// browser signs in and links in one go.
  bool canPick(AccountKind kind) =>
      !kIsWeb &&
      !(kind == AccountKind.apple &&
          defaultTargetPlatform == TargetPlatform.android);

  /// The artist picks an account of this [kind] on the phone. Null when they
  /// closed the page. Signs nobody in and links nothing.
  Future<PickedAccount?> pick(AccountKind kind) =>
      kind == AccountKind.apple ? _pickApple() : _pickGoogle();

  /// Links [picked] to account [uid], which has to be signed in here still.
  Future<AuthUser?> link(PickedAccount picked, {required String uid}) =>
      _use(picked, linkTo: uid);

  Future<AuthUser?> _use(PickedAccount? picked, {String? linkTo}) async {
    if (picked == null) return null;
    final auth = _required;
    final result = linkTo != null
        ? await _toLink(auth, linkTo).linkWithCredential(picked.credential)
        : await auth.signInWithCredential(picked.credential);
    final user = result.user;
    if (user == null) return null;
    // Keep Apple's name on the Firebase profile or it's gone for good.
    final name = picked.name;
    if (name != null && (user.displayName ?? '').isEmpty) {
      await user.updateDisplayName(name);
    }
    return toAuthUser(user);
  }

  /// [link] upgrades the CURRENT (anonymous) user instead of switching users,
  /// and never signs anybody in anew.
  Future<AuthUser?> signInWithGoogle({bool link = false}) async {
    final auth = _required;
    if (kIsWeb) throw _noWebProviderFlow;
    final linked = link ? _toLink(auth).uid : null;
    return _use(await _pickGoogle(), linkTo: linked);
  }

  Future<AuthUser?> signInWithApple({bool link = false}) async {
    final auth = _required;
    if (kIsWeb) throw _noWebProviderFlow;
    final linked = link ? _toLink(auth).uid : null;
    if (canPick(AccountKind.apple)) {
      return _use(await _pickApple(), linkTo: linked);
    }
    // No native Apple flow on Android — Firebase drives the web flow.
    // 'name' matters as much as 'email': Apple returns it only on the first
    // authorization, so a request that omits it loses the name for good.
    final provider = AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    final result = linked != null
        ? await _toLink(auth, linked).linkWithProvider(provider)
        : await auth.signInWithProvider(provider);
    final user = result.user;
    return user == null ? null : toAuthUser(user);
  }

  /// iOS/macOS: the native Sign in with Apple sheet, replay-protected by
  /// a nonce (Apple signs the hash; Firebase checks it against the raw).
  Future<PickedAccount?> _pickApple() async {
    final rawNonce = _randomNonce();
    final AuthorizationCredentialAppleID appleCredential;
    try {
      appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
    final givenName = appleCredential.givenName;
    final name = givenName == null
        ? ''
        : [givenName, appleCredential.familyName]
            .whereType<String>()
            .join(' ')
            .trim();
    return PickedAccount(
      method: methodInToken(AccountKind.apple, appleCredential.identityToken) ??
          SignInMethod(
              kind: AccountKind.apple,
              id: appleCredential.userIdentifier ?? ''),
      credential: OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      ),
      name: name.isEmpty ? null : name,
    );
  }

  /// The signed-in user as the server knows them now, with a new ID token: the
  /// server compares the ids in the token with the linked accounts. Throws
  /// without an answer.
  Future<AuthUser?> refresh() async {
    final auth = _required;
    await auth.currentUser?.reload();
    await auth.currentUser?.getIdToken(true);
    return currentUser;
  }

  Future<void> updateDisplayName(String name) async {
    await _required.currentUser?.updateDisplayName(name.trim());
  }

  Future<void> signOut() async {
    if (_googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Google's local session is best-effort cleanup.
      }
    }
    await _required.signOut();
  }

  Future<PickedAccount?> _pickGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleInitialized) {
      await google.initialize();
      _googleInitialized = true;
    }
    final GoogleSignInAccount account;
    try {
      account = await google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthUnavailableException(
          'Google sign-in returned no identity token.');
    }
    return PickedAccount(
      method: methodInToken(AccountKind.google, idToken) ??
          SignInMethod(
              kind: AccountKind.google, id: account.id, email: account.email),
      credential: GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  static String _randomNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
        length, (_) => charset[random.nextInt(charset.length)]).join();
  }
}
