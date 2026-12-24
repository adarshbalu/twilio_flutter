import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/content/repositories/twilio_content_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioContentRepositoryImpl extends TwilioContentRepository {
  final logger = LogHelper(className: 'TwilioContentRepositoryImpl');

  @override
  Future<TwilioResponse> createContent({
    required Map<String, String> jsonHeaders,
    required String friendlyName,
    required String language,
    required Map<String, dynamic> types,
    Map<String, dynamic>? variables,
  }) async {
    final payload = <String, dynamic>{
      'friendly_name': friendlyName,
      'language': language,
      'types': types,
    };
    if (variables != null && variables.isNotEmpty) {
      payload['variables'] = variables;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateContentUrl(),
      headers: jsonHeaders,
      body: jsonEncode(payload),
      requestType: RequestType.POST,
    );
    logger.info("Content template created");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listContent({
    required Map<String, String> headers,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateContentUrl(pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    logger.info("Listed content templates");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getContent({
    required Map<String, String> headers,
    required String contentSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificContentUrl(contentSid),
      headers: headers,
      requestType: RequestType.GET,
    );
    logger.info("Fetched content [$contentSid]");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> deleteContent({
    required Map<String, String> headers,
    required String contentSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificContentUrl(contentSid),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    logger.info("Deleted content [$contentSid]");
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }
}
