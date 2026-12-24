import 'package:twilio_flutter/src/monitor/repositories/twilio_monitor_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/http_call_guard.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

/// Client for Twilio Monitor v1 (`https://monitor.twilio.com/v1`).
class TwilioMonitor {
  late final Map<String, String> _headers;
  late final TwilioMonitorRepository _repo;

  /// Creates a [TwilioMonitor] client with [accountSid] and [authToken].
  TwilioMonitor({required String accountSid, required String authToken}) {
    registerServices();
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _repo = locator.get<TwilioMonitorRepository>(
        instanceName: "TwilioMonitorRepositoryImpl");
  }

  /// Lists account Alerts filtered by [logLevel], [startDate], or [endDate].
  Future<TwilioResponse> listAlerts({
    String? logLevel,
    String? startDate,
    String? endDate,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listAlerts(
          headers: _headers,
          logLevel: logLevel,
          startDate: startDate,
          endDate: endDate,
          pageSize: pageSize,
        ),
        'Failed to list Monitor alerts',
      );

  /// Fetches a single Alert by [alertSid].
  Future<TwilioResponse> getAlert(String alertSid) => guardHttpCall(
        () => _repo.getAlert(headers: _headers, alertSid: alertSid),
        'Failed to fetch Monitor alert',
      );

  /// Lists audit Events filtered by [actorSid], [eventType], [resourceSid], etc.
  Future<TwilioResponse> listEvents({
    String? actorSid,
    String? eventType,
    String? resourceSid,
    String? sourceIpAddress,
    String? startDate,
    String? endDate,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listEvents(
          headers: _headers,
          actorSid: actorSid,
          eventType: eventType,
          resourceSid: resourceSid,
          sourceIpAddress: sourceIpAddress,
          startDate: startDate,
          endDate: endDate,
          pageSize: pageSize,
        ),
        'Failed to list Monitor events',
      );

  /// Fetches a single audit Event by [eventSid].
  Future<TwilioResponse> getEvent(String eventSid) => guardHttpCall(
        () => _repo.getEvent(headers: _headers, eventSid: eventSid),
        'Failed to fetch Monitor event',
      );
}
