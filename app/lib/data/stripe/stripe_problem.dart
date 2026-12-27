import 'dart:async';

import '../relay/relay_client.dart';
import 'stripe_client.dart';
import 'stripe_connector.dart';

/// Why something at Stripe did not work, as far as the artist can do anything
/// about it. What the error itself says never reaches a screen.
enum StripeProblem {
  /// Stripe does not accept the key: deleted, expired or mistyped.
  dead,

  /// The key is accepted, but lacks a permission.
  noPermission,

  /// Stripe or live.tips could not be reached.
  offline,

  /// Everything else. It passes, or nobody here can change it.
  busy;

  /// Trying again does not help, a new key does.
  bool get needsNewKey => this == dead || this == noPermission;
}

StripeProblem stripeProblemOf(Object error) => switch (error) {
      StripeApiException(isAuthError: true) ||
      StripeConnectException(failure: StripeConnectFailure.invalid) =>
        StripeProblem.dead,
      StripeApiException(isPermissionError: true) ||
      StripeConnectException(failure: StripeConnectFailure.permissions) =>
        StripeProblem.noPermission,
      StripeNetworkException() ||
      RelayNetworkException() ||
      TimeoutException() ||
      StripeConnectException(failure: StripeConnectFailure.offline) =>
        StripeProblem.offline,
      _ => StripeProblem.busy,
    };
