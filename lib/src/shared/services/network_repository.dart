import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

abstract class NetworkRepository {
  static final LogHelper _logger = LogHelper(className: 'NetworkRepository');
  Future<TwilioResponse> sendRequest({
    required String url,
    required Map<String, String> headers,
    required RequestType requestType,
    Object? body,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: url,
      headers: headers,
      body: body,
      requestType: requestType,
    );
    return handleRequest(response: response, requestType: requestType);
  }

  TwilioResponse handleRequest(
      {required http.Response response, required RequestType requestType}) {
    final jsonData = _tryDecodeJson(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return TwilioResponse.fromJson(
          metadata: jsonData, responseCode: response.statusCode);
    } else {
      final errorData = jsonData != null
          ? ErrorData.fromJson(jsonData)
          : ErrorData(
              response.statusCode,
              response.reasonPhrase ?? 'HTTP ${response.statusCode}',
              null,
              response.statusCode);
      _logger.warning(
          'Twilio API error HTTP ${response.statusCode} (code: ${errorData.code})');
      return TwilioResponse.fromJson(
          metadata: jsonData,
          responseCode: response.statusCode,
          errorData: errorData);
    }
  }

  Map<String, dynamic>? _tryDecodeJson(String body) {
    if (body.isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}
