import 'package:flutter/foundation.dart';

/// Whom an entry concerns. An entry that names several concerns only an artist
/// to whom all of them apply.
enum NewsAudience {
  /// The open profile takes card tips through Stripe.
  stripe,

  /// The open profile belongs to an account, a guest account included.
  account,

  /// The server holds the Stripe key of the open profile. That is over: an
  /// entry for these artists stays in the list of those who have read it, and
  /// the card on Home speaks to an artist who has not moved.
  stripeOnServer,
}

/// The screen an important entry's button opens.
enum NewsAction { songRequests, stripeKeyMove }

/// One entry of "What's new". The list lives in assets/news.json and reaches
/// the app as a const (news_entries.g.dart), so reading news needs no network.
@immutable
class NewsEntry {
  const NewsEntry({
    required this.id,
    required this.date,
    this.important = false,
    this.audience = const {},
    this.action,
    this.withKeyMove = false,
    required this.text,
  });

  /// What the device remembers the entry by. Never changes once released.
  final String id;

  /// The day the change was released, as `2026-08-06`.
  final String date;

  /// Stays visible as unread until the artist has opened its own page.
  final bool important;

  final Set<NewsAudience> audience;

  /// Only an important entry has a page to put a button on.
  final NewsAction? action;

  /// Out only while artists are asked to move their Stripe key
  /// (kStripeKeyMoveLastDay).
  final bool withKeyMove;

  final Map<String, NewsText> text;

  NewsText textIn(String languageCode) => text[languageCode] ?? text['en']!;
}

/// An entry in one language. `{settings.requests.row_title}` in it stands for
/// the name the app shows for that row or button (see resolveNewsNames).
@immutable
class NewsText {
  const NewsText({
    required this.title,
    this.summary,
    this.button,
    required this.body,
  });

  final String title;

  /// What an important entry says in the dialog and in the list.
  final String? summary;

  final String? button;

  /// The full text, one string per paragraph.
  final List<String> body;
}

final _name = RegExp(r'\{([\w.-]+)\}');

/// Puts the app's own names into a news [text]: a row whose translation
/// changes later is still called what the artist sees.
String resolveNewsNames(String text, String Function(String key) nameOf) =>
    text.replaceAllMapped(_name, (m) => nameOf(m[1]!));

/// How far the artist got with an entry on this device.
enum NewsMark {
  /// Older than the artist's time here: never news to them.
  skipped,

  /// The dialog showed it, but its page was not opened. Only important entries
  /// stop here.
  shown,

  read,
}
