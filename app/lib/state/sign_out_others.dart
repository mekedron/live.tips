import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase/auth_service.dart';
import '../data/firebase/link_codes.dart';
import 'auth_providers.dart';
import 'device_providers.dart';

/// How "Sign out everywhere else" ended for one account.
class SignOutOthersResult {
  const SignOutOthersResult({
    required this.uid,
    required this.service,
    this.revoked,
    this.signedIn = false,
  });

  /// The account that was open when the artist tapped, and its own sign-in.
  final String uid;
  final AuthService service;

  /// What the server did. Null when it refused or never answered.
  final RevokedSessions? revoked;

  /// Whether this device has its new session.
  final bool signedIn;
}

/// The kill switch, from the tap to the new session of this device. It ends
/// the old one, so what follows depends neither on the page with the button
/// nor on the account being open: a guest without the new session has lost the
/// account.
///
/// The state holds the results that nobody could show yet, by account.
class SignOutOthers extends Notifier<Map<String, SignOutOthersResult>> {
  @override
  Map<String, SignOutOthersResult> build() => const {};

  String get _open =>
      ref.read(authControllerProvider).user?.uid ??
      ref.read(accountsDirectoryProvider).activeAccountId;

  /// Null when the account left this device meanwhile: there is nobody to
  /// sign in and nobody to tell.
  Future<SignOutOthersResult?> start() async {
    // Read before the wait: the artist may open another account during it.
    final uid = _open;
    final service = ref.read(authServiceProvider);
    final deviceId = ref.read(deviceRegistryProvider).deviceId;
    RevokedSessions? revoked;
    try {
      revoked = await ref
          .read(linkCodeServiceProvider)
          .revokeAllOtherDevices(deviceId);
    } on LinkCodeError {
      revoked = null;
    }
    return signIn(
        SignOutOthersResult(uid: uid, service: service, revoked: revoked));
  }

  /// Redeems the token of [result]. It stays good for an hour, so this may be
  /// tried again.
  Future<SignOutOthersResult?> signIn(SignOutOthersResult result) async {
    if (!ref.read(accountsDirectoryProvider).contains(result.uid)) return null;
    final token = result.revoked?.token;
    if (token == null) return result;
    return SignOutOthersResult(
      uid: result.uid,
      service: result.service,
      revoked: result.revoked,
      signedIn: await ref
          .read(authControllerProvider.notifier)
          .signInAgain(result.service, result.uid, token),
    );
  }

  /// Whether the open account is the one [result] is about.
  bool isOpen(SignOutOthersResult result) => result.uid == _open;

  /// For whatever page is open, as soon as the account is.
  void keep(SignOutOthersResult result) =>
      state = {...state, result.uid: result};

  /// The kept result of the open account, which the caller shows.
  SignOutOthersResult? take() {
    final result = state[_open];
    if (result != null) state = {...state}..remove(result.uid);
    return result;
  }
}

final signOutOthersProvider =
    NotifierProvider<SignOutOthers, Map<String, SignOutOthersResult>>(
        SignOutOthers.new);
