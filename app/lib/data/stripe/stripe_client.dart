import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/stripe_connection.dart';

/// Error returned by the Stripe API. What an artist reads about it is decided
/// by `stripeProblemOf`.
class StripeApiException implements Exception {
  const StripeApiException({
    required this.statusCode,
    required this.message,
    this.code,
    this.type,
    this.param,
    this.resource,
  });

  /// An error as Stripe worded it, minus the wordings nobody may see: about a
  /// refused key Stripe names the account and the end of the key.
  factory StripeApiException.fromStripe({
    required int statusCode,
    required String message,
    String? code,
    String? type,
    String? param,
    String? resource,
  }) {
    final error = StripeApiException(
      statusCode: statusCode,
      message: message,
      code: code,
      type: type,
      param: param,
      resource: resource,
    );
    final telling = error.isAuthError ||
        error.isPermissionError ||
        _namesKeyOrAccount.hasMatch(message);
    if (!telling) return error;
    return StripeApiException(
      statusCode: statusCode,
      message: 'Stripe refused this request.',
      code: code,
      type: type,
      param: param,
      resource: resource,
    );
  }

  static final _namesKeyOrAccount = RegExp(r'\b(rk|sk|pk|whsec|acct)_');

  final int statusCode;
  final String message;
  final String? code;
  final String? type;
  final String? param;

  /// What the request was about: the first part of its path, `webhook_endpoints`.
  final String? resource;

  bool get isAuthError => statusCode == 401;

  /// The key lacks a permission. Told by Stripe's code; an answer without one
  /// is only trusted to mean this when its status is 403.
  bool get isPermissionError =>
      code == 'more_permissions_required' ||
      (statusCode == 403 && code == null);
  bool get isNotFound => statusCode == 404;
  bool get isRateLimited => statusCode == 429;

  @override
  String toString() => 'StripeApiException($statusCode, $code): $message';
}

/// Thrown when the network itself failed (offline, timeout, DNS…).
class StripeNetworkException implements Exception {
  const StripeNetworkException(this.message);
  final String message;

  @override
  String toString() => 'StripeNetworkException: $message';
}

/// Minimal Stripe REST client.
///
/// The artist's restricted key talks directly to api.stripe.com from the
/// device, and is sent nowhere else. The exception is a band whose key the
/// server still holds: [ProxyStripeRequests] serves it until the artist moves.
class StripeClient {
  StripeClient(this._apiKey, {http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  /// Pinned so response shapes stay stable regardless of the account's
  /// default API version.
  static const apiVersion = '2024-06-20';

  final String _apiKey;
  final http.Client _http;

  /// The mode of everything this key can see or make.
  bool get livemode => stripeKeyIsLive(_apiKey);

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $_apiKey',
        'Stripe-Version': apiVersion,
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) =>
      Uri.https('api.stripe.com', '/v1/$path', query);

  /// Reads. After [patience] the request is cancelled: Chrome lets an equal one
  /// wait for it otherwise. Only here, since a change must not be cut off.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    Duration patience = const Duration(seconds: 20),
  }) async {
    final givenUp = Completer<void>();
    final request = http.AbortableRequest('GET', _uri(path, query),
        abortTrigger: givenUp.future)
      ..headers.addAll(_headers);
    try {
      return await _send(
          path,
          () async => http.Response.fromStream(await _http.send(request)),
          patience);
    } finally {
      givenUp.complete();
    }
  }

  Future<Map<String, dynamic>> post(String path, Map<String, String> body) =>
      _send(path, () => _http.post(_uri(path), headers: _headers, body: body),
          const Duration(seconds: 30));

  Future<Map<String, dynamic>> delete(String path) =>
      _send(path, () => _http.delete(_uri(path), headers: _headers),
          const Duration(seconds: 30));

  static const _unreachable = 'Could not reach Stripe.';

  Future<Map<String, dynamic>> _send(String path,
      Future<http.Response> Function() request, Duration timeout) async {
    try {
      return _decode(path, await request().timeout(timeout));
    } on StripeApiException {
      rethrow;
    } on TimeoutException {
      throw const StripeNetworkException('Request to Stripe timed out.');
    } on http.ClientException catch (e) {
      throw StripeNetworkException(
          e.message.contains(_apiKey) ? _unreachable : e.message);
    } catch (_) {
      // Whatever it is, it may quote the header with the key.
      throw const StripeNetworkException(_unreachable);
    }
  }

  Map<String, dynamic> _decode(String path, http.Response response) {
    Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      json = null;
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (json is Map<String, dynamic>) return json;
      throw StripeApiException(
        statusCode: response.statusCode,
        message: 'Unexpected response from Stripe.',
      );
    }
    final error = json is Map<String, dynamic>
        ? (json['error'] as Map<String, dynamic>? ?? const {})
        : const <String, dynamic>{};
    throw StripeApiException.fromStripe(
      resource: path.split('/').first,
      statusCode: response.statusCode,
      message: error['message'] as String? ??
          'Stripe returned HTTP ${response.statusCode}.',
      code: error['code'] as String?,
      type: error['type'] as String?,
      param: error['param'] as String?,
    );
  }

  void close() => _http.close();
}
