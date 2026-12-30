import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/lt_ui.dart';

/// A page of the first start: what it is about at the top, what to tap at the
/// bottom. The column is 560 wide on a tablet. On a phone held sideways the
/// buttons stand next to the text.
class StartPage extends StatelessWidget {
  /// Whether a page this high has room for the large logo of a first screen. A
  /// small phone has it, but not while a banner stands above the page: the
  /// buttons come first.
  static bool roomForLogo(double height) => height >= 560;

  const StartPage({
    super.key,
    this.title,
    this.leading = true,
    this.actions,
    this.notice,
    this.logo,
    required this.top,
    this.bottom = const [],
    this.pinned = false,
    this.sideways,
  });

  final String? title;

  /// Whether there is a way back at the top.
  final bool leading;
  final List<Widget>? actions;

  /// Above everything else.
  final Widget? notice;

  /// Between [notice] and [top], where there is room for it ([roomForLogo]).
  final Widget? logo;
  final List<Widget> top;
  final List<Widget> bottom;

  /// Whether [bottom] stays in sight and only [top] scrolls. For a page that is
  /// taller than a phone.
  final bool pinned;

  /// The two halves on a phone held sideways, where [top] and [bottom] are not
  /// the right ones.
  final ({List<Widget> left, List<Widget> right})? sideways;

  @override
  Widget build(BuildContext context) {
    // The size of the screen, not of what a keyboard leaves of it: the page
    // must not change its shape while somebody types.
    final screen = MediaQuery.sizeOf(context);
    final beside =
        bottom.isNotEmpty && screen.height < 480 && screen.width >= 640;
    final empty = !leading && title == null && actions == null;
    return Scaffold(
      appBar: AppBar(
        // Without anything in it the bar only takes room.
        toolbarHeight: empty ? 0 : null,
        automaticallyImplyLeading: leading,
        title: title == null ? null : Text(title!),
        actions: actions,
      ),
      body: SafeArea(
        child: beside
            ? _beside()
            : pinned
                ? _scrolling()
                : _under(),
      ),
      // Messages of the app float above it.
      bottomNavigationBar:
          pinned && !beside && bottom.isNotEmpty ? _bar(context) : null,
    );
  }

  Widget _under() => LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: 560, minHeight: box.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _column([
                      ?notice,
                      if (roomForLogo(box.maxHeight)) ?logo,
                      ...top,
                    ]),
                    if (bottom.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: _column(bottom),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _scrolling() => SingleChildScrollView(
        child: _wide(const EdgeInsets.fromLTRB(20, 16, 20, 20),
            [?notice, ?logo, ...top]),
      );

  Widget _bar(BuildContext context) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Divider(height: 1, thickness: 1, color: context.lt.border),
            _wide(const EdgeInsets.fromLTRB(20, 12, 20, 8), bottom),
          ],
        ),
      );

  Widget _wide(EdgeInsets padding, List<Widget> children) => Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(padding: padding, child: _column(children)),
        ),
      );

  /// A phone held sideways: what to tap stands next to the text, so that
  /// nobody has to scroll to find it.
  Widget _beside() => Row(
        children: [
          Expanded(
            flex: sideways == null ? 3 : 1,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 20),
              child: _column(sideways?.left ?? [?notice, ?logo, ...top]),
            ),
          ),
          Expanded(
            flex: sideways == null ? 2 : 1,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 8, 20, 20),
                child: _column(sideways?.right ?? bottom),
              ),
            ),
          ),
        ],
      );

  Widget _column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
}

class StartHeading extends StatelessWidget {
  const StartHeading(this.text,
      {super.key, this.centered = false, this.maxLines});

  final String text;
  final bool centered;

  /// For a heading with a name in it, which can be long.
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          text,
          textAlign: centered ? TextAlign.center : null,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: outfitStyle(26, context.lt.text, weight: FontWeight.w800),
        ),
      );
}

/// The sentence under a heading.
class StartLead extends StatelessWidget {
  const StartLead(this.text, {super.key, this.centered = false});

  final String text;
  final bool centered;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: BoldText(
          text,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          color: context.lt.textSecondary,
          boldColor: context.lt.text,
        ),
      );
}

/// A translated sentence with its important words between `**`, and with the
/// buttons on somebody else's page between `[[` and `]]`.
class BoldText extends StatelessWidget {
  const BoldText(
    this.text, {
    super.key,
    this.size = 15,
    this.color,
    this.boldColor,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final double size;
  final Color? color;
  final Color? boldColor;
  final TextAlign textAlign;

  static final _framed = RegExp(r'\[\[|\]\]');

  /// Looks like a button, so that the artist knows what to look for there.
  InlineSpan _button(LtColors c, String label) => WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            border: Border.all(color: c.textFaint),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            // The sentence around it is scaled as a whole.
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: size - 1.5,
              height: 1.3,
              fontWeight: FontWeight.w700,
              color: boldColor ?? c.text,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final parts = text.split('**');
    final c = context.lt;
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontFamily: kFontBody,
          fontSize: size,
          height: 1.5,
          color: color ?? c.text,
        ),
        children: [
          for (final (i, part) in parts.indexed)
            if (i.isOdd)
              TextSpan(
                text: part,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: boldColor ?? c.text,
                ),
              )
            else
              for (final (j, words) in part.split(_framed).indexed)
                if (j.isOdd) _button(c, words) else TextSpan(text: words),
        ],
      ),
      textAlign: textAlign,
    );
  }
}

/// The round picture above a heading.
class StartBadge extends StatelessWidget {
  const StartBadge(this.icon, {super.key, this.kind = StartBadgeKind.plain});

  final IconData icon;
  final StartBadgeKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final (background, color) = switch (kind) {
      StartBadgeKind.plain => (c.accentSoft, c.accent),
      StartBadgeKind.done => (c.successContainer, c.success),
      StartBadgeKind.problem => (kGold.withValues(alpha: 0.18), c.text),
    };
    return Center(
      child: Container(
        width: 68,
        height: 68,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: 34, color: color),
      ),
    );
  }
}

enum StartBadgeKind { plain, done, problem }

/// A quiet box with one thing to know. [attention] is for what the artist has
/// to do something about.
class StartNote extends StatelessWidget {
  const StartNote({
    super.key,
    required this.icon,
    required this.text,
    this.attention = false,
  });

  final IconData icon;
  final String text;
  final bool attention;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: attention ? kGold.withValues(alpha: 0.12) : c.chip,
        borderRadius: BorderRadius.circular(14),
        border: attention
            ? Border.all(color: kGold.withValues(alpha: 0.4))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: attention ? c.text : c.textSecondary),
          const SizedBox(width: 12),
          Expanded(child: BoldText(text, size: 13.5)),
        ],
      ),
    );
  }
}

/// A round soft icon with a title and a line under it.
class StartRow extends StatelessWidget {
  const StartRow({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.trailing,
    this.soft = true,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? trailing;

  /// Whether the icon stands in a coloured circle.
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Row(
      children: [
        if (soft)
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration:
                BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
            child: Icon(icon, size: 21, color: c.accent),
          )
        else
          Icon(icon, size: 22, color: c.textSecondary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: outfitStyle(15.5, c.text)),
              const SizedBox(height: 2),
              Text(
                body,
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 13.5,
                  height: 1.4,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}

/// The quiet second or third choice under the buttons.
class StartTextButton extends StatelessWidget {
  const StartTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: outfitStyle(14.5, color ?? context.lt.textSecondary),
        ),
      );
}

/// The numbered steps on somebody else's page.
class StartSteps extends StatelessWidget {
  const StartSteps(this.steps, {super.key});

  final List<String> steps;

  @override
  Widget build(BuildContext context) => LtCard(
        child: Column(
          children: [
            for (final (i, step) in steps.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LtStepNumber(i + 1),
                    const SizedBox(width: 12),
                    Expanded(child: BoldText(step, size: 14.5)),
                  ],
                ),
              ),
          ],
        ),
      );
}
