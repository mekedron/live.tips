import 'dart:async';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:http/http.dart' show ClientException;

import '../core/legal.dart';
import '../data/firebase/account_sessions.dart' show AccountLimitException;
import '../data/firebase/auth_service.dart' show AuthUnavailableException;
import '../data/firebase/sign_in_methods.dart' show MethodRefusal;
import '../domain/pending_redirect.dart';
import '../l10n/app_localizations.dart';

/// Why a sign-in did not work, as far as it changes what to do next.
enum SignInErrorKind {
  offline,

  /// No answer within the time limit. It may still have worked on the server.
  slow,
  accountLimit,

  /// The email belongs to an account with the other sign-in.
  otherSignIn,

  /// Linking: another account has this sign-in.
  inUse,
  switchedOff,

  /// The account does not take this Google or Apple sign-in any more.
  removed,

  /// Linked, but nobody knows whether the live.tips account takes it already.
  notAdded,

  /// This sign-in is off on our side: trying again cannot help.
  notOffered,

  /// Accounts did not start on this device.
  unavailable,
  failed,
}

/// What an artist reads when a sign-in did not work. The error itself goes to
/// the console: its text is for developers and in English.
class SignInError {
  const SignInError(this.kind, [this._vars = const {}]);

  /// [provider] is the [PendingRedirect.provider] of the attempt, if known.
  factory SignInError.of(Object error, {String? provider}) => switch (error) {
        _ when MethodRefusal.of(error) == MethodRefusal.off =>
          const SignInError(SignInErrorKind.removed),
        _ when MethodRefusal.of(error) == MethodRefusal.inUse =>
          const SignInError(SignInErrorKind.inUse),
        AccountLimitException(:final max) =>
          SignInError(SignInErrorKind.accountLimit, {'max': max}),
        AuthUnavailableException() =>
          const SignInError(SignInErrorKind.unavailable),
        TimeoutException() => const SignInError(SignInErrorKind.slow),
        ClientException() => const SignInError(SignInErrorKind.offline),
        FirebaseException(:final code) =>
          SignInError.ofCode(code, provider: provider),
        _ => const SignInError(SignInErrorKind.failed),
      };

  /// [provider] as in [SignInError.of].
  factory SignInError.notAdded(String provider) =>
      SignInError(SignInErrorKind.notAdded, {'provider': _names[provider]});

  factory SignInError.ofCode(String code, {String? provider}) =>
      switch (_plain(code)) {
        'network-request-failed' ||
        'unavailable' ||
        'deadline-exceeded' =>
          const SignInError(SignInErrorKind.offline),
        'account-exists-with-different-credential' =>
          const SignInError(SignInErrorKind.otherSignIn),
        'credential-already-in-use' ||
        'email-already-in-use' =>
          const SignInError(SignInErrorKind.inUse),
        'method-off' => const SignInError(SignInErrorKind.removed),
        'user-disabled' => SignInError(SignInErrorKind.switchedOff,
            {'email': Uri.parse(kSupportEmailUrl).path}),
        'operation-not-allowed' when _names.containsKey(provider) =>
          SignInError(
              SignInErrorKind.notOffered, {'provider': _names[provider]}),
        _ => const SignInError(SignInErrorKind.failed),
      };

  static const _names = {'apple': 'Apple', 'google': 'Google'};

  /// Whether [code] says that the artist changed their mind. That is no error.
  static bool isCancel(String code) => const {
        'canceled',
        'cancelled',
        'user-cancelled',
        'web-context-canceled',
        'web-context-cancelled',
        'redirect-cancelled-by-user',
      }.contains(_plain(code));

  /// Android writes ERROR_WEB_CONTEXT_CANCELED, the sign-in page
  /// auth/user-cancelled.
  static String _plain(String code) => code
      .toLowerCase()
      .replaceAll('_', '-')
      .replaceFirst(RegExp('^(auth/|error-)'), '');

  final SignInErrorKind kind;
  final Map<String, Object?> _vars;

  static const _keys = {
    SignInErrorKind.offline: 'sign_in.error.offline',
    SignInErrorKind.slow: 'sign_in.error.slow',
    SignInErrorKind.accountLimit: 'sign_in.error.account_limit',
    SignInErrorKind.otherSignIn: 'sign_in.error.other_sign_in',
    SignInErrorKind.inUse: 'sign_in.error.in_use',
    SignInErrorKind.switchedOff: 'sign_in.error.switched_off',
    SignInErrorKind.removed: 'sign_in.error.removed',
    SignInErrorKind.notAdded: 'sign_in.error.not_added',
    SignInErrorKind.notOffered: 'sign_in.error.not_offered',
    SignInErrorKind.unavailable: 'sign_in.error.unavailable',
    SignInErrorKind.failed: 'sign_in.error.failed',
  };

  String text(AppLocalizations s) => s.t(_keys[kind]!, {
        ..._vars,
        if (kind == SignInErrorKind.notAdded) ...{
          'settings': s.t('settings.main.title'),
          'methods': s.t('settings.sign_in_methods.row_title'),
        },
        if (kind == SignInErrorKind.inUse) ...{
          'settings': s.t('settings.main.title'),
          'switch': s.t('settings.account.switch_title'),
        },
      });
}
