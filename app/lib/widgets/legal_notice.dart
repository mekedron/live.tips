import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../core/external_link.dart';
import '../core/legal.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';

/// "By continuing you accept…" — the line that makes the button beside it an
/// acceptance of the terms. Every screen that records an acceptance shows it;
/// a sign-in without it must record nothing.
class LegalNotice extends StatelessWidget {
  const LegalNotice({
    super.key,
    this.textAlign = TextAlign.center,
    this.onOpen = openExternal,
  });

  final TextAlign textAlign;

  /// Opens a document's URL. A seam for tests.
  final void Function(String url) onOpen;

  @override
  Widget build(BuildContext context) => LegalLinkText(
        context.s.t('legal.acceptance'),
        textAlign: textAlign,
        onOpen: onOpen,
      );
}

/// A translated sentence whose document names open the documents.
///
/// The links sit inside the sentence as `[label](terms)`, `[label](dpa)` and
/// `[label](privacy)`, so a language can inflect the document names and order
/// them its own way.
class LegalLinkText extends StatefulWidget {
  const LegalLinkText(
    this.text, {
    super.key,
    this.textAlign = TextAlign.start,
    this.onOpen = openExternal,
  });

  final String text;
  final TextAlign textAlign;

  /// Opens a document's URL. A seam for tests.
  final void Function(String url) onOpen;

  @override
  State<LegalLinkText> createState() => _LegalLinkTextState();
}

class _LegalLinkTextState extends State<LegalLinkText> {
  static final _link = RegExp(r'\[([^\]]+)\]\((terms|dpa|privacy)\)');

  late final Map<LegalDoc, TapGestureRecognizer> _taps = {
    for (final doc in LegalDoc.values)
      doc: TapGestureRecognizer()
        ..onTap = () => widget.onOpen(
              legalUrl(doc, context.s.locale.languageCode),
            ),
  };

  @override
  void dispose() {
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final text = widget.text;
    final spans = <InlineSpan>[];
    var end = 0;
    for (final match in _link.allMatches(text)) {
      spans
        ..add(TextSpan(text: text.substring(end, match.start)))
        ..add(TextSpan(
          text: match.group(1),
          style: TextStyle(
            color: c.accent,
            decoration: TextDecoration.underline,
            decorationColor: c.accent,
          ),
          recognizer: _taps[LegalDoc.values.byName(match.group(2)!)],
        ));
      end = match.end;
    }
    spans.add(TextSpan(text: text.substring(end)));
    return Text.rich(
      TextSpan(children: spans),
      textAlign: widget.textAlign,
      style: TextStyle(
        fontFamily: kFontBody,
        fontSize: 12.5,
        height: 1.45,
        color: c.textSecondary,
      ),
    );
  }
}
