/// A cloud band's Stripe key as a device is allowed to know it: that there is
/// one, whether it is live, and what it looks like at both ends. The key
/// itself is sealed on the server (functions `stripe-custody.ts`), which is
/// also the only writer of this record on the band doc.
class StripeConnection {
  const StripeConnection({required this.livemode, required this.keyHint});

  final bool livemode;

  /// `rk_live_…wxyz`.
  final String keyHint;

  static StripeConnection fromJson(Map<String, dynamic> json) =>
      StripeConnection(
        livemode: json['livemode'] as bool,
        keyHint: json['keyHint'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      other is StripeConnection &&
      other.livemode == livemode &&
      other.keyHint == keyHint;

  @override
  int get hashCode => Object.hash(livemode, keyHint);
}
