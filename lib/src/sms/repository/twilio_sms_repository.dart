import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_messaging_service_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioSmsRepository extends NetworkRepository {
  Future<TwilioResponse> getSmsList({
    required String pageSize,
    required TwilioCreds twilioCreds,
    String? to,
    String? from,
    String? dateSent,
    String? pageToken,
  });

  Future<TwilioResponse> sendSMS({
    required String toNumber,
    required String messageBody,
    required TwilioCreds twilioCreds,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  });

  Future<TwilioResponse> getSmsData(
      {required String messageSID, required TwilioCreds twilioCreds});

  Future<TwilioResponse> deleteSMS(
      {required String messageSid, required TwilioCreds twilioCreds});

  Future<TwilioResponse> redactSMS(
      {required String messageSid, required TwilioCreds twilioCreds});

  Future<TwilioResponse> listMessageMedia({
    required String messageSid,
    required TwilioCreds twilioCreds,
    String? pageSize,
  });

  Future<TwilioResponse> getMessageMedia({
    required String messageSid,
    required String mediaSid,
    required TwilioCreds twilioCreds,
  });

  Future<TwilioResponse> deleteMessageMedia({
    required String messageSid,
    required String mediaSid,
    required TwilioCreds twilioCreds,
  });

  Future<TwilioResponse> submitMessageFeedback({
    required String messageSid,
    required TwilioCreds twilioCreds,
    String outcome = 'confirmed',
  });

  Future<TwilioResponse> sendScheduledSms({
    required String toNumber,
    required String messageBody,
    required TwilioMessagingServiceCreds twilioCreds,
    required String sendAt,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  });

  Future<TwilioResponse> cancelScheduledSms({
    required String messageSid,
    required TwilioMessagingServiceCreds twilioCreds,
  });

  Future<TwilioResponse> sendSms({
    required String toNumber,
    required String messageBody,
    required TwilioMessagingServiceCreds twilioCreds,
    String? fromNumber,
    String? mediaUrl,
    String? statusCallback,
    int? validityPeriod,
  });
}
