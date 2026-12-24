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
      String twilioNumber = '',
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
  /// [mediaUrl] : Optional URL of a media attachment to send as MMS.
  /// [statusCallback] : Optional webhook URL for delivery status updates.
  /// [validityPeriod] : Optional time in seconds (1–36000) the message can remain in Twilio's queue.
  ///	Method called to send text messages to the specified phone number with given content.
  ///
  /// Returns [TwilioResponse]
  ///	201 -> message sent successfully.
  ///
  ///	For more status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendSMS({
    required String toNumber,
    required String messageBody,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  }) async {
    return await _smsService.sendSMS(
        toNumber: toNumber,
        messageBody: messageBody,
        twilioCreds: _twilioCreds,
        fromNumber: fromNumber,
        mediaUrl: mediaUrl,
        statusCallback: statusCallback,
        validityPeriod: validityPeriod);
  }

  /// changeDefaultTwilioNumber
  /// [twilioNumber] : A non-null value for new twilio number
  void changeDefaultTwilioNumber(String twilioNumber) {
    this._twilioCreds.twilioNumber = twilioNumber;
  }

  /// getSmsList
  /// Get all messages associated with your account.
  /// Pass [pageSize] to get specific page sizes (defaults to 20).
  /// Optionally filter by [to], [from], [dateSent] (YYYY-MM-DD), or paginate with [pageToken].
  Future<TwilioResponse> getSmsList({
    String? pageSize,
    String? to,
    String? from,
    String? dateSent,
    String? pageToken,
  }) async {
    return await _smsService.getSmsList(
        pageSize: pageSize,
        twilioCreds: _twilioCreds,
        to: to,
        from: from,
        dateSent: dateSent,
        pageToken: pageToken);
  }

  /// getSMS
  /// Get all data of a specific message
  /// Pass [messageSid] as a non null Message SID.
  Future<TwilioResponse> getSMS(String messageSid) async {
    return await _smsService.getSmsData(
        messageSID: messageSid, twilioCreds: _twilioCreds);
  }

  /// Deletes a message resource identified by [messageSid].
  /// Returns [TwilioResponse] with `responseCode == 204` on success.
  Future<TwilioResponse> deleteSMS(String messageSid) async {
    return await _smsService.deleteSMS(
        messageSid: messageSid, twilioCreds: _twilioCreds);
  }

  /// Redacts the body of a message resource identified by [messageSid]
  /// by setting its `Body` to an empty string.
  Future<TwilioResponse> redactSMS(String messageSid) async {
    return await _smsService.redactSMS(
        messageSid: messageSid, twilioCreds: _twilioCreds);
  }

  /// Lists media attachments associated with [messageSid].
  Future<TwilioResponse> listMessageMedia(
    String messageSid, {
    String? pageSize,
  }) async {
    return await _smsService.listMessageMedia(
        messageSid: messageSid, twilioCreds: _twilioCreds, pageSize: pageSize);
  }

  /// Fetches a single media resource ([mediaSid]) for [messageSid].
  Future<TwilioResponse> getMessageMedia(
      String messageSid, String mediaSid) async {
    return await _smsService.getMessageMedia(
        messageSid: messageSid, mediaSid: mediaSid, twilioCreds: _twilioCreds);
  }

  /// Deletes a media resource ([mediaSid]) for [messageSid].
  Future<TwilioResponse> deleteMessageMedia(
      String messageSid, String mediaSid) async {
    return await _smsService.deleteMessageMedia(
        messageSid: messageSid, mediaSid: mediaSid, twilioCreds: _twilioCreds);
  }

  /// Submits delivery feedback ([outcome]: `'confirmed'` or `'unconfirmed'`) for [messageSid].
  Future<TwilioResponse> submitMessageFeedback(
    String messageSid, {
    String outcome = 'confirmed',
  }) async {
    return await _smsService.submitMessageFeedback(
        messageSid: messageSid, twilioCreds: _twilioCreds, outcome: outcome);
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
  /// This method returns [TwilioResponse] and [TwilioResponse.metadata] will have the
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
  ///	 [verificationChannel] : Channel for verification (sms, whatsapp, call, or email)
  /// [recipient]: Recipient address (phone number or email depending on channel)
  /// [verificationServiceId] : Verification service sid of the service
  /// [locale] : Optional BCP-47 locale tag for the verification message
  /// [customFriendlyName] : Optional custom friendly name shown in the message
  ///
  ///	For status codes refer
  /// * https://www.twilio.com/docs/api/errors
  Future<TwilioResponse> sendVerificationCode({
    required String verificationServiceId,
    required String recipient,
    required VerificationChannel verificationChannel,
    String? locale,
    String? customFriendlyName,
  }) async {
    return await _twilioVerifyService.sendVerificationCode(
        recipient: recipient,
        twilioCreds: _twilioCreds,
        verificationChannel: verificationChannel,
        verificationServiceId: verificationServiceId,
        locale: locale,
        customFriendlyName: customFriendlyName);
  }

  ///	verifyCode
  ///	 [code] : Code for verification
  /// [recipient]: Recipient address, can be mobile number, email etc depending on channel
  /// [verificationServiceId] : Verification service sid of the service
  /// This method returns [TwilioResponse] with [ResponseState.SUCCESS] when
  /// `metadata['status']` is "approved", and [ResponseState.FAILED] otherwise.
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

  /// Cancels a pending verification identified by [verificationSid] under
  /// [verificationServiceId].
  Future<TwilioResponse> cancelVerification({
    required String verificationServiceId,
    required String verificationSid,
  }) async {
    return await _twilioVerifyService.cancelVerification(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      verificationSid: verificationSid,
    );
  }

  /// Registers a Verify v2 Factor (`totp` or `push`) for [identity].
  Future<TwilioResponse> createFactor({
    required String verificationServiceId,
    required String identity,
    required String friendlyName,
    required String factorType,
    Map<String, String>? binding,
    Map<String, String>? config,
  }) {
    return _twilioVerifyService.createFactor(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      identity: identity,
      friendlyName: friendlyName,
      factorType: factorType,
      binding: binding,
      config: config,
    );
  }

  /// Lists all Verify v2 Factors registered for [identity].
  Future<TwilioResponse> listFactors({
    required String verificationServiceId,
    required String identity,
  }) {
    return _twilioVerifyService.listFactors(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      identity: identity,
    );
  }

  /// Fetches a single Verify v2 Factor by [factorSid].
  Future<TwilioResponse> getFactor({
    required String verificationServiceId,
    required String identity,
    required String factorSid,
  }) {
    return _twilioVerifyService.getFactor(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      identity: identity,
      factorSid: factorSid,
    );
  }

  /// Verifies a newly created Verify v2 Factor using [authPayload].
  Future<TwilioResponse> verifyFactor({
    required String verificationServiceId,
    required String identity,
    required String factorSid,
    required String authPayload,
  }) {
    return _twilioVerifyService.verifyFactor(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      identity: identity,
      factorSid: factorSid,
      authPayload: authPayload,
    );
  }

  /// Deletes a Verify v2 Factor by [factorSid].
  Future<TwilioResponse> deleteFactor({
    required String verificationServiceId,
    required String identity,
    required String factorSid,
  }) {
    return _twilioVerifyService.deleteFactor(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      identity: identity,
      factorSid: factorSid,
    );
  }

  /// Creates a Verify v2 Challenge for [factorSid] under [identity].
  Future<TwilioResponse> createChallenge({
    required String verificationServiceId,
    required String identity,
    required String factorSid,
    String? authPayload,
    String? message,
    Map<String, dynamic>? details,
    String? expirationDate,
  }) {
    return _twilioVerifyService.createChallenge(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      identity: identity,
      factorSid: factorSid,
      authPayload: authPayload,
      message: message,
      details: details,
      expirationDate: expirationDate,
    );
  }

  /// Fetches a Verify v2 Challenge by [challengeSid].
  Future<TwilioResponse> getChallenge({
    required String verificationServiceId,
    required String identity,
    required String challengeSid,
  }) {
    return _twilioVerifyService.getChallenge(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      identity: identity,
      challengeSid: challengeSid,
    );
  }

  /// Updates/verifies a Verify v2 Challenge by [challengeSid] with [authPayload].
  Future<TwilioResponse> updateChallenge({
    required String verificationServiceId,
    required String identity,
    required String challengeSid,
    required String authPayload,
  }) {
    return _twilioVerifyService.updateChallenge(
      twilioCreds: _twilioCreds,
      verificationServiceId: verificationServiceId,
      identity: identity,
      challengeSid: challengeSid,
      authPayload: authPayload,
    );
  }
}
