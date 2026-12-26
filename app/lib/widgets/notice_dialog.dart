import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The frame of a notice over the shell: a title and an X, a body that
/// scrolls, and a footer that stays in view under it. The X, back and a tap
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

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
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
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          // Clear of the X.
                          padding: const EdgeInsets.only(right: 32),
                          child: Semantics(
                            header: true,
                            namesRoute: true,
                            child: Text(
                              title,
                              style: outfitStyle(20, c.text,
                                  weight: FontWeight.w700),
                            ),
                          ),
                        ),
                        ...children,
                      ],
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
