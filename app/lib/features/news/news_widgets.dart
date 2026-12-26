import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../domain/news.dart';
import '../../l10n/app_localizations.dart';
import '../../state/root_world.dart';
import 'news_screen.dart';

/// An entry's text in the language on screen, the app's own names filled in.
NewsText newsText(BuildContext context, NewsEntry entry) {
  final s = context.s;
  final text = entry.textIn(s.locale.languageCode);
  String named(String value) => resolveNewsNames(value, s.t);
  return NewsText(
    title: named(text.title),
    summary: text.summary == null ? null : named(text.summary!),
    button: text.button == null ? null : named(text.button!),
    body: [for (final paragraph in text.body) named(paragraph)],
  );
}

String newsDate(BuildContext context, NewsEntry entry) =>
    DateFormat.yMMMMd(context.s.locale.languageCode)
        .format(DateTime.parse(entry.date));

/// Opens an important entry's own page, which is what marks it as read. Bound
/// to the profile on screen: whom an entry concerns is a fact about that one.
void openNewsEntry(NavigatorState navigator, NewsEntry entry) =>
    navigator.push(
        RootBoundRoute<void>(builder: (_) => NewsEntryScreen(entry: entry)));

/// The coral box around important news.
class ImportantNewsBox extends StatelessWidget {
  const ImportantNewsBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.accentSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.accent.withValues(alpha: 0.35)),
      ),
      child: child,
    );
  }
}

/// "Read more", the one way from a summary to an important entry's page.
class ReadMoreButton extends StatelessWidget {
  const ReadMoreButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      child: Text(
        context.s.t('news.read_more'),
        style: outfitStyle(13.5, c.onAccent, weight: FontWeight.w700),
      ),
    );
  }
}

/// An important entry nobody has opened yet, at the top of Settings.
class UnreadNewsCard extends StatelessWidget {
  const UnreadNewsCard({super.key, required this.entry});

  final NewsEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return ImportantNewsBox(
      child: Row(
        children: [
          Icon(Icons.campaign_rounded, size: 20, color: c.onAccentSoft),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              newsText(context, entry).title,
              style: outfitStyle(14, c.text, weight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          ReadMoreButton(
              onPressed: () => openNewsEntry(Navigator.of(context), entry)),
        ],
      ),
    );
  }
}
