import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'qr_card.dart';

/// Warns the artist that printed QR codes point at a dead link, and stays until
/// it is dismissed. The keep-alive had to replace the tip page: then it offers
/// the fresh QR to reprint. Or the link went with the account's copy of the
/// profile, and there is no new one yet: then it stands above the setup. Renders
/// nothing when there's no notice.
class ReprintNoticeCard extends ConsumerWidget {
  const ReprintNoticeCard(
      {super.key, this.padding = const EdgeInsets.only(top: 14)});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oldUrl = ref.watch(relayLinkNoticeProvider);
    if (oldUrl == null) return const SizedBox.shrink();
    final c = context.lt;
    final url = ref.watch(appStateProvider).activeQrUrl;

    return Padding(
      padding: padding,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kGold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kGold.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 20, color: c.text),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.s.t(url == null
                        ? 'home.reprint.no_link'
                        : 'home.reprint.title'),
                    style: outfitStyle(14, c.text, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            if (url != null) ...[
              const SizedBox(height: 8),
              Text(
                context.s.t('home.reprint.body'),
                style:
                    TextStyle(fontSize: 13, color: c.textSecondary, height: 1.4),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (url != null)
                  TextButton(
                    onPressed: () => showFullscreenQr(context, url),
                    child: Text(context.s.t('home.reprint.show_qr')),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => ref
                      .read(appStateProvider.notifier)
                      .dismissRelayLinkNotice(),
                  child: Text(context.s.t('home.reprint.dismiss')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
