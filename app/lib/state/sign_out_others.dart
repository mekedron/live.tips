import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase/auth_service.dart';
import '../data/firebase/link_codes.dart';
import '../data/firebase/sign_in_methods.dart';
import '../domain/sign_in_method.dart';
import '../domain/sign_out_note.dart';
import 'auth_providers.dart';
import 'device_providers.dart';
import 'providers.dart';

/// How "Sign out everywhere else" ended for one account.
class SignOutOthersResult {
  const SignOutOthersResult({
    required this.uid,
    required this.service,
    this.revoked,
    this.signedIn = false,
    this.kept = const [],
    this.removed = const [],
    this.refusal,
    this.sessionOver = false,
  });

  /// The account that was open when the artist tapped, and its own sign-in.
  final String uid;
  final AuthService service;

  /// What the server did. Null when it refused or never answered.
  final RevokedSessions? revoked;

  /// Whether this device has its new session.
  final bool signedIn;

  /// What opens the account from now on, as the artist chose it.
  final List<SignInMethod> kept;

  /// What opens it no more: what this sign-out has removed, and what the artist
  /// called somebody else's and went before it, to make room for their own.
  final List<RemovedMethod> removed;

  /// Why the server did nothing, when it was about the sign-in methods.
  final MethodRefusal? refusal;

  /// The answer was lost, and this device turned out to be signed out too.
  final bool sessionOver;

  SignOutOthersResult copyWith(
          {bool? signedIn, List<RemovedMethod>? removed}) =>
      SignOutOthersResult(
        uid: uid,
        service: service,
        revoked: revoked,
        signedIn: signedIn ?? this.signedIn,
        kept: kept,
        removed: removed ?? this.removed,
        refusal: refusal,
        sessionOver: sessionOver,
      );
}

/// [removed] and those of [more] that are not among them.
List<RemovedMethod> withRemoved(
    List<RemovedMethod> removed, Iterable<RemovedMethod> more) {
  final all = [...removed];
  for (final method in more) {
    final named = all.any((r) =>
        r.kind == method.kind &&
        r.email?.toLowerCase() == method.email?.toLowerCase());
    if (!named) all.add(method);
  }
  return all;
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

  /// The open account.
  String get open =>
      ref.read(authControllerProvider).user?.uid ??
      ref.read(accountsDirectoryProvider).activeAccountId;

  /// Signs out the other devices of account [uid], the one that was open when
  /// the artist was asked. From then on only [keep] opens it, and [remove] is
  /// what they said is not theirs. Null when it left this device meanwhile: there
  /// is nobody to sign in and nobody to tell.
  Future<SignOutOthersResult?> start(String uid,
      {List<SignInMethod> keep = const [],
      List<SignInMethod> remove = const []}) async {
    // Read before the wait: the artist may open another account during it.
    final service = ref.read(authServiceProvider);
    final deviceId = ref.read(deviceRegistryProvider).deviceId;
    final local = ref.read(localStoreProvider);
    // Its new session has to land in [service], which belongs to the open one.
    if (open != uid) {
      return SignOutOthersResult(uid: uid, service: service, kept: keep);
    }
    final foreign = {...?local.readSignOutNote(uid)?.marked, ...remove}
        .where((m) => !keep.contains(m));
    ref.read(authControllerProvider.notifier).beginCut(uid);
    RevokedSessions? revoked;
    MethodRefusal? refusal;
    var sessionOver = false;
    // The answer may get lost and this session end with the others. Then only
    // this says why, and what to sign in with.
    if (keep.isNotEmpty) {
      await local.saveSignOutPress(SignOutPress(uid: uid, kept: keep.first));
    }
    try {
      revoked = await ref
          .read(accountLinkCodesProvider)(uid)
          .revokeAllOtherDevices(deviceId, keep: keep, remove: remove);
      await local.clearSignOutNote(uid);
    } on LinkCodeError catch (e) {
      refusal = e.refusal;
      if (refusal != null) {
        await local.clearSignOutPress(uid);
      } else if (keep.isNotEmpty) {
        try {
          sessionOver = await ref
                  .read(authControllerProvider.notifier)
                  .refreshUser(uid) ==
              null;
          if (sessionOver) {
            ref.read(signOutFlowPausedProvider.notifier).resume();
            await local.clearSignOutNote(uid);
          }
          // Otherwise the server may still be at it, and this session end in a
          // moment. The press stays for that.
        } catch (_) {
          // Nobody knows yet.
        }
      }
    }
    return signIn(SignOutOthersResult(
      uid: uid,
      service: service,
      revoked: revoked,
      kept: keep,
      removed: revoked == null
          ? const []
          : withRemoved(revoked.removed,
              [for (final m in foreign) (kind: m.kind, email: m.email)]),
      refusal: refusal,
      sessionOver: sessionOver,
    ));
  }

  /// Redeems the token of [result]. It stays good for an hour, so this may be
  /// tried again.
  Future<SignOutOthersResult?> signIn(SignOutOthersResult result) async {
    if (!ref.read(accountsDirectoryProvider).contains(result.uid)) return null;
    final token = result.revoked?.token;
    if (token == null) return result;
    // Counted again: a token asked for during the sign-out may be from before.
    ref.read(authControllerProvider.notifier).beginCut(result.uid);
    final signedIn = await ref
        .read(authControllerProvider.notifier)
        .signInAgain(result.service, result.uid, token);
    if (signedIn) {
      await ref.read(localStoreProvider).clearSignOutPress(result.uid);
      // The account may show another email and fewer sign-in methods now.
      if (result.kept.isNotEmpty) unawaited(_refresh(result.uid));
    }
    return result.copyWith(signedIn: signedIn);
  }

  Future<void> _refresh(String uid) async {
    try {
      await ref.read(authControllerProvider.notifier).refreshUser(uid);
    } catch (e) {
      debugPrint('account not read after the sign-out: $e');
    }
  }

  /// Whether the open account is the one [result] is about.
  bool isOpen(SignOutOthersResult result) => result.uid == open;

  /// For whatever page is open, as soon as the account is.
  void keep(SignOutOthersResult result) =>
      state = {...state, result.uid: result};

  /// The kept result of the open account, which the caller shows.
  SignOutOthersResult? take() {
    final result = state[open];
    if (result != null) state = {...state}..remove(result.uid);
    return result;
  }
}

final signOutOthersProvider =
    NotifierProvider<SignOutOthers, Map<String, SignOutOthersResult>>(
        SignOutOthers.new);

/// Whether the artist has put off the unfinished "Sign out everywhere else" of
/// the open account. Until the next start, or until they open an account again.
class SignOutFlowPaused extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
    return false;
  }

  void pause() => state = true;

  void resume() => state = false;
}

final signOutFlowPausedProvider =
    NotifierProvider<SignOutFlowPaused, bool>(SignOutFlowPaused.new);
