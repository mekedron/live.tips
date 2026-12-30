import 'package:flutter/widgets.dart';

import '../../domain/app_account.dart';
import '../../domain/sign_in_method.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/profile_switcher.dart';

/// What stands for the account behind [method]: its address, or why there is
/// none to read.
String methodAddress(BuildContext context, SignInMethod method) =>
    method.knownEmail ??
    context.s.t(method.emailHidden
        ? 'sign_out_others.email_hidden'
        : 'sign_out_others.email_unknown');

/// One line in a list: "Google, anna@example.com". Null is a sign-in that is
/// neither Google nor Apple.
String methodLine(BuildContext context, AccountKind? kind, String? email) {
  final s = context.s;
  if (kind == null) {
    final other = s.t('sign_out_others.other_method');
    return email == null ? other : '$other, $email';
  }
  final provider = accountProviderLabel(context, kind);
  final known = SignInMethod(kind: kind, id: '', email: email).knownEmail;
  return known == null
      ? s.t('sign_out_others.line_hidden', {'provider': provider})
      : '$provider, $known';
}

/// The sentence [key] about [method], with its {email}. Without one to name it
/// is the sentence `[key]_unknown`, which says "this Google account".
String methodSentence(BuildContext context, String key, SignInMethod method,
    [Map<String, String> args = const {}]) {
  final email = method.knownEmail;
  final provider = accountProviderLabel(context, method.kind);
  return context.s.t(email == null ? '${key}_unknown' : key, {
    'provider': provider,
    'email': ?email,
    ...args,
  });
}
