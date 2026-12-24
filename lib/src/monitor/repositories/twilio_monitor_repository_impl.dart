import 'package:twilio_flutter/src/monitor/repositories/twilio_monitor_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioMonitorRepositoryImpl extends TwilioMonitorRepository {
  @override
  Future<TwilioResponse> listAlerts({
    required Map<String, String> headers,
    String? logLevel,
    String? startDate,
    String? endDate,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateMonitorAlertsUrl(
          logLevel: logLevel,
          startDate: startDate,
          endDate: endDate,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getAlert({
    required Map<String, String> headers,
    required String alertSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificMonitorAlertUrl(alertSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> listEvents({
    required Map<String, String> headers,
    String? actorSid,
    String? eventType,
    String? resourceSid,
    String? sourceIpAddress,
    String? startDate,
    String? endDate,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateMonitorEventsUrl(
          actorSid: actorSid,
          eventType: eventType,
          resourceSid: resourceSid,
          sourceIpAddress: sourceIpAddress,
          startDate: startDate,
          endDate: endDate,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getEvent({
    required Map<String, String> headers,
    required String eventSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificMonitorEventUrl(eventSid),
        headers: headers,
        requestType: RequestType.GET,
      );
}
