import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/studio/repositories/twilio_studio_repository.dart';

class TwilioStudioRepositoryImpl extends TwilioStudioRepository {
  @override
  Future<TwilioResponse> triggerExecution({
    required Map<String, String> headers,
    required String flowSid,
    required String to,
    required String from,
    Map<String, dynamic>? parameters,
  }) async {
    final body = <String, String>{'To': to, 'From': from};
    if (parameters != null && parameters.isNotEmpty) {
      body['Parameters'] = jsonEncode(parameters);
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateStudioExecutionsUrl(flowSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listExecutions({
    required Map<String, String> headers,
    required String flowSid,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url:
          RequestUtils.generateStudioExecutionsUrl(flowSid, pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getExecution({
    required Map<String, String> headers,
    required String flowSid,
    required String executionSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificStudioExecutionUrl(
          flowSid, executionSid),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> stopExecution({
    required Map<String, String> headers,
    required String flowSid,
    required String executionSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificStudioExecutionUrl(
          flowSid, executionSid),
      headers: headers,
      body: {'Status': 'ended'},
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }
}
