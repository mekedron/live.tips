import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The last day artists had to move their Stripe keys off the server, the same
/// for everyone: `--dart-define=STRIPE_KEY_MOVE_ENDS=2027-01-31`. An artist who
/// has not moved reads it on the card that asks for a new key.
const _kStripeKeyMoveEnds = String.fromEnvironment('STRIPE_KEY_MOVE_ENDS');

final stripeMoveEndsProvider =
    Provider<DateTime?>((ref) => DateTime.tryParse(_kStripeKeyMoveEnds));

/// Whether that last day is over.
bool stripeMoveOver(DateTime? ends, [DateTime? now]) =>
    ends != null &&
    !(now ?? DateTime.now())
        .isBefore(DateTime(ends.year, ends.month, ends.day + 1));
