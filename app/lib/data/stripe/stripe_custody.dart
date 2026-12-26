import 'package:cloud_functions/cloud_functions.dart';

import '../relay/relay_client.dart';
import 'stripe_client.dart';

/// Calls one of the server's Stripe callables and speaks the app's own error
/// language on the way back, so a screen handles its refusal like one from
/// Stripe.
Future<Map<String, dynamic>> callStripeCustody(
  CallableInvoker invoke,
  String name,
  Map<String, dynamic> args,
) async {
  try {
    return await invoke(name, args);
  } on FirebaseFunctionsException catch (e) {
    throw switch (e.code) {
      'unavailable' ||
      'deadline-exceeded' =>
        StripeNetworkException(e.message ?? 'Stripe is unreachable.'),
      _ => StripeApiException(
          statusCode: e.code == 'resource-exhausted' ? 429 : 400,
          message: e.message ?? e.code,
          code: e.code,
        ),
    };
  } on StripeNetworkException {
    rethrow;
  } catch (_) {
    // callCallable lets anything that kept the call from landing through raw.
    throw const StripeNetworkException('Could not reach live.tips.');
  }
}
