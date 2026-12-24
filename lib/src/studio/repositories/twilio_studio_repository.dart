import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioStudioRepository extends NetworkRepository {
  Future<TwilioResponse> triggerExecution({
    required Map<String, String> headers,
    required String flowSid,
    required String to,
    required String from,
    Map<String, dynamic>? parameters,
  });

  Future<TwilioResponse> listExecutions({
    required Map<String, String> headers,
    required String flowSid,
    String? pageSize,
  });

  Future<TwilioResponse> getExecution({
    required Map<String, String> headers,
    required String flowSid,
    required String executionSid,
  });

  Future<TwilioResponse> stopExecution({
    required Map<String, String> headers,
    required String flowSid,
    required String executionSid,
  });
}
