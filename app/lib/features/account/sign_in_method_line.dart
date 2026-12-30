import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../domain/sign_in_method.dart';
import '../../widgets/account_mark.dart';
import '../../widgets/profile_switcher.dart';
import 'sign_in_method_text.dart';

/// The account behind [method], so that the artist recognizes it.
class SignInMethodLine extends StatelessWidget {
  const SignInMethodLine(this.method, {super.key});

  final SignInMethod method;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final small = TextStyle(
      fontFamily: kFontBody,
      fontSize: 13,
      height: 1.45,
      color: c.textSecondary,
    );
    return Row(
      children: [
        RoundBadge(child: AccountMark(method.kind)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(accountProviderLabel(context, method.kind), style: small),
              Text(
                methodAddress(context, method),
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
              if (method.emailHidden)
                HiddenAddress(method.email!, style: small, start: c.text),
            ],
          ),
        ),
      ],
    );
  }
}

/// An address that Apple made up, with the part to compare standing out.
class HiddenAddress extends StatelessWidget {
  const HiddenAddress(this.address,
      {super.key, required this.style, required this.start});

  final String address;
  final TextStyle style;
  final Color start;

  @override
  Widget build(BuildContext context) {
    final part = hiddenAddressStart(address);
    return Text.rich(TextSpan(style: style, children: [
      TextSpan(
        text: part,
        style: TextStyle(color: start, fontWeight: FontWeight.w700),
      ),
      TextSpan(text: address.substring(part.length)),
    ]));
  }
}

String hiddenAddressStart(String address) {
  final name = address.split('@').first;
  return name.length > 6 ? name.substring(0, 6) : name;
}
