import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/news.dart';
import '../../l10n/app_localizations.dart';
import '../../state/live_session_controller.dart';
import '../../state/news.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/route_depth.dart';
import '../../state/terms_notice.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/notice_dialog.dart';
import 'news_widgets.dart';

/// Raises "What's new" over the shell, once per start at most, at a moment
/// when it interrupts nothing: the shell itself is on screen, no set is on or
/// left unfinished, and no terms notice is due. The stage lock exists only
/// inside a running set, so waiting for the set covers it too.
class NewsGate extends ConsumerStatefulWidget {
  const NewsGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NewsGate> createState() => _NewsGateState();
}

class _NewsGateState extends ConsumerState<NewsGate> {
  bool _open = false;

  static List<NewsEntry> _due({
    required int depth,
    required bool set,
    required bool held,
    required AsyncValue<TermsNoticeTarget?> terms,
    required List<NewsEntry> news,
  }) {
    // The terms go first, so until they have answered nobody else speaks.
    if (depth != 0 || set || held || terms.isLoading || terms.value != null) {
      return const [];
    }
    return news;
  }

  @override
  Widget build(BuildContext context) {
    final due = _due(
      depth: ref.watch(routeDepthProvider),
      set: newsWaitsForSet(ref.watch),
      held: ref.watch(newsHeldProvider),
      terms: ref.watch(termsNoticeProvider),
      news: ref.watch(dueNewsProvider),
    );
    if (due.isNotEmpty && !_open) {
      // Next frame, not this one: see TermsNoticeGate.
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show()));
    }
    return widget.child;
  }

  Future<void> _show() async {
    if (!mounted || _open) return;
    final due = _due(
      depth: ref.read(routeDepthProvider),
      set: newsWaitsForSet(ref.read),
      held: ref.read(newsHeldProvider),
      terms: ref.read(termsNoticeProvider),
      news: ref.read(dueNewsProvider),
    );
    if (due.isEmpty) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _open = true;
    // Resolved up front: the answer can arrive after this shell is gone.
    final marks = ref.read(newsMarksProvider.notifier);
    final held = ref.read(newsHeldProvider.notifier);
    final navigator = Navigator.of(context, rootNavigator: true);

    final answer = await showDialog<NewsAnswer>(
      context: context,
      builder: (_) => NewsDialog(entries: due),
    );
    if (!(answer?.withdrawn ?? false)) {
      held.hold();
      marks.markShown(due);
      if (answer?.open case final entry?) openNewsEntry(navigator, entry);
    }
    _open = false;
    if (mounted) setState(() {});
  }
}

/// How the dialog ended when the artist did not simply close it.
@immutable
class NewsAnswer {
  /// The app took the dialog down, not the artist: nothing counts as read.
  const NewsAnswer.withdrawn()
      : withdrawn = true,
        open = null;

  const NewsAnswer.readMore(NewsEntry this.open) : withdrawn = false;

  final bool withdrawn;
  final NewsEntry? open;
}

/// All unread news in one view. Ordinary entries are complete here; important
/// ones come first, in a box, with a summary and the way to their page.
/// "Got it", "Not now", the X, back and a tap outside all resolve to null.
class NewsDialog extends ConsumerWidget {
  const NewsDialog({super.key, required this.entries});

  final List<NewsEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // News speaks to one artist, and never beside a set. When either stops
    // being true the dialog leaves without an answer.
    void withdraw() {
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      Navigator.of(context).removeRoute(route, const NewsAnswer.withdrawn());
    }

    ref.listen(rootWorldProvider, (_, _) => withdraw());
    void check() {
      if (newsWaitsForSet(ref.read)) withdraw();
    }

    ref.listen(liveSessionProvider.select((s) => s != null), (_, _) => check());
    ref.listen(storedSessionProvider, (_, _) => check());
    ref.listen(activeSessionProvider, (_, _) => check());

    final s = context.s;
    final important = entries.any((entry) => entry.important);
    void close() => Navigator.of(context).pop();

    return NoticeDialog(
      title: s.t('news.title'),
      footerPadding: important
          ? const EdgeInsets.symmetric(horizontal: 22, vertical: 4)
          : const EdgeInsets.fromLTRB(22, 14, 22, 14),
      footer: important
          ? TextButton(
              onPressed: close, child: Text(s.t('terms_notice.later')))
          : LtPrimaryButton(label: s.t('stage.got_it'), onPressed: close),
      children: [
        const SizedBox(height: 6),
        for (final entry in entries)
          Padding(
            padding: EdgeInsets.only(bottom: entry == entries.last ? 6 : 16),
            child: entry.important
                ? _ImportantEntry(entry: entry)
                : _OrdinaryEntry(entry: entry),
          ),
      ],
    );
  }
}

class _OrdinaryEntry extends StatelessWidget {
  const _OrdinaryEntry({required this.entry});

  final NewsEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final text = newsText(context, entry);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text.title,
            style: outfitStyle(15, c.text, weight: FontWeight.w700)),
        for (final paragraph in text.body) ...[
          const SizedBox(height: 3),
          Text(
            paragraph,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 14,
              height: 1.45,
              color: c.text,
            ),
          ),
        ],
      ],
    );
  }
}

class _ImportantEntry extends StatelessWidget {
  const _ImportantEntry({required this.entry});

  final NewsEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final text = newsText(context, entry);
    return SizedBox(
      width: double.infinity,
      child: ImportantNewsBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(context.s.t('news.important'),
                  style: outfitStyle(12, c.onAccent)),
            ),
            const SizedBox(height: 8),
            Text(text.title,
                style: outfitStyle(15, c.text, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              text.summary!,
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 13.5,
                height: 1.45,
                color: c.text,
              ),
            ),
            const SizedBox(height: 12),
            ReadMoreButton(
              onPressed: () =>
                  Navigator.of(context).pop(NewsAnswer.readMore(entry)),
            ),
          ],
        ),
      ),
    );
  }
}
