import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';

/// Shared live.tips 2.0 building blocks: cards, pills, chips, segmented
/// controls, list rows — the vocabulary every screen speaks.

/// White (light) / #1E1A16 (dark) card with the 1px warm border.
class LtCard extends StatelessWidget {
  const LtCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 20,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final body = Padding(padding: padding, child: child);
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }
}

/// "TONIGHT'S GOAL" — tracked-out Outfit micro label.
class LtSectionLabel extends StatelessWidget {
  const LtSectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: outfitStyle(
        11,
        color ?? context.lt.textMuted,
        weight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }
}

/// [text] as a [Text] in this place lays it out.
TextPainter _measureText(BuildContext context, String text, TextStyle style) =>
    TextPainter(
      text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style).merge(
              MediaQuery.boldTextOf(context)
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();

/// What stands on the right of an [LtRow], or under its text where it does not
/// fit there.
abstract interface class LtRowSide implements Widget {
  /// How wide it is on one line.
  double widthIn(BuildContext context);
}

/// Status of the connected account: green Live, soft-accent Test, neutral
/// Demo, amber-dotted Relay (a live.tips jar with no Stripe key).
enum LtKeyStatus { live, test, demo, relay }

class StatusPill extends StatelessWidget implements LtRowSide {
  const StatusPill({super.key, required this.status, this.compact = false});

  final LtKeyStatus status;
  final bool compact;

  static const _dotSize = 7.0;
  static const _dotGap = 6.0;

  double get _side => compact ? 10 : 12;

  String _label(BuildContext context) =>
      context.s.t('widgets.lt_ui.status_${status.name}');

  TextStyle _style(Color color) => outfitStyle(compact ? 11 : 12, color);

  @override
  double widthIn(BuildContext context) {
    final label =
        _measureText(context, _label(context), _style(context.lt.text));
    final width = label.width.ceilToDouble();
    label.dispose();
    return 2 * _side + _dotSize + _dotGap + width;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final (bg, fg) = switch (status) {
      LtKeyStatus.live => (c.successContainer, c.onSuccessContainer),
      LtKeyStatus.test => (c.warningContainer, c.onWarningContainer),
      LtKeyStatus.demo || LtKeyStatus.relay => (c.chip, c.textSecondary),
    };
    final dot = switch (status) {
      LtKeyStatus.live => c.success,
      LtKeyStatus.test => c.warning,
      LtKeyStatus.demo => c.textMuted,
      LtKeyStatus.relay => kGold,
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: _side,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _dotSize,
            height: _dotSize,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: _dotGap),
          Flexible(child: Text(_label(context), style: _style(fg))),
        ],
      ),
    );
  }
}

/// A few short choices next to each other, one of them chosen.
class LtChoiceChips<T> extends StatelessWidget implements LtRowSide {
  const LtChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelect,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelect;

  static const _side = 10.0;
  static const _gap = 4.0;

  static TextStyle _style(Color color) => outfitStyle(12, color);

  @override
  double widthIn(BuildContext context) {
    var width = _gap * (values.length - 1);
    for (final value in values) {
      final label =
          _measureText(context, labelOf(value), _style(context.lt.text));
      width += 2 * _side + label.width.ceilToDouble();
      label.dispose();
    }
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Wrap(
      spacing: _gap,
      runSpacing: _gap,
      children: [
        for (final value in values)
          Material(
            color: value == selected ? c.accent : c.chip,
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onSelect(value),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: _side, vertical: 5),
                child: Text(
                  labelOf(value),
                  style: _style(
                      value == selected ? c.onAccent : c.textSecondary),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Soft rounded pill — "Step 1 of 2", "~2 min", the A4 selector…
class LtPill extends StatelessWidget {
  const LtPill({
    super.key,
    required this.label,
    this.soft = true,
    this.icon,
    this.trailing,
    this.onTap,
  });

  final String label;

  /// true → accent-soft (coral tint); false → neutral chip.
  final bool soft;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final bg = soft ? c.accentSoft : c.chip;
    final fg = soft ? c.onAccentSoft : c.textSecondary;
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 5),
          ],
          Text(label, style: outfitStyle(12, fg)),
          if (trailing != null) ...[const SizedBox(width: 4), trailing!],
        ],
      ),
    );
    if (onTap == null) return pill;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: pill,
    );
  }
}

/// Two-step onboarding progress: filled coral segments on a warm track.
class LtProgressSegments extends StatelessWidget {
  const LtProgressSegments({
    super.key,
    required this.total,
    required this.filled,
  });

  final int total;
  final int filled;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i < filled ? c.accent : c.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The hero CTA: coral, radius 14, soft coral glow in light mode.
class LtPrimaryButton extends StatelessWidget {
  const LtPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon,
    this.onPressed,
    this.busy = false,
  });

  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final light = Theme.of(context).brightness == Brightness.light;
    final child = busy
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              // On the grey of a disabled button.
              color: c.accent,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 20),
              ],
            ],
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: light && onPressed != null && !busy
            ? [
                BoxShadow(
                  color: c.accent.withValues(alpha: 0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : const [],
      ),
      child: FilledButton(onPressed: busy ? null : onPressed, child: child),
    );
  }
}

/// Full-width destructive secondary action — red outline, quieter than the
/// coral primary. Shared by the payment-method editors ("Disconnect Stripe",
/// "Remove Revolut", …) so every method screen removes the same way.
class LtDangerButton extends StatelessWidget {
  const LtDangerButton({
    super.key,
    required this.label,
    this.icon = Icons.link_off_rounded,
    this.onPressed,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: busy ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: c.danger,
          side: BorderSide(color: c.danger.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        icon: busy
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: c.danger,
                ),
              )
            : Icon(icon, size: 18),
        label: Text(label),
      ),
    );
  }
}

/// 36px round accent-soft icon button — the copy/share/print trio.
class LtIconCircleButton extends StatelessWidget {
  const LtIconCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.size = 36,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final button = Material(
      color: c.accentSoft,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * 0.47, color: c.onAccentSoft),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Circle with the fan's initial: named fans get the coral tint,
/// anonymous ones stay neutral.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar({
    super.key,
    required this.name,
    this.anonymous = false,
    this.size = 36,
  });

  final String name;
  final bool anonymous;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final bg = anonymous ? c.chip : c.accentSoft;
    final fg = anonymous ? c.textSecondary : c.onAccentSoft;
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        initial,
        style: outfitStyle(size * 0.39, fg, weight: FontWeight.w700),
      ),
    );
  }
}

/// Segmented control on the warm chip track; the selected segment floats
/// on a card-colored pill.
class LtSegmented<T> extends StatelessWidget {
  const LtSegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.labelOf,
    this.iconOf,
  });

  final List<T> values;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T) labelOf;
  final IconData? Function(T)? iconOf;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.chip,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final v in values)
            Expanded(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => onChanged(v),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 3, vertical: 8),
                    decoration: BoxDecoration(
                      color: v == selected ? c.card : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: v == selected
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ]
                          : const [],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (iconOf?.call(v) != null) ...[
                          Icon(
                            iconOf!(v),
                            size: 17,
                            color: v == selected ? c.text : c.textSecondary,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              labelOf(v),
                              style: outfitStyle(
                                13,
                                v == selected ? c.text : c.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A settings-card row: icon · title/subtitle · trailing. Compose inside
/// [LtRowGroup] which draws the dividers.
class LtRow extends StatelessWidget {
  const LtRow({
    super.key,
    this.icon,
    this.iconColor,
    this.connected,
    this.leading,
    required this.title,
    this.titleColor,
    this.subtitle,
    this.error,
    this.value,
    this.badge,
    this.chips,
    this.trailing,
    this.chevron = false,
    this.onTap,
  }) : assert((value == null && badge == null && chips == null) ||
            (trailing == null && leading == null)),
        assert(value == null || (badge == null && chips == null)),
        assert(badge == null || chips == null);

  final IconData? icon;
  final Color? iconColor;

  /// A dot before the icon: green for what works, a ring for what does not.
  final bool? connected;
  final Widget? leading;
  final String title;
  final Color? titleColor;
  final String? subtitle;

  /// Why the last tap on the row did nothing.
  final String? error;

  /// The current choice, on the right. On a narrow phone it wraps, so that the
  /// title never has to break inside a word. Where that would take more than
  /// two lines or break the value inside a word, it stands under the title. A
  /// word too long even for that gets smaller until it fits.
  final String? value;

  /// What kind of key the row is about, on the right. Where the title or the
  /// subtitle would have to break inside a word for it, it stands under them.
  final LtKeyStatus? badge;

  /// The choices of the row. They make room for the words like [badge].
  final LtChoiceChips<Object>? chips;
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: value == null && badge == null && chips == null
          ? _content(context)
          : LayoutBuilder(
              builder: (context, box) => _content(context, width: box.maxWidth),
            ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }

  /// What the right side may take of a row that is [width] wide: everything but
  /// the longest word of [texts].
  double _sideWidth(BuildContext context, double width, double gap,
      List<(String, TextStyle)> texts) {
    var word = 0.0;
    for (final (text, style) in texts) {
      final painter = _measureText(context, text, style);
      word = math.max(word, painter.minIntrinsicWidth.ceilToDouble());
      painter.dispose();
    }
    final taken = (connected == null ? 0 : _dotSize + _dotGap) +
        (icon == null ? 0 : _iconSize + _iconGap) +
        word +
        gap +
        (chevron ? _chevronSize : 0);
    return math.max(0, width - taken);
  }

  /// Whether [value] reads well in [width]: on two lines at most, no word
  /// broken.
  bool _valueFits(BuildContext context, double width) {
    final value = _measureText(context, this.value!, _valueStyle);
    // Asked before the text has a limit: a word that had to break counts only
    // its longest piece.
    final word = value.minIntrinsicWidth;
    value.layout(maxWidth: width);
    final fits = word <= width && value.computeLineMetrics().length <= 2;
    value.dispose();
    return fits;
  }

  /// The text size at which the longest word of [value] fits in [width], the
  /// room under the title. Never smaller than normal text.
  TextScaler _valueScaler(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    final size = _valueStyle.fontSize!;
    final scale = scaler.scale(size) / size;
    final value = _measureText(context, this.value!, _valueStyle);
    final word = value.minIntrinsicWidth;
    value
      ..textScaler = TextScaler.noScaling
      ..layout();
    final normal = value.minIntrinsicWidth;
    value.dispose();
    if (word <= width || scale <= 1) return scaler;
    // The space between the letters keeps its size, so the word does not
    // shrink as fast as its letters. Half a pixel is left for rounding.
    final part = (width - 0.5 - normal) / (word - normal);
    return TextScaler.linear(1 + (scale - 1) * math.max(0, part));
  }

  static const _dotSize = 9.0;
  static const _dotGap = 12.0;
  static const _iconSize = 22.0;
  static const _iconGap = 14.0;
  static const _valueGap = 10.0;
  static const _chipsGap = 14.0;
  static const _chevronSize = 22.0;
  static const _titleStyle = TextStyle(
    fontFamily: kFontBody,
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
  );
  static const _subtitleStyle =
      TextStyle(fontFamily: kFontBody, fontSize: 12.5, height: 1.4);
  static const _valueStyle = TextStyle(fontFamily: kFontBody, fontSize: 13.5);

  Widget _content(BuildContext context, {double width = 0}) {
    final c = context.lt;
    final LtRowSide? aside =
        badge == null ? chips : StatusPill(status: badge!, compact: true);
    final gap = chips == null ? _valueGap : _chipsGap;
    final side = value == null && aside == null
        ? 0.0
        : _sideWidth(context, width, gap, [
            (title, _titleStyle),
            if (aside != null && subtitle != null) (subtitle!, _subtitleStyle),
          ]);
    final below = value != null && !_valueFits(context, side);
    final belowScaler = below
        ? _valueScaler(context, _sideWidth(context, width, 0, const []))
        : null;
    final asideBelow = aside != null && aside.widthIn(context) > side;
    Widget valueText(TextAlign align) => Text(
          value!,
          textAlign: align,
          textScaler: belowScaler,
          style: _valueStyle.copyWith(color: c.textSecondary),
        );
    return Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 14)],
          if (connected case final connected?) ...[
            Container(
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(
                color: connected ? c.success : Colors.transparent,
                shape: BoxShape.circle,
                border: connected
                    ? null
                    : Border.all(color: c.textFaint, width: 1.5),
              ),
            ),
            const SizedBox(width: _dotGap),
          ],
          if (icon != null) ...[
            Icon(icon, size: _iconSize, color: iconColor ?? c.textSecondary),
            const SizedBox(width: _iconGap),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _titleStyle.copyWith(color: titleColor ?? c.text),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    subtitle!,
                    style: _subtitleStyle.copyWith(color: c.textSecondary),
                  ),
                ],
                if (below) ...[
                  const SizedBox(height: 1),
                  valueText(TextAlign.start),
                ],
                if (asideBelow) ...[const SizedBox(height: 6), aside],
                if (error != null) ...[
                  const SizedBox(height: 4),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      error!,
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12.5,
                        color: Theme.of(context).colorScheme.error,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (value != null && !below) ...[
            const SizedBox(width: _valueGap),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: side),
              child: valueText(TextAlign.end),
            ),
          ],
          if (aside != null && !asideBelow) ...[
            SizedBox(width: gap),
            aside,
          ],
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          if (chevron)
            Icon(Icons.chevron_right_rounded, size: _chevronSize, color: c.textMuted),
        ],
    );
  }
}

/// [child] (an icon) wearing the coral "unread" dot on its corner.
class LtUnreadDot extends StatelessWidget {
  const LtUnreadDot({
    super.key,
    required this.child,
    required this.unread,
    this.dotKey,
    this.semanticLabel,
  });

  final Widget child;
  final bool unread;
  final Key? dotKey;

  /// What the dot means, for a reader who cannot see it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (unread)
          Positioned(
            top: -2,
            right: -3,
            child: Semantics(
              label: semanticLabel,
              child: Container(
                key: dotKey,
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.card, width: 1.5),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Card that stacks [LtRow]s (or anything) with hairline dividers between.
class LtRowGroup extends StatelessWidget {
  const LtRowGroup({super.key, this.header, required this.children});

  /// Optional section label rendered inside the card ("ACCOUNT", …).
  final String? header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return LtCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 2),
              child: LtSectionLabel(header!),
            ),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: c.divider),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Bottom-sheet single-choice picker. Returns the tapped value.
Future<T?> showLtPicker<T>({
  required BuildContext context,
  required String title,
  required List<T> values,
  required T selected,
  required String Function(T) labelOf,
  String Function(T)? detailOf,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      final c = context.lt;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 10),
                child: Text(
                  title,
                  style: outfitStyle(18, c.text, weight: FontWeight.w700),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  children: [
                    for (final v in values)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.of(context).pop(v),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: v == selected
                                ? c.accentSoft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      labelOf(v),
                                      style: TextStyle(
                                        fontFamily: kFontBody,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: v == selected
                                            ? c.onAccentSoft
                                            : c.text,
                                      ),
                                    ),
                                    if (detailOf != null)
                                      Text(
                                        detailOf(v),
                                        style: TextStyle(
                                          fontFamily: kFontBody,
                                          fontSize: 12.5,
                                          color: v == selected
                                              ? c.onAccentSoft
                                              : c.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (v == selected)
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: c.onAccentSoft,
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Numbered step bullet (soft coral circle).
class LtStepNumber extends StatelessWidget {
  const LtStepNumber(this.number, {super.key, this.size = 26});

  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
      child: Text(
        '$number',
        style: outfitStyle(size * 0.5, c.onAccentSoft, weight: FontWeight.w700),
      ),
    );
  }
}

/// Small stat card — "ALL-TIME / $1,824".
class LtStatCard extends StatelessWidget {
  const LtStatCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return LtCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LtSectionLabel(label),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: moneyStyle(20, c.text, height: 1.3)),
          ),
        ],
      ),
    );
  }
}
