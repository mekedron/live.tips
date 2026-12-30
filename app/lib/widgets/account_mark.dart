import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../domain/app_account.dart';

/// The letter of Google or the apple, as the sign-in rows show it.
class AccountMark extends StatelessWidget {
  const AccountMark(this.kind, {super.key, this.size = 22});

  final AccountKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => kind == AccountKind.apple
      ? Icon(Icons.apple, size: size, color: context.lt.text)
      : Text(
          'G',
          style: outfitStyle(size * 0.78, context.lt.text,
              weight: FontWeight.w800),
        );
}

/// [child] in the round soft badge in front of a row.
class RoundBadge extends StatelessWidget {
  const RoundBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.lt.accentSoft,
          shape: BoxShape.circle,
        ),
        child: child,
      );
}
