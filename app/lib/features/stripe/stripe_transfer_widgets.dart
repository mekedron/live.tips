import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/stripe/key_transfer.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/qr_card.dart';
import '../settings/add_device_screen.dart' show mmss;

/// The pieces of the two pages that move a Stripe key between devices.

class TransferPage extends StatelessWidget {
  const TransferPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: children,
            ),
          ),
        ),
      );
}

class TransferIntro extends StatelessWidget {
  const TransferIntro(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: kFontBody,
            fontSize: 13.5,
            height: 1.45,
            color: context.lt.textSecondary,
          ),
        ),
      );
}

/// A card with one thing to say. Without an [icon] it is busy.
class TransferCard extends StatelessWidget {
  const TransferCard({
    super.key,
    this.icon,
    this.iconColor,
    this.title,
    required this.text,
    this.children = const [],
  });

  final IconData? icon;
  final Color? iconColor;
  final String? title;
  final String text;

  /// Below the text, the buttons above all.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (icon != null)
            Icon(icon, size: 40, color: iconColor ?? c.textMuted)
          else
            const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          const SizedBox(height: 14),
          if (title != null) ...[
            Text(
              title!,
              textAlign: TextAlign.center,
              style: outfitStyle(19, c.text, weight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
          if (children.isNotEmpty) const SizedBox(height: 18),
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            child,
          ],
        ],
      ),
    );
  }
}

/// The code with the time it has left.
class TransferCodeCard extends StatefulWidget {
  const TransferCodeCard({
    super.key,
    required this.code,
    required this.expiresAt,
    this.left = 'settings.add_device.expires_in',
  });

  final KeyTransferCode code;
  final DateTime expiresAt;

  /// The text with the time that is left.
  final String left;

  @override
  State<TransferCodeCard> createState() => _TransferCodeCardState();
}

class _TransferCodeCardState extends State<TransferCodeCard> {
  late final Timer _ticker;

  Duration get _left {
    final left = widget.expiresAt.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  void initState() {
    super.initState();
    _ticker =
        Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LtCard(
        child: Column(
          children: [
            QrBlock(data: widget.code.text),
            const SizedBox(height: 14),
            LtPill(
              icon: Icons.timer_outlined,
              label: context.s.t(widget.left, {'time': mmss(_left)}),
            ),
          ],
        ),
      );
}

/// The way on after a code that led nowhere: the camera again on the device
/// that [scanned], a new code on the one that showed it.
class TransferAgainButton extends StatelessWidget {
  const TransferAgainButton(
      {super.key, required this.scanned, required this.onPressed});

  final bool scanned;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => LtPrimaryButton(
        label: context.s.t(
            scanned ? 'stripe.late.retry' : 'settings.add_device.regenerate'),
        icon: Icons.refresh_rounded,
        onPressed: onPressed,
      );
}

/// The camera did not open. It may the next time, when the artist allows it.
class TransferNoCameraCard extends StatelessWidget {
  const TransferNoCameraCard(
      {super.key, required this.onShow, required this.onScan});

  final VoidCallback onShow;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return TransferCard(
      icon: Icons.no_photography_rounded,
      text: s.t('stripe.code.camera'),
      children: [
        LtPrimaryButton(
          label: s.t('stripe.code.show'),
          icon: Icons.qr_code_rounded,
          onPressed: onShow,
        ),
        OutlinedButton(
          onPressed: onScan,
          child: Text(s.t('stripe.late.retry')),
        ),
      ],
    );
  }
}

/// A code that led nowhere: why, and what to do.
class TransferFailedCard extends StatelessWidget {
  const TransferFailedCard(
      {super.key, required this.text, required this.button, this.other});

  final String text;
  final Widget button;

  /// Another way, below it.
  final Widget? other;

  @override
  Widget build(BuildContext context) => TransferCard(
        icon: text == context.s.t('stripe.code.expired') ||
                text == context.s.t('start.key.expired')
            ? Icons.timer_off_rounded
            : Icons.error_outline_rounded,
        text: text,
        children: [button, ?other],
      );
}

String keyTransferError(AppLocalizations s, KeyTransferException error,
        {bool newFlow = false}) =>
    s.t(switch (error.failure) {
      KeyTransferFailure.expired when newFlow => 'start.key.expired',
      KeyTransferFailure.offline when newFlow => 'start.save.offline',
      _ when newFlow => 'start.key.unknown',
      KeyTransferFailure.expired => 'stripe.code.expired',
      KeyTransferFailure.offline => 'stripe.code.offline',
      _ => 'stripe.code.unknown',
    });

/// The yellow line in the question before a key is sent.
class TransferWarning extends StatelessWidget {
  const TransferWarning(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kGold.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: c.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
