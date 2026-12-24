import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/http_call_guard.dart';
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
  }) {
    return guardHttpCall(
      () => _repo.triggerExecution(
        headers: _headers,
        flowSid: flowSid,
        to: to,
        from: from,
        parameters: parameters,
      ),
      'Failed to trigger Studio execution',
    );
  }

  /// Lists executions for [flowSid].
  Future<TwilioResponse> listExecutions(String flowSid, {String? pageSize}) {
    return guardHttpCall(
      () => _repo.listExecutions(
          headers: _headers, flowSid: flowSid, pageSize: pageSize),
      'Failed to list Studio executions',
    );
  }

  /// Fetches a single Studio execution by [executionSid].
  Future<TwilioResponse> getExecution({
    required String flowSid,
    required String executionSid,
  }) {
    return guardHttpCall(
      () => _repo.getExecution(
          headers: _headers, flowSid: flowSid, executionSid: executionSid),
      'Failed to fetch Studio execution',
    );
  }

  /// Stops an active Studio execution by setting its status to `'ended'`.
  Future<TwilioResponse> stopExecution({
    required String flowSid,
    required String executionSid,
  }) {
    return guardHttpCall(
      () => _repo.stopExecution(
          headers: _headers, flowSid: flowSid, executionSid: executionSid),
      'Failed to stop Studio execution',
    );
  }
}
