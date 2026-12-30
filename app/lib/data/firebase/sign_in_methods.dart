import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../domain/app_account.dart';
import '../../domain/sign_in_method.dart';
import 'callables.dart';

/// Why the server refused something about the sign-in methods. The names are its
/// `details.reason`, see functions/src/sign-in-methods.ts.
enum MethodRefusal {
  /// This Google or Apple account does not open the live.tips account.
  off('method-off'),

  /// An account the artist wants to keep is not linked like that any more.
  changed('methods-changed'),

  /// Nothing would be left to sign in with.
  noneLeft('no-method-left'),

  /// It opens another live.tips account.
  inUse('in-use'),

  /// The session itself came in with it.
  ownSession('own-session');

  const MethodRefusal(this.reason);
  final String reason;

  /// The refusal that [error] carries, or null: another error, or none of ours.
  static MethodRefusal? of(Object error) {
    if (error is MethodRefusedException) return error.refusal;
    if (error is! FirebaseFunctionsException) return null;
    final details = error.details;
    final reason = details is Map ? details['reason'] : null;
    return values.where((r) => r.reason == reason).firstOrNull;
  }
}

class MethodRefusedException implements Exception {
  const MethodRefusedException(this.refusal);
  final MethodRefusal refusal;
  @override
  String toString() => 'refused: ${refusal.reason}';
}

/// The kept methods as `private/security` has them.
KeptMethods? keptMethodsOf(Map<String, dynamic>? security) {
  final stored = security?['signInMethods'];
  if (stored is! Map) return null;
  return {
    for (final kind in const [AccountKind.google, AccountKind.apple])
      if (stored[kind.name] case {'id': final String id}) kind: id,
  };
}

/// The list of sign-in methods of account [uid], which signs the requests.
class SignInMethodService {
  SignInMethodService(this.uid,
      {FirebaseFunctions? Function()? functions, FirebaseFirestore? db})
      : _functions = functions,
        _db = db;

  final String uid;
  final FirebaseFunctions? Function()? _functions;
  final FirebaseFirestore? _db;

  DocumentReference<Map<String, dynamic>>? get _security =>
      _db?.doc('users/$uid/private/security');

  /// The list from the server itself, never the stored copy: what follows would
  /// be wrong with an old one. Throws when there is no answer.
  Future<KeptMethods?> kept() async {
    final doc = _security;
    if (doc == null) return null;
    final snap = await doc
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 10));
    return keptMethodsOf(snap.data());
  }

  /// The list as far as this device knows, to show it.
  Stream<KeptMethods?> watch() =>
      _security?.snapshots().map((snap) => keptMethodsOf(snap.data())) ??
      Stream.value(null);

  Future<Map<String, dynamic>> _call(String name, Map<String, dynamic> args) {
    final functions = _functions?.call();
    if (functions == null) throw StateError('$uid is not signed in here');
    return callCallable(functions, name, args);
  }

  /// Puts [method] on the list. [method] has to come from the artist's own
  /// sign-in at Google or Apple just now. False when the account has no list:
  /// then nothing has changed.
  Future<bool> keep(SignInMethod method) async {
    final data = await _call(
        'keepSignInMethod', {'kind': method.kind.name, 'id': method.id});
    return data['listed'] == true;
  }

  /// Takes the account of this [kind] off the list and unlinks it.
  /// [forReplacement] is for the last one, when another of the kind follows at
  /// once: [newId], if it is known already.
  Future<void> remove(AccountKind kind,
          {bool forReplacement = false, String? newId}) =>
      _call('removeSignInMethod', {
        'kind': kind.name,
        if (forReplacement) 'forReplacement': true,
        'newId': ?newId,
      });
}
