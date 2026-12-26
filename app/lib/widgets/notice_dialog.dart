import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The frame of a notice over the shell: a title and an X, a body that scrolls
/// under them, and a footer. Only the body moves, unless there is no room for
/// that: see [hasRoom]. The X, back and a tap
/// outside all pop null.
class NoticeDialog extends StatelessWidget {
  const NoticeDialog({
    super.key,
    required this.title,
    required this.children,
    required this.footer,
    this.footerPadding = const EdgeInsets.fromLTRB(22, 12, 22, 14),
  });

  final String title;

  /// The scrolling part under the title.
  final List<Widget> children;

  final Widget footer;
  final EdgeInsets footerPadding;

  /// Whether the parts around the body can stay in view. With large text or a
  /// very low window they would leave no room to read the rest, so there they
  /// scroll with it.
  static bool hasRoom(BuildContext context) {
    final media = MediaQuery.of(context);
    return media.textScaler.scale(10) <= 13 && media.size.height >= 560;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final pinTitle = hasRoom(context);
    final heading = Padding(
      // Clear of the X, and of the text that scrolls away under it.
      padding: const EdgeInsets.only(right: 32, bottom: 10),
      child: Semantics(
        header: true,
        namesRoute: true,
        child: Text(
          title,
          style: outfitStyle(20, c.text, weight: FontWeight.w700),
        ),
      ),
    );
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pinTitle)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                    child: heading,
                  ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(22, pinTitle ? 0 : 22, 22, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [if (!pinTitle) heading, ...children],
                    ),
                  ),
                ),
                // Text runs on under this line whenever the notice is taller
                // than the window.
                Divider(height: 1, thickness: 1, color: c.divider),
                Padding(padding: footerPadding, child: footer),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Icons.close_rounded, size: 22),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
