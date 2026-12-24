import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/dto/twilio_messaging_service_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

import '../../shared/dto/twilio_creds.dart';
import 'twilio_sms_repository.dart';

class TwilioSMSRepositoryImpl extends TwilioSmsRepository {
  final logger = LogHelper(className: 'TwilioSMSRepositoryImpl');

  @override
  Future<TwilioResponse> sendSMS(
      {required String toNumber,
      required String messageBody,
      required TwilioCreds twilioCreds,
      String? fromNumber}) async {
    final headers = twilioCreds.headers;
    final body = {
      'From': fromNumber ?? twilioCreds.twilioNumber,
      'To': toNumber,
      'Body': messageBody
    };
    final String url =
        RequestUtils.generateMessagesUrl(twilioCreds.effectiveAccountSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, body: body, requestType: RequestType.POST);
    logger.info("SMS Sent");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> getSmsList(
      {required String pageSize, required TwilioCreds twilioCreds}) async {
    final String url = RequestUtils.generateSmsListUrl(
        twilioCreds.effectiveAccountSid, pageSize);
    final headers = twilioCreds.headers;
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, requestType: RequestType.GET);
    logger.info("Received SMS List Successfully");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getSmsData(
      {required String messageSID, required TwilioCreds twilioCreds}) async {
    String url = RequestUtils.generateSpecificSmsUrl(
        twilioCreds.effectiveAccountSid, messageSID);
    final headers = twilioCreds.headers;
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, requestType: RequestType.GET);
    logger.info("Received SMS Details Successfully");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> sendScheduledSms(
      {required String toNumber,
      required String messageBody,
      required TwilioMessagingServiceCreds twilioCreds,
      required String sendAt,
      String? fromNumber}) async {
    final headers = twilioCreds.headers;
    final body = {
      'To': toNumber,
      'Body': messageBody,
      'ScheduleType': 'fixed',
      'MessagingServiceSid': twilioCreds.messagingServiceSid,
      'SendAt': sendAt
    };
    if (fromNumber != null) {
      body['From'] = fromNumber;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: twilioCreds.url,
        headers: headers,
        body: body,
        requestType: RequestType.POST);
    logger.info("SMS Scheduled at [$sendAt]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> cancelScheduledSms(
      {required String messageSid,
      required TwilioMessagingServiceCreds twilioCreds}) async {
    final String url = RequestUtils.generateSpecificSmsUrl(
        twilioCreds.effectiveAccountSid, messageSid);
    final headers = twilioCreds.headers;
    final body = {'Status': 'canceled'};
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, body: body, requestType: RequestType.POST);
    logger.info("Cancelled SMS [$messageSid] Successfully");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> sendSms(
      {required String toNumber,
      required String messageBody,
      required TwilioMessagingServiceCreds twilioCreds,
      String? fromNumber}) async {
    final headers = twilioCreds.headers;
    final body = {
      'To': toNumber,
      'Body': messageBody,
      'MessagingServiceSid': twilioCreds.messagingServiceSid,
    };
    if (fromNumber != null) {
      body['From'] = fromNumber;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: twilioCreds.url,
        headers: headers,
        body: body,
        requestType: RequestType.POST);
    logger.info("SMS Sent");
    return handleRequest(response: response, requestType: RequestType.POST);
  }
}
