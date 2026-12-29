import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/external_link.dart';
import '../../core/stripe_onboarding.dart';
import '../../core/theme.dart';
import '../../domain/stripe_leftovers.dart';
import '../../l10n/app_localizations.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/stripe_leftovers.dart';
import '../../state/venue_providers.dart';
import '../../widgets/lt_ui.dart';
import 'stripe_widgets.dart';

/// How the artist closed the list: "Everything is done", or anything that means
/// "not now".
enum StripeListAnswer { done, later }

/// The list "Clean up in Stripe": what the artist has to switch off in Stripe
/// themselves. [deleted] when it does not follow a disconnect right away. Null
/// when something else than the artist closed it.
Future<StripeListAnswer?> showStripeLeftovers(
        BuildContext context, List<KeptLeftovers> left,
        {bool deleted = false}) =>
    showDialog<StripeListAnswer>(
      context: context,
      // A tap beside the dialog is no answer.
      barrierDismissible: false,
      builder: (context) => _StripeCleanUpList(left, deleted: deleted),
    );

/// Shows the list and keeps the answer. False when the artist gave none.
Future<bool> askStripeCleanUp(
    BuildContext context, WidgetRef ref, List<KeptLeftovers> left,
    {bool deleted = false}) async {
  // Whatever opened the list may be gone when it closes.
  final leftovers = ref.read(stripeLeftoversProvider.notifier);
  final answer = await showStripeLeftovers(context, left, deleted: deleted);
  switch (answer) {
    case StripeListAnswer.done:
      await leftovers.read(left);
    case StripeListAnswer.later:
      await leftovers.later(left);
    case null:
      return false;
  }
  return true;
}

class _StripeCleanUpList extends ConsumerStatefulWidget {
  const _StripeCleanUpList(this.left, {required this.deleted});

  final List<KeptLeftovers> left;
  final bool deleted;

  @override
  ConsumerState<_StripeCleanUpList> createState() => _StripeCleanUpListState();
}

class _StripeCleanUpListState extends ConsumerState<_StripeCleanUpList> {
  static const _songsAtFirst = 5;

  /// The rows the artist has tapped. Whether a link is off by now only Stripe
  /// knows.
  final _opened = <String>{};

  /// The lists whose songs are all shown.
  final _unfolded = <String>{};

  /// Until it is known, no row may send the artist to song links in use.
  StripeInUse _used = const StripeInUse(songLinks: true);

  Widget _row(String key, String title, String url, {List<String> notes = const []}) {
    final s = context.s;
    final opened = _opened.contains(key);
    final lines = [...notes, if (opened) s.t('stripe.warn.left_opened')];
    return LtRow(
      title: title,
      subtitle: lines.isEmpty ? null : lines.join('\n'),
      trailing: Icon(
        opened ? Icons.check_rounded : Icons.open_in_new_rounded,
        size: opened ? 20 : 18,
        color: context.lt.textSecondary,
      ),
      onTap: () {
        openExternal(url);
        setState(() => _opened.add(key));
      },
    );
  }

  /// A list of an older version knows only how many songs there were.
  static bool _songsWithoutIds(KeptLeftovers kept) =>
      kept.left.linkList.isEmpty && kept.left.songs > 0;

  // The names in quotes are how Stripe lists the links, in every language.
  List<Widget> _linkRows(KeptLeftovers kept) {
    final s = context.s;
    final left = kept.left;
    final live = left.livemode;
    final test = [if (!live) s.t('stripe.warn.left_test')];
    final tipId = kept.tipLinkId;
    final songs = [
      for (final link in left.linkList)
        if (link.song != null) link,
    ];
    final folded =
        songs.length > _songsAtFirst && !_unfolded.contains(kept.id);
    return [
      if (tipId != null || left.linkList.isEmpty)
        _row(
          '${kept.id} tips',
          'Tips — ${left.pageName ?? stripeBandName(s, left.bandName)}',
          tipId == null
              ? paymentLinksDashboardUrl(livemode: live)
              : paymentLinkDashboardUrl(tipId, livemode: live),
          notes: test,
        ),
      for (final link in folded ? songs.take(_songsAtFirst) : songs)
        _row(
          link.id,
          'Request — ${link.song}'.trimRight(),
          paymentLinkDashboardUrl(link.id, livemode: live),
          notes: test,
        ),
      if (folded)
        LtRow(
          title: s.t('stripe.warn.left_songs_all', {'count': '${songs.length}'}),
          titleColor: context.lt.accent,
          trailing: Icon(Icons.keyboard_arrow_down_rounded,
              size: 20, color: context.lt.accent),
          onTap: () => setState(() => _unfolded.add(kept.id)),
        ),
      if (_songsWithoutIds(kept) && !_used.songLinks)
        _row(
          '${kept.id} songs',
          s.t('stripe.warn.left_songs_old', {'count': '${left.songs}'}),
          songLinksDashboardUrl(livemode: live),
          notes: [...test, s.t('stripe.warn.left_songs_old_how')],
        ),
    ];
  }

  List<Widget> _hookRows(KeptLeftovers kept) {
    final s = context.s;
    final live = kept.left.livemode;
    final address = kept.left.webhook!;
    final ids = kept.webhookIds;
    final title = s.t('stripe.warn.left_hook_title');
    if (ids.isEmpty) {
      return [
        _row('${kept.id} hook', title, webhooksDashboardUrl(livemode: live),
            notes: [
              s.t('stripe.warn.left_hook_name', {'address': _short(address)}),
            ]),
      ];
    }
    return [
      for (final id in ids)
        _row(id, title, webhookDashboardUrl(id, livemode: live), notes: [
          // With several nobody knows whose address it is.
          if (ids.length == 1 && address.startsWith('https:'))
            s.t('stripe.warn.left_hook_name', {'address': _short(address)}),
        ]),
    ];
  }

  static String _end(String address) =>
      address.length <= 8 ? address : address.substring(address.length - 8);

  /// The start, which is all Stripe shows on a phone, and the end, which tells
  /// two of them apart.
  static String _short(String address) {
    const start = 'https://tip.live.tips/';
    return address.startsWith(start) && address.length > start.length + 8
        ? '$start…${_end(address)}'
        : address;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    // Another device may connect the band again while this is open.
    _used = watchStripeInUse(ref) ?? _used;
    final left = stillToCleanUp(widget.left, _used);
    if (left.isEmpty) {
      final route = ModalRoute.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && route != null && route.isActive) {
          Navigator.of(context).removeRoute(route);
        }
      });
    }

    final named = {for (final kept in left) kept.left.bandName}.length > 1;
    final detail = TextStyle(
      fontFamily: kFontBody,
      fontSize: 12.5,
      height: 1.4,
      color: c.textSecondary,
    );
    final otherAccount =
        Text(s.t('stripe.warn.left_other_account'), style: detail);
    Widget how(String text) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child:
              Text(text, style: outfitStyle(14, c.text, weight: FontWeight.w600)),
        );
    Widget group(KeptLeftovers kept, List<Widget> rows) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: LtRowGroup(
            header: named ? stripeBandName(s, kept.left.bandName) : null,
            children: rows,
          ),
        );

    final links = [
      for (final kept in left)
        if (kept.surelyOld case final old when old.left.links) old,
    ];
    final maybe = [
      for (final kept in left)
        if (kept.maybeInAccount case final maybe when maybe.left.links) maybe,
    ];
    final hooks = [
      for (final kept in left)
        if (kept.left.webhook != null) kept,
    ];
    final exact = hooks.where((kept) => kept.webhookIds.isNotEmpty);
    final byAddress = hooks.where((kept) => kept.webhookIds.isEmpty);
    // Nothing else is in the list.
    final onlyMaybe = maybe.isNotEmpty && links.isEmpty && hooks.isEmpty;
    final linksOff = Text(s.t('stripe.warn.left_links_off'), style: detail);
    void close(StripeListAnswer answer) => Navigator.of(context).pop(answer);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) close(StripeListAnswer.later);
      },
      child: AlertDialog(
        constraints: const BoxConstraints(maxWidth: 440),
        // The names of songs need the room on a phone.
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        scrollable: true,
        title: Text(s.t(onlyMaybe
            ? 'stripe.warn.left_maybe_title'
            : widget.deleted
                ? 'stripe.warn.left_title_deleted'
                : 'stripe.warn.left_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // First, because only the links take money.
            if (links.isNotEmpty) ...[
              Text(s.t('stripe.warn.left_body_links')),
              how(s.t('stripe.warn.left_links_how')),
              for (final kept in links) group(kept, _linkRows(kept)),
              if (_used.songLinks && links.any(_songsWithoutIds)) ...[
                Text(s.t('stripe.warn.left_songs_mixed')),
                const SizedBox(height: 8),
              ],
              if (maybe.isEmpty) ...[
                linksOff,
                const SizedBox(height: 8),
                otherAccount,
                if (hooks.isNotEmpty) const SizedBox(height: 20),
              ],
            ],
            if (maybe.isNotEmpty) ...[
              if (!onlyMaybe) how(s.t('stripe.warn.left_maybe_title')),
              for (final name in {for (final kept in maybe) kept.left.bandName})
                Text(s.t('stripe.warn.left_maybe_body',
                    {'band': stripeBandName(s, name)})),
              how(onlyMaybe
                  ? s.t('stripe.warn.left_maybe_there',
                      {'done': s.t('stripe.warn.left_done')})
                  : s.t('stripe.warn.left_maybe_there_mixed')),
              Text(s.t('stripe.warn.left_maybe_not',
                  {'how': s.t('stripe.warn.left_links_how')})),
              const SizedBox(height: 8),
              for (final kept in maybe) group(kept, _linkRows(kept)),
              linksOff,
              const SizedBox(height: 8),
              otherAccount,
              if (hooks.isNotEmpty) const SizedBox(height: 20),
            ],
            if (hooks.isNotEmpty) ...[
              Text(s.t('stripe.warn.left_body_hook')),
              if (exact.isNotEmpty) how(s.t('stripe.warn.left_hook_how')),
              for (final kept in exact) group(kept, _hookRows(kept)),
              for (final kept in byAddress) ...[
                how(s.t('stripe.warn.left_hook_list',
                    {'end': _end(kept.left.webhook!)})),
                group(kept, _hookRows(kept)),
              ],
            ],
            const SizedBox(height: 8),
            if (links.isEmpty && maybe.isEmpty) ...[
              otherAccount, 
              const SizedBox(height: 8),
            ],
            Text(s.t('stripe.warn.left_keep'), style: detail),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => close(StripeListAnswer.later),
            child: Text(s.t('stripe.late.leave')),
          ),
          TextButton(
            onPressed: () => close(StripeListAnswer.done),
            child: Text(s.t('stripe.warn.left_done')),
          ),
        ],
      ),
    );
  }
}

/// The way back to the list, on every first screen the app can have. Empty when
/// nothing is left to do, during a set, in the demo and on a venue device.
class StripeCleanUpCard extends ConsumerWidget {
  const StripeCleanUpCard(
      {super.key, this.padding = const EdgeInsets.only(top: 14)});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final left = stillToCleanUp(
        ref.watch(stripeLeftoversProvider), watchStripeInUse(ref));
    if (left.isEmpty ||
        ref.watch(venueModeActiveProvider) ||
        ref.watch(appStateProvider.select((app) => app.demo)) ||
        ref.watch(liveSessionProvider.select((live) => live != null))) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    final old = left.any((kept) => kept.surelyOld.left.links);
    // The links may be in use, and nothing else is in the list.
    final maybe = !old && left.every((kept) => kept.left.webhook == null)
        ? left.first
        : null;
    return Padding(
      padding: padding,
      child: StripeNotice(
        icon: Icons.cleaning_services_rounded,
        title: s.t(maybe == null
            ? 'stripe.warn.left_title_deleted'
            : 'stripe.warn.left_maybe_title'),
        body: maybe != null
            ? s.t('stripe.warn.left_maybe_body',
                {'band': stripeBandName(s, maybe.left.bandName)})
            : s.t(old
                ? 'stripe.warn.left_card_links'
                : 'stripe.warn.left_card_hook'),
        action: s.t('stripe.warn.left_card_open'),
        onAction: () => askStripeCleanUp(context, ref, left, deleted: true),
      ),
    );
  }
}
