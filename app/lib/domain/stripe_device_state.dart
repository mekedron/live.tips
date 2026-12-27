import 'tip_jar.dart';

/// This device's own notes about a band's Stripe key: small facts that must
/// survive a restart. None of them is a secret.
class StripeDeviceState {
  const StripeDeviceState({
    this.unfitFor,
    this.unfitTold,
    this.reservedId,
    this.reservedOver,
    this.pendingJar,
    this.leavingLinks = const [],
    this.leavingName,
    this.oldKeyHint,
    this.connected = false,
    this.staleEndpoints = const [],
    this.leftWebhook,
    this.caughtUpToMs,
    this.sawWebhook = false,
  });

  /// The tip link (`plink_…`) the key on this device cannot see. While it is
  /// the band's tip link the app does not use the key.
  final String? unfitFor;

  /// The tip link the artist was already told about on Home, which happens
  /// once.
  final String? unfitTold;

  /// The connection id of a connect that is under way or was interrupted.
  final String? reservedId;

  /// The connection that connect was going to replace.
  final String? reservedOver;

  /// The tip link made for that connect, when it needed a new one.
  final TipJar? pendingJar;

  /// The links of the Stripe account that connect leaves for another one: the
  /// tip link, then those of the songs. Empty when the account stays.
  final List<String> leavingLinks;

  /// The name on the tip page those links belong to.
  final String? leavingName;

  /// `rk_live_…wxyz` of the key the band used before that connect.
  final String? oldKeyHint;

  /// The server took that connect and this device has its key. What is left is
  /// the account's database, which has not confirmed everything yet.
  final bool connected;

  /// Webhook endpoints of ours that still have to be deleted at Stripe.
  final List<String> staleEndpoints;

  /// The address of the webhook the band had when this device began to leave
  /// it. When that broke off after the server let go of the connection, nobody
  /// else knows it any more.
  final String? leftWebhook;

  /// Everything paid before this moment has been handed to the server.
  final int? caughtUpToMs;

  /// This device has known a webhook of the band. When the band has none any
  /// more, somebody disconnected it on purpose, and it is not made again.
  final bool sawWebhook;

  static const _unset = Object();

  StripeDeviceState copyWith({
    Object? unfitFor = _unset,
    Object? unfitTold = _unset,
    Object? reservedId = _unset,
    Object? reservedOver = _unset,
    Object? pendingJar = _unset,
    List<String>? leavingLinks,
    Object? leavingName = _unset,
    Object? oldKeyHint = _unset,
    bool? connected,
    List<String>? staleEndpoints,
    Object? leftWebhook = _unset,
    Object? caughtUpToMs = _unset,
    bool? sawWebhook,
  }) =>
      StripeDeviceState(
        unfitFor: unfitFor == _unset ? this.unfitFor : unfitFor as String?,
        unfitTold: unfitTold == _unset ? this.unfitTold : unfitTold as String?,
        reservedId:
            reservedId == _unset ? this.reservedId : reservedId as String?,
        reservedOver: reservedOver == _unset
            ? this.reservedOver
            : reservedOver as String?,
        pendingJar:
            pendingJar == _unset ? this.pendingJar : pendingJar as TipJar?,
        leavingLinks: leavingLinks ?? this.leavingLinks,
        leavingName:
            leavingName == _unset ? this.leavingName : leavingName as String?,
        oldKeyHint:
            oldKeyHint == _unset ? this.oldKeyHint : oldKeyHint as String?,
        connected: connected ?? this.connected,
        staleEndpoints: staleEndpoints ?? this.staleEndpoints,
        leftWebhook:
            leftWebhook == _unset ? this.leftWebhook : leftWebhook as String?,
        caughtUpToMs:
            caughtUpToMs == _unset ? this.caughtUpToMs : caughtUpToMs as int?,
        sawWebhook: sawWebhook ?? this.sawWebhook,
      );

  factory StripeDeviceState.fromJson(Map<String, dynamic> json) =>
      StripeDeviceState(
        unfitFor: json['unfitFor'] as String?,
        unfitTold: json['unfitTold'] as String?,
        reservedId: json['reservedId'] as String?,
        reservedOver: json['reservedOver'] as String?,
        pendingJar: json['pendingJar'] is Map
            ? TipJar.fromJson(
                Map<String, dynamic>.from(json['pendingJar'] as Map))
            : null,
        leavingLinks: [
          for (final id in json['leavingLinks'] as List? ?? const [])
            if (id is String) id,
        ],
        leavingName: json['leavingName'] as String?,
        oldKeyHint: json['oldKeyHint'] as String?,
        connected: json['connected'] == true,
        staleEndpoints: [
          for (final id in json['staleEndpoints'] as List? ?? const [])
            if (id is String) id,
        ],
        leftWebhook: json['leftWebhook'] as String?,
        caughtUpToMs: (json['caughtUpToMs'] as num?)?.toInt(),
        sawWebhook: json['sawWebhook'] == true,
      );

  Map<String, dynamic> toJson() => {
        'unfitFor': ?unfitFor,
        'unfitTold': ?unfitTold,
        'reservedId': ?reservedId,
        'reservedOver': ?reservedOver,
        'pendingJar': ?pendingJar?.toJson(),
        if (leavingLinks.isNotEmpty) 'leavingLinks': leavingLinks,
        'leavingName': ?leavingName,
        'oldKeyHint': ?oldKeyHint,
        if (connected) 'connected': true,
        if (staleEndpoints.isNotEmpty) 'staleEndpoints': staleEndpoints,
        'leftWebhook': ?leftWebhook,
        'caughtUpToMs': ?caughtUpToMs,
        if (sawWebhook) 'sawWebhook': true,
      };
}
