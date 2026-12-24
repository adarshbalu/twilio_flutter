import 'package:twilio_flutter/src/messaging_service/repositories/twilio_messaging_service_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_messaging_service_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/sms/services/twilio_sms_service.dart';
import 'package:twilio_flutter/src/whatsapp/services/twilio_whatsapp_service.dart';

class TwilioMessagingService {
  late TwilioMessagingServiceCreds _twilioCreds;
  late TwilioSMSService _smsService;
  late TwilioWhatsAppService _whatsAppService;
  late TwilioMessagingServiceRepository _serviceRepo;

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
    _serviceRepo = locator.get<TwilioMessagingServiceRepository>(
        instanceName: "TwilioMessagingServiceRepositoryImpl");
  }

  /// Creates a new Messaging Service under [accountSid].
  static Future<TwilioResponse> createService({
    required String accountSid,
    required String authToken,
    required String friendlyName,
    String? inboundRequestUrl,
    String? statusCallback,
  }) async {
    registerServices();
    final repo = locator.get<TwilioMessagingServiceRepository>(
        instanceName: "TwilioMessagingServiceRepositoryImpl");
    final headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    try {
      return await repo.createService(
        headers: headers,
        friendlyName: friendlyName,
        inboundRequestUrl: inboundRequestUrl,
        statusCallback: statusCallback,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to create Messaging Service', thrownException: e);
    }
  }

  /// Lists Messaging Services under [accountSid].
  static Future<TwilioResponse> listServices({
    required String accountSid,
    required String authToken,
    String? pageSize,
  }) async {
    registerServices();
    final repo = locator.get<TwilioMessagingServiceRepository>(
        instanceName: "TwilioMessagingServiceRepositoryImpl");
    final headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    try {
      return await repo.listServices(headers: headers, pageSize: pageSize);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list Messaging Services', thrownException: e);
    }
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
  Future<TwilioResponse> sendScheduledSms({
    required String toNumber,
    required String messageBody,
    required String sendAt,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  }) async {
    return await _smsService.sendScheduledSms(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        sendAt: sendAt,
        fromNumber: fromNumber,
        mediaUrl: mediaUrl,
        statusCallback: statusCallback,
        validityPeriod: validityPeriod);
  }

  ///	sendSms
  ///	 [toNumber] : The number to which sms message has to be sent.
  ///	 [messageBody] : The content of the message to be sent.
  /// [fromNumber] : Optional, a specific Twilio number or Alphanumeric Sender ID.
  /// [mediaUrl] : Optional URL of a media attachment to send as MMS.
  /// [statusCallback] : Optional webhook URL for delivery status updates.
  /// [validityPeriod] : Optional time in seconds (1–36000) the message can remain in Twilio's queue.
  /// This requires a Messaging service SID registered with twilio and
  /// Returns
  ///	201 -> message sent successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendSms({
    required String toNumber,
    required String messageBody,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  }) async {
    return await _smsService.sendSms(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        fromNumber: fromNumber,
        mediaUrl: mediaUrl,
        statusCallback: statusCallback,
        validityPeriod: validityPeriod);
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

  /// Fetches details of this Messaging Service.
  Future<TwilioResponse> fetchService() async {
    try {
      return await _serviceRepo.fetchService(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch Messaging Service', thrownException: e);
    }
  }

  /// Updates properties of this Messaging Service.
  Future<TwilioResponse> updateService({
    String? friendlyName,
    String? inboundRequestUrl,
    String? statusCallback,
  }) async {
    try {
      return await _serviceRepo.updateService(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
        friendlyName: friendlyName,
        inboundRequestUrl: inboundRequestUrl,
        statusCallback: statusCallback,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to update Messaging Service', thrownException: e);
    }
  }

  /// Deletes this Messaging Service.
  Future<TwilioResponse> deleteService() async {
    try {
      return await _serviceRepo.deleteService(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete Messaging Service', thrownException: e);
    }
  }

  /// Adds an incoming phone number ([phoneNumberSid]) to this Messaging Service sender pool.
  Future<TwilioResponse> addPhoneNumber(String phoneNumberSid) async {
    try {
      return await _serviceRepo.addPhoneNumber(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
        phoneNumberSid: phoneNumberSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to add phone number to Messaging Service',
          thrownException: e);
    }
  }

  /// Removes a phone number ([phoneNumberSid]) from this Messaging Service sender pool.
  Future<TwilioResponse> removePhoneNumber(String phoneNumberSid) async {
    try {
      return await _serviceRepo.removePhoneNumber(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
        phoneNumberSid: phoneNumberSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to remove phone number from Messaging Service',
          thrownException: e);
    }
  }

  /// Lists phone numbers in this Messaging Service sender pool.
  Future<TwilioResponse> listPhoneNumbers({String? pageSize}) async {
    try {
      return await _serviceRepo.listPhoneNumbers(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list phone numbers for Messaging Service',
          thrownException: e);
    }
  }

  /// Adds an Alphanumeric Sender ID ([alphaSender]) to this Messaging Service.
  Future<TwilioResponse> addAlphaSender(String alphaSender) async {
    try {
      return await _serviceRepo.addAlphaSender(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
        alphaSender: alphaSender,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to add alpha sender to Messaging Service',
          thrownException: e);
    }
  }

  /// Removes an Alphanumeric Sender ID ([alphaSenderSid]) from this Messaging Service.
  Future<TwilioResponse> removeAlphaSender(String alphaSenderSid) async {
    try {
      return await _serviceRepo.removeAlphaSender(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
        alphaSenderSid: alphaSenderSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to remove alpha sender from Messaging Service',
          thrownException: e);
    }
  }

  /// Lists Alphanumeric Sender IDs in this Messaging Service.
  Future<TwilioResponse> listAlphaSenders({String? pageSize}) async {
    try {
      return await _serviceRepo.listAlphaSenders(
        headers: _twilioCreds.headers,
        serviceSid: _twilioCreds.messagingServiceSid,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list alpha senders for Messaging Service',
          thrownException: e);
    }
  }
}
