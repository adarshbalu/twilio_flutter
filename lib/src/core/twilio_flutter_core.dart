library twilio_flutter;

import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/verification_channel.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/sms/services/twilio_sms_service.dart';
import 'package:twilio_flutter/src/verify/services/twilio_verify_service.dart';
import 'package:twilio_flutter/src/whatsapp/services/twilio_whatsapp_service.dart';

///
///Twilio’s Programmable SMS API helps you add robust messaging capabilities to your applications.
/// To use [TwilioFlutter] you will use your Twilio Account SID as the username and your Auth Token as the password for HTTP Basic authentication with Twilio.
///
class TwilioFlutter {
  late TwilioCreds _twilioCreds;
  late TwilioSMSService _smsService;
  late TwilioWhatsAppService _whatsAppService;
  late TwilioVerifyService _twilioVerifyService;

  /// Creates a TwilioFlutter object with [accountSid], [authToken], and [twilioNumber].
  /// [accountSid], [authToken], and [twilioNumber] can be found in twilio.com/console.
  /// Pass [subaccountSid] to scope requests to a subaccount while authenticating
  /// with master or subaccount credentials.
  ///
  /// [twilioNumber] can later be changed with [changeDefaultTwilioNumber].
  TwilioFlutter(
      {required String accountSid,
      required String authToken,
      required String twilioNumber,
      String? subaccountSid}) {
    // Register services
    registerServices();

    // Create Twilio Credentials object
    _twilioCreds = TwilioCreds(
        accountSid: accountSid,
        authToken: authToken,
        twilioNumber: twilioNumber,
        subaccountSid: subaccountSid);

    // Initialize all services
    _smsService =
        locator.get<TwilioSMSService>(instanceName: "TwilioSMSServiceImpl");
    _whatsAppService = locator.get<TwilioWhatsAppService>(
        instanceName: "TwilioWhatsAppServiceImpl");
    _twilioVerifyService = locator.get<TwilioVerifyService>(
        instanceName: "TwilioVerifyServiceImpl");
  }

  ///	sendSMS
  ///	 [toNumber] : The number to which text message has to be sent.
  ///	 [messageBody] : The content of the message to be sent.
  /// [fromNumber] : Optional, use to send from another Twilio number or an
  ///   Alphanumeric Sender ID (up to 11 alphanumeric characters).
  ///	Method called to send text messages to the specified phone number with given content.
  ///
  /// Returns [TwilioResponse]
  ///	201 -> message sent successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendSMS(
      {required String toNumber,
      required String messageBody,
      String? fromNumber}) async {
    return await _smsService.sendSMS(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        fromNumber: fromNumber);
  }

  /// changeDefaultTwilioNumber
  /// [twilioNumber] : A non-null value for new twilio number
  void changeDefaultTwilioNumber(String twilioNumber) {
    this._twilioCreds.twilioNumber = twilioNumber;
  }

  /// getSmsList
  /// Get all messages associated with your account
  /// Pass [pageSize] to get specific page sizes.
  /// [pageSize] value defaults to 20
  Future<TwilioResponse> getSmsList({String? pageSize}) async {
    return await _smsService.getSmsList(
        pageSize: pageSize, twilioCreds: _twilioCreds);
  }

  /// getSMS
  /// Get all data of a specific message
  /// Pass [messageSid] as a non null Message SID.
  Future<TwilioResponse> getSMS(String messageSid) async {
    return await _smsService.getSmsData(
        messageSID: messageSid, twilioCreds: _twilioCreds);
  }

  ///	sendWhatsApp
  ///	 [toNumber] : The number to which whatsapp message has to be sent.
  ///	 [messageBody] : The content of the message to be sent (optional when using [contentSid] or [mediaUrl]).
  /// [fromNumber] : Optional, use to send from another Twilio WhatsApp number.
  /// [mediaUrl] : Optional URL of a media attachment (image, PDF, etc.).
  /// [contentSid] : Optional Twilio Content Template SID for approved WhatsApp templates.
  /// [contentVariables] : Optional template variables map for [contentSid].
  ///
  ///	Method called to send whatsapp messages to the specified phone number with given content.
  ///
  /// Returns
  ///	201 -> message sent successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendWhatsApp(
      {required String toNumber,
      String? messageBody,
      String? fromNumber,
      String? mediaUrl,
      String? contentSid,
      Map<String, dynamic>? contentVariables}) async {
    return await _whatsAppService.sendWhatsAppMessage(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        fromNumber: fromNumber,
        mediaUrl: mediaUrl,
        contentSid: contentSid,
        contentVariables: contentVariables);
  }

  ///	createVerificationService
  ///	 [serviceName] : Service name for the verification service
  /// This method returns [TwilioResponse] and [metadata] from [TwilioResponse] will have the
  /// verification service ID in the key:"sid"
  ///
  ///	For status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> createVerificationService(
      {required String serviceName}) async {
    return await _twilioVerifyService.createVerificationService(
        serviceName: serviceName, twilioCreds: _twilioCreds);
  }

  ///	sendVerificationCode
  ///	 [verificationChannel] : Channel for verification (sms, whatsapp, or call)
  /// [recipient]: Recipient address, can be mobile number, email etc depending on channel
  /// [verificationServiceId] : Verification service sid of the service
  ///
  ///	For status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendVerificationCode(
      {required String verificationServiceId,
      required String recipient,
      required VerificationChannel verificationChannel}) async {
    return await _twilioVerifyService.sendVerificationCode(
        recipient: recipient,
        twilioCreds: _twilioCreds,
        verificationChannel: verificationChannel,
        verificationServiceId: verificationServiceId);
  }

  ///	verifyCode
  ///	 [code] : Code for verification
  /// [recipient]: Recipient address, can be mobile number, email etc depending on channel
  /// [verificationServiceId] : Verification service sid of the service
  /// This method returns [TwilioResponse] with [ResponseState.SUCCESS] when
  /// [metadata]['status'] is "approved", and [ResponseState.FAILED] otherwise.
  ///	For status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> verifyCode(
      {required String verificationServiceId,
      required String recipient,
      required String code}) async {
    return await _twilioVerifyService.verifyCode(
        recipient: recipient,
        twilioCreds: _twilioCreds,
        code: code,
        verificationServiceId: verificationServiceId);
  }
}
