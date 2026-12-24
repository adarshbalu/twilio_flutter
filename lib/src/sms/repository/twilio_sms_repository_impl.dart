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

  Map<String, String> _buildSmsBody({
    required String toNumber,
    required String messageBody,
    String? fromNumber,
    String? messagingServiceSid,
    String? sendAt,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  }) {
    final body = <String, String>{
      'To': toNumber,
      'Body': messageBody,
    };
    if (fromNumber != null) {
      body['From'] = fromNumber;
    }
    if (messagingServiceSid != null) {
      body['MessagingServiceSid'] = messagingServiceSid;
    }
    if (sendAt != null) {
      body['ScheduleType'] = 'fixed';
      body['SendAt'] = sendAt;
    }
    if (mediaUrl != null && mediaUrl.isNotEmpty) {
      body['MediaUrl'] = mediaUrl;
    }
    if (statusCallback != null && statusCallback.isNotEmpty) {
      body['StatusCallback'] = statusCallback;
    }
    if (validityPeriod != null) {
      body['ValidityPeriod'] = validityPeriod.toString();
    }
    return body;
  }

  @override
  Future<TwilioResponse> sendSMS({
    required String toNumber,
    required String messageBody,
    required TwilioCreds twilioCreds,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  }) async {
    final headers = twilioCreds.headers;
    final body = _buildSmsBody(
      toNumber: toNumber,
      messageBody: messageBody,
      fromNumber: fromNumber ?? twilioCreds.twilioNumber,
      mediaUrl: mediaUrl,
      statusCallback: statusCallback,
      validityPeriod: validityPeriod,
    );
    final String url =
        RequestUtils.generateMessagesUrl(twilioCreds.effectiveAccountSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, body: body, requestType: RequestType.POST);
    logger.info("SMS Sent");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> getSmsList({
    required String pageSize,
    required TwilioCreds twilioCreds,
    String? to,
    String? from,
    String? dateSent,
    String? pageToken,
  }) async {
    final String url = RequestUtils.generateSmsListUrl(
      twilioCreds.effectiveAccountSid,
      pageSize,
      to: to,
      from: from,
      dateSent: dateSent,
      pageToken: pageToken,
    );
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
  Future<TwilioResponse> deleteSMS(
      {required String messageSid, required TwilioCreds twilioCreds}) async {
    final String url = RequestUtils.generateSpecificSmsUrl(
        twilioCreds.effectiveAccountSid, messageSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url,
        headers: twilioCreds.headers,
        requestType: RequestType.DELETE);
    logger.info("Deleted SMS [$messageSid] Successfully");
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> redactSMS(
      {required String messageSid, required TwilioCreds twilioCreds}) async {
    final String url = RequestUtils.generateSpecificSmsUrl(
        twilioCreds.effectiveAccountSid, messageSid);
    final body = {'Body': ''};
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url,
        headers: twilioCreds.headers,
        body: body,
        requestType: RequestType.POST);
    logger.info("Redacted SMS [$messageSid] Successfully");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listMessageMedia({
    required String messageSid,
    required TwilioCreds twilioCreds,
    String? pageSize,
  }) async {
    final String url = RequestUtils.generateMessageMediaUrl(
        twilioCreds.effectiveAccountSid, messageSid,
        pageSize: pageSize);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: twilioCreds.headers, requestType: RequestType.GET);
    logger.info("Listed media for message [$messageSid]");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getMessageMedia({
    required String messageSid,
    required String mediaSid,
    required TwilioCreds twilioCreds,
  }) async {
    final String url = RequestUtils.generateSpecificMessageMediaUrl(
        twilioCreds.effectiveAccountSid, messageSid, mediaSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: twilioCreds.headers, requestType: RequestType.GET);
    logger.info("Fetched media [$mediaSid] for message [$messageSid]");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> deleteMessageMedia({
    required String messageSid,
    required String mediaSid,
    required TwilioCreds twilioCreds,
  }) async {
    final String url = RequestUtils.generateSpecificMessageMediaUrl(
        twilioCreds.effectiveAccountSid, messageSid, mediaSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url,
        headers: twilioCreds.headers,
        requestType: RequestType.DELETE);
    logger.info("Deleted media [$mediaSid] for message [$messageSid]");
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> submitMessageFeedback({
    required String messageSid,
    required TwilioCreds twilioCreds,
    String outcome = 'confirmed',
  }) async {
    final String url = RequestUtils.generateMessageFeedbackUrl(
        twilioCreds.effectiveAccountSid, messageSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: url,
      headers: twilioCreds.headers,
      body: {'Outcome': outcome},
      requestType: RequestType.POST,
    );
    logger.info("Submitted feedback for message [$messageSid]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> sendScheduledSms({
    required String toNumber,
    required String messageBody,
    required TwilioMessagingServiceCreds twilioCreds,
    required String sendAt,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  }) async {
    final headers = twilioCreds.headers;
    final body = _buildSmsBody(
      toNumber: toNumber,
      messageBody: messageBody,
      fromNumber: fromNumber,
      messagingServiceSid: twilioCreds.messagingServiceSid,
      sendAt: sendAt,
      mediaUrl: mediaUrl,
      statusCallback: statusCallback,
      validityPeriod: validityPeriod,
    );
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
  Future<TwilioResponse> sendSms({
    required String toNumber,
    required String messageBody,
    required TwilioMessagingServiceCreds twilioCreds,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  }) async {
    final headers = twilioCreds.headers;
    final body = _buildSmsBody(
      toNumber: toNumber,
      messageBody: messageBody,
      fromNumber: fromNumber,
      messagingServiceSid: twilioCreds.messagingServiceSid,
      mediaUrl: mediaUrl,
      statusCallback: statusCallback,
      validityPeriod: validityPeriod,
    );
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: twilioCreds.url,
        headers: headers,
        body: body,
        requestType: RequestType.POST);
    logger.info("SMS Sent");
    return handleRequest(response: response, requestType: RequestType.POST);
  }
}
