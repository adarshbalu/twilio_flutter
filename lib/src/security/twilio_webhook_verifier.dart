import 'dart:convert';

import 'package:twilio_flutter/src/security/twilio_crypto.dart';

/// Verifies `X-Twilio-Signature` headers on incoming Twilio webhooks.
class TwilioWebhookVerifier {
  final String authToken;

  /// Creates a [TwilioWebhookVerifier] with your Twilio [authToken].
  TwilioWebhookVerifier({required this.authToken});

  /// Computes the expected base64-encoded HMAC-SHA1 signature for [url] and
  /// sorted POST [params].
  String computeSignature(String url, Map<String, String> params) {
    final buffer = StringBuffer(url);
    final sortedKeys = params.keys.toList()..sort();
    for (final key in sortedKeys) {
      buffer.write(key);
      buffer.write(params[key] ?? '');
    }
    final mac = TwilioCrypto.hmacSha1(
      utf8.encode(authToken),
      utf8.encode(buffer.toString()),
    );
    return base64.encode(mac);
  }

  /// Returns `true` when [expectedSignature] matches the computed signature
  /// for [url] and [params] using a constant-time comparison.
  bool validateRequest({
    required String url,
    required Map<String, String> params,
    required String expectedSignature,
  }) {
    final computed = computeSignature(url, params);
    return TwilioCrypto.constantTimeEquals(computed, expectedSignature);
  }
}
