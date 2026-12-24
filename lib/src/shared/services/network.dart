import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';

import '../dto/error_data.dart';
import '../utils/log_helper.dart';

class NetworkHelper {
  static final logger = LogHelper(className: 'NetworkHelper');
  static final http.Client _defaultClient = http.Client();
  static const Duration _requestTimeout = Duration(seconds: 30);

  static http.Client _resolveClient(http.Client? override) =>
      override ??
      (Zone.current[#twilioHttpClient] as http.Client?) ??
      (locator.isRegistered<http.Client>(instanceName: "http.client")
          ? locator.get<http.Client>(instanceName: "http.client")
          : _defaultClient);

  static Future<http.Response> handleNetworkRequest({
    required String url,
    required Map<String, String> headers,
    Object? body,
    required RequestType requestType,
    http.Client? client,
  }) {
    if (requestType == RequestType.GET) {
      return getRequest(url, headers, client: client);
    } else if (requestType == RequestType.POST) {
      if (body != null) {
        return createRequest(url, headers, body, client: client);
      }
    } else if (requestType == RequestType.DELETE) {
      return deleteRequest(url, headers, client: client);
    }
    throw HttpCallException(
        message: 'Invalid request', errorData: ErrorData.getGenericErrorData());
  }

  static Future<http.Response> getRequest(
      String url, Map<String, String> headers,
      {http.Client? client}) async {
    try {
      final http.Response response = await _resolveClient(client)
          .get(Uri.parse(url), headers: headers)
          .timeout(_requestTimeout);
      return response;
    } on Exception catch (e) {
      throw HttpCallException(
          message: '(Twilio API) Error in GET request',
          errorData: ErrorData.generateFromException(e));
    }
  }

  static Future<http.Response> createRequest(
      String url, Map<String, String> headers, Object body,
      {http.Client? client}) async {
    try {
      final http.Response response = await _resolveClient(client)
          .post(Uri.parse(url), headers: headers, body: body)
          .timeout(_requestTimeout);
      return response;
    } on Exception catch (e) {
      throw HttpCallException(
          message: e.toString(), errorData: ErrorData.generateFromException(e));
    }
  }

  static Future<http.Response> deleteRequest(
      String url, Map<String, String> headers,
      {http.Client? client}) async {
    try {
      final http.Response response = await _resolveClient(client)
          .delete(Uri.parse(url), headers: headers)
          .timeout(_requestTimeout);
      return response;
    } on Exception catch (e) {
      throw HttpCallException(
          message: '(Twilio API) Error in DELETE request',
          errorData: ErrorData.generateFromException(e));
    }
  }
}
