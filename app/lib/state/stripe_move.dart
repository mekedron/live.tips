import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The last day to move a Stripe key off the server, as `YYYY-MM-DD` and the
/// same for everyone. An artist who has not moved reads it on the card that
/// asks for a new key. Empty means that no day is named, and that the news and
/// the public change log do not tell of the move.
///
/// The website build reads this line too (`key_move_ends` in
/// scripts/site_common.py). On the day it is set, the date of the news entry
/// with `withKeyMove` in assets/news.json becomes that day.
const kStripeKeyMoveLastDay = '2027-01-14';

/// To look at it without editing: `--dart-define=STRIPE_KEY_MOVE_ENDS=2027-01-31`,
/// and an environment variable of that name for the website build.
const _kStripeKeyMoveEnds = String.fromEnvironment('STRIPE_KEY_MOVE_ENDS',
    defaultValue: kStripeKeyMoveLastDay);

final stripeMoveEndsProvider =
    Provider<DateTime?>((ref) => DateTime.tryParse(_kStripeKeyMoveEnds));

/// Whether that last day is over.
bool stripeMoveOver(DateTime? ends, [DateTime? now]) =>
    ends != null &&
    !(now ?? DateTime.now())
        .isBefore(DateTime(ends.year, ends.month, ends.day + 1));
