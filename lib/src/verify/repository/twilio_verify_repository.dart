import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioVerifyRepository extends NetworkRepository {
  Future<TwilioResponse> createVerificationService(
      {required TwilioCreds twilioCreds, required String serviceName});

  Future<TwilioResponse> sendVerificationCode({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String recipient,
    required String verificationChannel,
    String? locale,
    String? customFriendlyName,
  });

  Future<TwilioResponse> verifyCode(
      {required TwilioCreds twilioCreds,
      required String verificationServiceId,
      required String recipient,
      required String code});

  Future<TwilioResponse> cancelVerification({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String verificationSid,
  });

  Future<TwilioResponse> createFactor({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String friendlyName,
    required String factorType,
    Map<String, String>? binding,
    Map<String, String>? config,
  });

  Future<TwilioResponse> listFactors({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
  });

  Future<TwilioResponse> getFactor({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String factorSid,
  });

  Future<TwilioResponse> verifyFactor({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String factorSid,
    required String authPayload,
  });

  Future<TwilioResponse> deleteFactor({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String factorSid,
  });

  Future<TwilioResponse> createChallenge({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String factorSid,
    String? authPayload,
    String? message,
    Map<String, dynamic>? details,
    String? expirationDate,
  });

  Future<TwilioResponse> getChallenge({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String challengeSid,
  });

  Future<TwilioResponse> updateChallenge({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String identity,
    required String challengeSid,
    required String authPayload,
  });
}
