import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The switch for the move of Stripe keys off the server, and its end date in
/// one: `--dart-define=STRIPE_KEY_MOVE_ENDS=2027-01-31`. Without it nobody is
/// asked to move. The date is the last day, and the same for everyone.
const _kStripeKeyMoveEnds = String.fromEnvironment('STRIPE_KEY_MOVE_ENDS');

final stripeMoveEndsProvider =
    Provider<DateTime?>((ref) => DateTime.tryParse(_kStripeKeyMoveEnds));

/// Whether that last day is over.
bool stripeMoveOver(DateTime? ends, [DateTime? now]) =>
    ends != null &&
    !(now ?? DateTime.now())
        .isBefore(DateTime(ends.year, ends.month, ends.day + 1));
