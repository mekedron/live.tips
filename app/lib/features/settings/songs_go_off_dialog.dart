import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// What another currency does to the song requests. The prices are plain
/// numbers, so nobody but the artist can say what they should be in it.
/// The names of the place are those the artist finds there. [from] is null when
/// nobody knows what currency the prices are in.
String songsGoOffText(AppLocalizations s, String? from) =>
    s.t(
        from == null
            ? 'settings.account_details.songs_go_off_unknown'
            : 'settings.account_details.songs_go_off', {
      'old': ?from?.toUpperCase(),
      'settings': s.t('settings.main.title'),
      'requests': s.t('settings.requests.row_title'),
    });

/// Asks before a change of the currency that replaces no Stripe link the
/// artist would be asked about anyway.
Future<bool> confirmSongsGoOff(
        BuildContext context, String? from) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: SingleChildScrollView(
            child: Text(songsGoOffText(context.s, from))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.s.t('settings.account_details.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
                context.s.t('settings.account_details.songs_go_off_confirm')),
          ),
        ],
      ),
    ) ??
    false;
