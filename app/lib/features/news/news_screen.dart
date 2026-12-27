import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/news.dart';
import '../../l10n/app_localizations.dart';
import '../../state/news.dart';
import '../../widgets/lt_ui.dart';
import '../settings/song_requests_screen.dart';
import '../stripe/stripe_steps_screen.dart';
import 'news_widgets.dart';

/// Every news entry that concerns the artist, newest first. Ordinary entries
/// are complete here, so seeing the list is reading them; an important one
/// stays unread until its own page was opened.
class NewsScreen extends ConsumerStatefulWidget {
  const NewsScreen({super.key});

  @override
  ConsumerState<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends ConsumerState<NewsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(newsMarksProvider.notifier).markShown(
          ref.read(newsListProvider).where((entry) => !entry.important));
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(newsListProvider);
    final unread = ref.watch(unreadImportantNewsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.s.t('news.title'))),
      body: entries.isEmpty
          ? const _NoNews()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    LtRowGroup(
                      children: [
                        for (final entry in entries)
                          _NewsRow(
                              entry: entry, unread: unread.contains(entry)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _NewsRow extends StatelessWidget {
  const _NewsRow({required this.entry, required this.unread});

  final NewsEntry entry;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final text = newsText(context, entry);
    final paragraphs = entry.important ? [text.summary!] : text.body;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.important) ...[
                  LtPill(label: s.t('news.important')),
                  const SizedBox(height: 6),
                ],
                Text.rich(
                  TextSpan(children: [
                    if (unread)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Semantics(
                          label: s.t('news.unread'),
                          child: Container(
                            key: ValueKey('unread-news-${entry.id}'),
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 7),
                            decoration: BoxDecoration(
                              color: c.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    TextSpan(text: text.title),
                  ]),
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                for (final paragraph in paragraphs) ...[
                  const SizedBox(height: 1),
                  Text(
                    paragraph,
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 12.5,
                      height: 1.4,
                      color: c.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 3),
                Text(
                  newsDate(context, entry),
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 12,
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (entry.important)
            Icon(Icons.chevron_right_rounded, size: 22, color: c.textMuted),
        ],
      ),
    );
    // One node per entry for a screen reader, or the whole card reads as one.
    return MergeSemantics(
      child: entry.important
          ? InkWell(
              onTap: () => openNewsEntry(Navigator.of(context), entry),
              child: row,
            )
          : row,
    );
  }
}

/// An important entry in full, with the button that leads to its screen.
class NewsEntryScreen extends ConsumerStatefulWidget {
  const NewsEntryScreen({super.key, required this.entry});

  final NewsEntry entry;

  @override
  ConsumerState<NewsEntryScreen> createState() => _NewsEntryScreenState();
}

class _NewsEntryScreenState extends ConsumerState<NewsEntryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(newsMarksProvider.notifier).markRead(widget.entry);
      }
    });
  }

  void _run(NewsAction action) {
    switch (action) {
      case NewsAction.songRequests:
        Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const SongRequestsScreen()));
      case NewsAction.stripeKeyMove:
        unawaited(openStripeSteps(context, move: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final entry = widget.entry;
    final text = newsText(context, entry);
    final action = entry.action;
    return Scaffold(
      appBar: AppBar(title: Text(context.s.t('news.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              if (entry.important)
                Align(
                  alignment: Alignment.centerLeft,
                  child: LtPill(label: context.s.t('news.important')),
                ),
              const SizedBox(height: 12),
              Semantics(
                header: true,
                child: Text(
                  text.title,
                  style: outfitStyle(24, c.text, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                newsDate(context, entry),
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 12.5,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              for (final paragraph in text.body)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(
                    paragraph,
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 15,
                      height: 1.5,
                      color: c.text,
                    ),
                  ),
                ),
              if (action != null && ref.watch(newsActionableProvider(entry)))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: LtPrimaryButton(
                    label: text.button!,
                    onPressed: () => _run(action),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoNews extends StatelessWidget {
  const _NoNews();

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.campaign_rounded, size: 40, color: c.textFaint),
            const SizedBox(height: 12),
            Text(
              s.t('news.empty_title'),
              style: outfitStyle(16, c.text, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              s.t('news.empty_subtitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 13,
                height: 1.45,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
