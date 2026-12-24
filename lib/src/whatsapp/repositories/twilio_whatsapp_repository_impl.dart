import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_messaging_service_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/whatsapp/repositories/twilio_whatsapp_repository.dart';

import '../../shared/services/network.dart';
import '../../shared/utils/log_helper.dart';
import '../../shared/utils/request_utils.dart';

class TwilioWhatsAppRepositoryImpl extends TwilioWhatsAppRepository {
  final logger = LogHelper(className: 'TwilioWhatsAppRepositoryImpl');

  Map<String, String> _buildWhatsAppBody({
    required String toNumber,
    String? messageBody,
    String? fromNumber,
    String? messagingServiceSid,
    String? sendAt,
    String? mediaUrl,
    String? contentSid,
    Map<String, dynamic>? contentVariables,
  }) {
    final body = <String, String>{
      'To': 'whatsapp:$toNumber',
    };
    if (fromNumber != null) {
      body['From'] = 'whatsapp:$fromNumber';
    }
    if (messagingServiceSid != null) {
      body['MessagingServiceSid'] = messagingServiceSid;
    }
    if (sendAt != null) {
      body['ScheduleType'] = 'fixed';
      body['SendAt'] = sendAt;
    }
    if (messageBody != null && messageBody.isNotEmpty) {
      body['Body'] = messageBody;
    }
    if (mediaUrl != null) {
      body['MediaUrl'] = mediaUrl;
    }
    if (contentSid != null) {
      body['ContentSid'] = contentSid;
    }
    if (contentVariables != null) {
      body['ContentVariables'] = jsonEncode(contentVariables);
    }
    return body;
  }

  @override
  Future<TwilioResponse> sendWhatsAppMessage(
      {required String toNumber,
      String? messageBody,
      required TwilioCreds twilioCreds,
      String? fromNumber,
      String? mediaUrl,
      String? contentSid,
      Map<String, dynamic>? contentVariables}) async {
    final headers = twilioCreds.headers;
    final String url =
        RequestUtils.generateMessagesUrl(twilioCreds.effectiveAccountSid);
    final body = _buildWhatsAppBody(
      toNumber: toNumber,
      messageBody: messageBody,
      fromNumber: fromNumber ?? twilioCreds.twilioNumber,
      mediaUrl: mediaUrl,
      contentSid: contentSid,
      contentVariables: contentVariables,
    );
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, body: body, requestType: RequestType.POST);
    logger.info("WhatsApp message sent");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> sendScheduledWhatsAppMessage(
      {required String toNumber,
      String? messageBody,
      required TwilioMessagingServiceCreds twilioCreds,
      required String sendAt,
      String? fromNumber,
      String? mediaUrl,
      String? contentSid,
      Map<String, dynamic>? contentVariables}) async {
    final headers = twilioCreds.headers;
    final body = _buildWhatsAppBody(
      toNumber: toNumber,
      messageBody: messageBody,
      fromNumber: fromNumber,
      messagingServiceSid: twilioCreds.messagingServiceSid,
      sendAt: sendAt,
      mediaUrl: mediaUrl,
      contentSid: contentSid,
      contentVariables: contentVariables,
    );
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: twilioCreds.url,
        headers: headers,
        body: body,
        requestType: RequestType.POST);
    logger.info("WhatsApp message scheduled at [$sendAt]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> cancelScheduledWhatsAppMessage(
      {required String messageSid,
      required TwilioMessagingServiceCreds twilioCreds}) async {
    final String url = RequestUtils.generateSpecificSmsUrl(
        twilioCreds.effectiveAccountSid, messageSid);
    final headers = twilioCreds.headers;
    final body = {'Status': 'canceled'};
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, body: body, requestType: RequestType.POST);
    logger.info("Cancelled Whatsapp Message [$messageSid] Successfully");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> sendWhatsApp(
      {required String toNumber,
      String? messageBody,
      required TwilioMessagingServiceCreds twilioCreds,
      String? fromNumber,
      String? mediaUrl,
      String? contentSid,
      Map<String, dynamic>? contentVariables}) async {
    final headers = twilioCreds.headers;
    final body = _buildWhatsAppBody(
      toNumber: toNumber,
      messageBody: messageBody,
      fromNumber: fromNumber,
      messagingServiceSid: twilioCreds.messagingServiceSid,
      mediaUrl: mediaUrl,
      contentSid: contentSid,
      contentVariables: contentVariables,
    );
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: twilioCreds.url,
        headers: headers,
        body: body,
        requestType: RequestType.POST);
    logger.info("WhatsApp message sent via messaging service");
    return handleRequest(response: response, requestType: RequestType.POST);
  }
}
