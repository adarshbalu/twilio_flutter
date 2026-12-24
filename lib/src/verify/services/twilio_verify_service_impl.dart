import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/verification_channel.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/http_call_guard.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/verify/repository/twilio_verify_repository.dart';
import 'package:twilio_flutter/src/verify/services/twilio_verify_service.dart';

class TwilioVerifyServiceImpl extends TwilioVerifyService {
  late TwilioVerifyRepository _twilioVerifyRepository;
  final logger = LogHelper(className: 'TwilioVerifyServiceImpl');

  TwilioVerifyServiceImpl() {
    _twilioVerifyRepository = locator.get<TwilioVerifyRepository>(
        instanceName: "TwilioVerifyRepositoryImpl");
  }

  @override
  Future<TwilioResponse> createVerificationService(
      {required TwilioCreds twilioCreds, required String serviceName}) async {
    try {
      logger.info("Create Verification Initiated for [$serviceName]");
      return await _twilioVerifyRepository.createVerificationService(
          twilioCreds: twilioCreds, serviceName: serviceName);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Create Verification Service", e, st);
      throw TwilioFlutterException(
          message: "Failed to Create Verification Service", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe(
          "Unknown Error: Failed to Create Verification Service", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Create Verification Service",
          thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> sendVerificationCode({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String recipient,
    required VerificationChannel verificationChannel,
    String? locale,
    String? customFriendlyName,
  }) async {
    try {
      logger.info("Verification code sending initiated");
      return await _twilioVerifyRepository.sendVerificationCode(
        twilioCreds: twilioCreds,
        recipient: recipient,
        verificationChannel: verificationChannel.name.toLowerCase(),
        verificationServiceId: verificationServiceId,
        locale: locale,
        customFriendlyName: customFriendlyName,
      );
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Send Verification code", e, st);
      throw TwilioFlutterException(
          message: "Failed to Send Verification code", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to Send Verification code", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Send Verification code",
          thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> verifyCode(
      {required TwilioCreds twilioCreds,
      required String verificationServiceId,
      required String recipient,
      required String code}) async {
    try {
      logger.info("Verification code checking initiated");
      return await _twilioVerifyRepository.verifyCode(
          twilioCreds: twilioCreds,
          recipient: recipient,
          code: code,
          verificationServiceId: verificationServiceId);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to verify code", e, st);
      throw TwilioFlutterException(
          message: "Failed to Send verify code", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to verify Verification code", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to verify Verification code",
          thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> cancelVerification({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String verificationSid,
  }) async {
    try {
      logger.info("Cancel verification initiated for [$verificationSid]");
      return await _twilioVerifyRepository.cancelVerification(
        twilioCreds: twilioCreds,
        verificationServiceId: verificationServiceId,
        verificationSid: verificationSid,
      );
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to cancel verification", e, st);
      throw TwilioFlutterException(
          message: "Failed to cancel verification", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to cancel verification", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to cancel verification",
          thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> createFactor({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String friendlyName,
    required String factorType,
    Map<String, String>? binding,
    Map<String, String>? config,
  }) =>
      guardHttpCall(
        () => _twilioVerifyRepository.createFactor(
          twilioCreds: twilioCreds,
          verificationServiceId: verificationServiceId,
          identity: identity,
          friendlyName: friendlyName,
          factorType: factorType,
          binding: binding,
          config: config,
        ),
        'Failed to create verify factor',
      );

  @override
  Future<TwilioResponse> listFactors({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
  }) =>
      guardHttpCall(
        () => _twilioVerifyRepository.listFactors(
          twilioCreds: twilioCreds,
          verificationServiceId: verificationServiceId,
          identity: identity,
        ),
        'Failed to list verify factors',
      );

  @override
  Future<TwilioResponse> getFactor({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String factorSid,
  }) =>
      guardHttpCall(
        () => _twilioVerifyRepository.getFactor(
          twilioCreds: twilioCreds,
          verificationServiceId: verificationServiceId,
          identity: identity,
          factorSid: factorSid,
        ),
        'Failed to get verify factor',
      );

  @override
  Future<TwilioResponse> verifyFactor({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String factorSid,
    required String authPayload,
  }) =>
      guardHttpCall(
        () => _twilioVerifyRepository.verifyFactor(
          twilioCreds: twilioCreds,
          verificationServiceId: verificationServiceId,
          identity: identity,
          factorSid: factorSid,
          authPayload: authPayload,
        ),
        'Failed to verify factor',
      );

  @override
  Future<TwilioResponse> deleteFactor({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String factorSid,
  }) =>
      guardHttpCall(
        () => _twilioVerifyRepository.deleteFactor(
          twilioCreds: twilioCreds,
          verificationServiceId: verificationServiceId,
          identity: identity,
          factorSid: factorSid,
        ),
        'Failed to delete verify factor',
      );

  @override
  Future<TwilioResponse> createChallenge({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String factorSid,
    String? authPayload,
    String? message,
    Map<String, dynamic>? details,
    String? expirationDate,
  }) =>
      guardHttpCall(
        () => _twilioVerifyRepository.createChallenge(
          twilioCreds: twilioCreds,
          verificationServiceId: verificationServiceId,
          identity: identity,
          factorSid: factorSid,
          authPayload: authPayload,
          message: message,
          details: details,
          expirationDate: expirationDate,
        ),
        'Failed to create verify challenge',
      );

  @override
  Future<TwilioResponse> getChallenge({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String challengeSid,
  }) =>
      guardHttpCall(
        () => _twilioVerifyRepository.getChallenge(
          twilioCreds: twilioCreds,
          verificationServiceId: verificationServiceId,
          identity: identity,
          challengeSid: challengeSid,
        ),
        'Failed to get verify challenge',
      );

  @override
  Future<TwilioResponse> updateChallenge({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String challengeSid,
    required String authPayload,
  }) =>
      guardHttpCall(
        () => _twilioVerifyRepository.updateChallenge(
          twilioCreds: twilioCreds,
          verificationServiceId: verificationServiceId,
          identity: identity,
          challengeSid: challengeSid,
          authPayload: authPayload,
        ),
        'Failed to update verify challenge',
      );
}
