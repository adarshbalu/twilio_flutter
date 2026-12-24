import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

abstract class NetworkRepository {
  TwilioResponse handleRequest(
      {required http.Response response, required RequestType requestType}) {
    final jsonData = _tryDecodeJson(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return TwilioResponse.fromJson(
          metadata: jsonData, responseCode: response.statusCode);
    } else {
      return TwilioResponse.fromJson(
          metadata: jsonData,
          responseCode: response.statusCode,
          errorData: jsonData != null
              ? ErrorData.fromJson(jsonData)
              : ErrorData(
                  response.statusCode,
                  response.reasonPhrase ?? 'HTTP ${response.statusCode}',
                  null,
                  response.statusCode));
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
