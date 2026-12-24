import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/studio/repositories/twilio_studio_repository.dart';

/// Client for Twilio Studio v2 (`https://studio.twilio.com/v2/Flows/{FlowSid}/Executions`).
class TwilioStudio {
  late final Map<String, String> _headers;
  late final TwilioStudioRepository _repo;

  /// Creates a [TwilioStudio] client with [accountSid] and [authToken].
  TwilioStudio({required String accountSid, required String authToken}) {
    registerServices();
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _repo = locator.get<TwilioStudioRepository>(
        instanceName: "TwilioStudioRepositoryImpl");
  }

  /// Triggers a Studio Flow execution for [flowSid].
  Future<TwilioResponse> triggerExecution({
    required String flowSid,
    required String to,
    required String from,
    Map<String, dynamic>? parameters,
  }) async {
    try {
      return await _repo.triggerExecution(
        headers: _headers,
        flowSid: flowSid,
        to: to,
        from: from,
        parameters: parameters,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to trigger Studio execution', thrownException: e);
    }
  }

  /// Lists executions for [flowSid].
  Future<TwilioResponse> listExecutions(String flowSid,
      {String? pageSize}) async {
    try {
      return await _repo.listExecutions(
          headers: _headers, flowSid: flowSid, pageSize: pageSize);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list Studio executions', thrownException: e);
    }
  }

  /// Fetches a single Studio execution by [executionSid].
  Future<TwilioResponse> getExecution({
    required String flowSid,
    required String executionSid,
  }) async {
    try {
      return await _repo.getExecution(
          headers: _headers, flowSid: flowSid, executionSid: executionSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch Studio execution', thrownException: e);
    }
  }

  /// Stops an active Studio execution by setting its status to `'ended'`.
  Future<TwilioResponse> stopExecution({
    required String flowSid,
    required String executionSid,
  }) async {
    try {
      return await _repo.stopExecution(
          headers: _headers, flowSid: flowSid, executionSid: executionSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to stop Studio execution', thrownException: e);
    }
  }
}
