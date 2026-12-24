import 'package:twilio_flutter/src/shared/dto/twilio_messaging_service_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/sms/services/twilio_sms_service.dart';
import 'package:twilio_flutter/src/whatsapp/services/twilio_whatsapp_service.dart';

class TwilioMessagingService {
  late TwilioMessagingServiceCreds _twilioCreds;
  late TwilioSMSService _smsService;
  late TwilioWhatsAppService _whatsAppService;

  /// Creates a TwilioMessagingService Object with [accountSid], [authToken], [messagingServiceSid].
  /// Pass [subaccountSid] to scope requests to a subaccount.
  TwilioMessagingService(
      {required final String accountSid,
      required final String authToken,
      required final String messagingServiceSid,
      String? subaccountSid}) {
    // Register services
    registerServices();

    // Create Twilio Credentials object
    _twilioCreds = TwilioMessagingServiceCreds(
        accountSid: accountSid,
        authToken: authToken,
        messagingServiceSid: messagingServiceSid,
        subaccountSid: subaccountSid);

    // Initialize all services
    _smsService =
        locator.get<TwilioSMSService>(instanceName: "TwilioSMSServiceImpl");
    _whatsAppService = locator.get<TwilioWhatsAppService>(
        instanceName: "TwilioWhatsAppServiceImpl");
  }

  ///	sendScheduledSms
  ///	 [toNumber] : The number to which sms message has to be sent.
  ///	 [messageBody] : The content of the message to be sent.
  /// [sendAt] : Time at which the sms has to be sent (Minimum 15 minutes after current time)
  ///	Method called to send scheduled sms messages to the specified phone number with given content.
  /// This requires a Messaging service SID registered with twilio and
  /// Returns
  ///	201 -> message scheduled successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendScheduledSms(
      {required String toNumber,
      required String messageBody,
      required String sendAt,
      String? fromNumber}) async {
    return await _smsService.sendScheduledSms(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        sendAt: sendAt,
        fromNumber: fromNumber);
  }

  ///	sendSms
  ///	 [toNumber] : The number to which sms message has to be sent.
  ///	 [messageBody] : The content of the message to be sent.
  /// [fromNumber] : Optional, a specific Twilio number or Alphanumeric Sender ID.
  /// This requires a Messaging service SID registered with twilio and
  /// Returns
  ///	201 -> message sent successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendSms(
      {required String toNumber,
      required String messageBody,
      String? fromNumber}) async {
    return await _smsService.sendSms(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        fromNumber: fromNumber);
  }

  ///	sendWhatsAppMessage
  ///	 [toNumber] : The whatsapp number to which message has to be sent.
  ///	 [messageBody] : The content of the message to be sent (optional when using [contentSid] or [mediaUrl]).
  /// [fromNumber] : Optional, if required to send from specific number.
  /// [mediaUrl] : Optional URL of a media attachment.
  /// [contentSid] : Optional Twilio Content Template SID.
  /// [contentVariables] : Optional template variables map for [contentSid].
  /// This requires a Messaging service SID registered with twilio and
  /// Returns
  ///	201 -> message sent successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendWhatsAppMessage(
      {required String toNumber,
      String? messageBody,
      String? fromNumber,
      String? mediaUrl,
      String? contentSid,
      Map<String, dynamic>? contentVariables}) async {
    return await _whatsAppService.sendWhatsApp(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        fromNumber: fromNumber,
        mediaUrl: mediaUrl,
        contentSid: contentSid,
        contentVariables: contentVariables);
  }

  ///	sendScheduledWhatsAppMessage
  ///	 [toNumber] : The whatsapp number to which message has to be sent.
  ///	 [messageBody] : The content of the message to be sent (optional when using [contentSid] or [mediaUrl]).
  /// [sendAt] : Time at which the whatsapp message has to be sent (Minimum 15 minutes after current time)
  /// [fromNumber] : Optional, if required to send from specific number.
  /// [mediaUrl] : Optional URL of a media attachment.
  /// [contentSid] : Optional Twilio Content Template SID.
  /// [contentVariables] : Optional template variables map for [contentSid].
  ///	Method called to send scheduled whatsapp messages to the specified phone number with given content.
  /// This requires a Messaging service SID registered with twilio and
  /// Returns
  ///	201 -> message scheduled successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendScheduledWhatsAppMessage(
      {required String toNumber,
      String? messageBody,
      required String sendAt,
      String? fromNumber,
      String? mediaUrl,
      String? contentSid,
      Map<String, dynamic>? contentVariables}) async {
    return await _whatsAppService.sendScheduledWhatsAppMessage(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        sendAt: sendAt,
        fromNumber: fromNumber,
        mediaUrl: mediaUrl,
        contentSid: contentSid,
        contentVariables: contentVariables);
  }

  ///	cancelScheduledSms
  ///	 [messageSid] : The unique sid of message for which has to be cancelled.
  /// Returns
  ///	200 -> scheduled message cancelled successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> cancelScheduledSms(
      {required String messageSid}) async {
    return await _smsService.cancelScheduledSms(
        twilioCreds: _twilioCreds, messageSid: messageSid);
  }

  ///	cancelScheduledWhatsAppMessage
  ///	 [messageSid] : The unique sid of message for which has to be cancelled.
  /// Returns
  ///	200 -> scheduled message cancelled successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> cancelScheduledWhatsAppMessage(
      {required String messageSid}) async {
    return await _whatsAppService.cancelScheduledWhatsAppMessage(
        twilioCreds: _twilioCreds, messageSid: messageSid);
  }
}
