/// How a band of an account is connected to Stripe, as every signed-in device
/// may know it. The server is the only writer of this record on the band doc.
///
/// Two kinds exist:
///  - [onDevices]: the key lives on the artist's devices only. The server has
///    the webhook's signing secret and stores the tips Stripe reports.
///  - otherwise the artist connected in an earlier version, which gave the key
///    to the server, and has not moved. Nobody can use that key any more, and
///    the artist creates a new one. A webhook such a band has goes on
///    reporting tips. The record does not say whether there is one.
class StripeConnection {
  const StripeConnection({
    required this.livemode,
    required this.keyHint,
    this.connectedAtMs,
    this.custody,
    this.connectionId,
    this.endpointId,
    this.verifiedAtMs,
  });

  final bool livemode;

  /// `rk_live_…wxyz`: the key the connection was made with.
  final String keyHint;
  final int? connectedAtMs;

  /// `device`, or absent for a band that has not moved.
  final String? custody;
  final String? connectionId;

  /// The webhook endpoint on the artist's Stripe account.
  final String? endpointId;

  /// When Stripe first reached us through this connection. Null until then.
  final int? verifiedAtMs;

  static const kDeviceCustody = 'device';

  /// The band has moved: its key is on the artist's devices.
  bool get onDevices => custody == kDeviceCustody;

  bool get verified => verifiedAtMs != null;

  static StripeConnection fromJson(Map<String, dynamic> json) =>
      StripeConnection(
        // The hint names the mode too: a record without the field must not
        // cost the band its connection, and never its mode.
        livemode: json['livemode'] as bool? ??
            stripeKeyIsLive(json['keyHint'] as String? ?? ''),
        keyHint: json['keyHint'] as String? ?? '',
        connectedAtMs: (json['connectedAtMs'] as num?)?.toInt(),
        custody: json['custody'] as String?,
        connectionId: json['connectionId'] as String?,
        endpointId: json['endpointId'] as String?,
        verifiedAtMs: (json['verifiedAtMs'] as num?)?.toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is StripeConnection &&
      other.livemode == livemode &&
      other.keyHint == keyHint &&
      other.connectedAtMs == connectedAtMs &&
      other.custody == custody &&
      other.connectionId == connectionId &&
      other.endpointId == endpointId &&
      other.verifiedAtMs == verifiedAtMs;

  @override
  int get hashCode => Object.hash(livemode, keyHint, connectedAtMs, custody,
      connectionId, endpointId, verifiedAtMs);
}

/// The last four characters of a key or of a key hint: all of a key the app
/// ever shows, and all it writes down about one.
String stripeKeyTail(String keyOrHint) =>
    keyOrHint.length <= 4 ? '' : keyOrHint.substring(keyOrHint.length - 4);

/// `rk_live_…wxyz`, exactly the shape the server accepts.
String stripeKeyHint(String key) =>
    '${key.substring(0, 8)}…${stripeKeyTail(key)}';

/// Test or live, read off the key itself.
bool stripeKeyIsLive(String key) => !key.contains('_test_');
