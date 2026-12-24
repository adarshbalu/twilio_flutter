import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioMonitorRepository extends NetworkRepository {
  Future<TwilioResponse> listAlerts({
    required Map<String, String> headers,
    String? logLevel,
    String? startDate,
    String? endDate,
    String? pageSize,
  });

  Future<TwilioResponse> getAlert({
    required Map<String, String> headers,
    required String alertSid,
  });

  Future<TwilioResponse> listEvents({
    required Map<String, String> headers,
    String? actorSid,
    String? eventType,
    String? resourceSid,
    String? sourceIpAddress,
    String? startDate,
    String? endDate,
    String? pageSize,
  });

  Future<TwilioResponse> getEvent({
    required Map<String, String> headers,
    required String eventSid,
  });
}
