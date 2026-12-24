import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_messaging_service_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/sms/services/twilio_sms_service.dart';

import '../../shared/exceptions/twilio_flutter_exception.dart';
import '../../shared/utils/log_helper.dart';
import '../repository/twilio_sms_repository.dart';
import '../validation/twilio_sms_validator.dart';

class TwilioSMSServiceImpl extends TwilioSMSService {
  late TwilioSmsRepository _smsRepository;
  final TwilioSmsValidator _smsValidator = TwilioSmsValidator();

  TwilioSMSServiceImpl() {
    _smsRepository = locator.get<TwilioSmsRepository>(
        instanceName: "TwilioSMSRepositoryImpl");
  }

  final logger = LogHelper(className: 'TwilioSMSServiceImpl');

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
    try {
      logger.info("SMS Initiated");
      return await _smsRepository.sendSMS(
          toNumber: toNumber,
          messageBody: messageBody,
          twilioCreds: twilioCreds,
          fromNumber: fromNumber,
          mediaUrl: mediaUrl,
          statusCallback: statusCallback,
          validityPeriod: validityPeriod);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Send SMS", e, st);
      throw TwilioFlutterException(
          message: "Failed to Send SMS", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to Send SMS", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Send SMS", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> getSmsList({
    required String? pageSize,
    required TwilioCreds twilioCreds,
    String? to,
    String? from,
    String? dateSent,
    String? pageToken,
  }) async {
    try {
      logger
          .info("Get SMS List Initiated with Page Size: [${pageSize ?? '20'}]");
      return await _smsRepository.getSmsList(
          pageSize: pageSize ?? '20',
          twilioCreds: twilioCreds,
          to: to,
          from: from,
          dateSent: dateSent,
          pageToken: pageToken);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Get SMS list", e, st);
      throw TwilioFlutterException(
          message: "Failed to Get SMS list", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to Get SMS List", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Get SMS List", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> getSmsData(
      {required String messageSID, required TwilioCreds twilioCreds}) async {
    try {
      logger.info("Get SMS Details Initiated for message: [${messageSID}]");
      return await _smsRepository.getSmsData(
          messageSID: messageSID, twilioCreds: twilioCreds);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Get SMS data", e, st);
      throw TwilioFlutterException(
          message: "Failed to Get SMS data", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to Get SMS data", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Get SMS data", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> deleteSMS(
      {required String messageSid, required TwilioCreds twilioCreds}) async {
    try {
      logger.info("Delete SMS initiated for message: [$messageSid]");
      return await _smsRepository.deleteSMS(
          messageSid: messageSid, twilioCreds: twilioCreds);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to delete SMS", e, st);
      throw TwilioFlutterException(
          message: "Failed to delete SMS", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to delete SMS", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to delete SMS", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> redactSMS(
      {required String messageSid, required TwilioCreds twilioCreds}) async {
    try {
      logger.info("Redact SMS initiated for message: [$messageSid]");
      return await _smsRepository.redactSMS(
          messageSid: messageSid, twilioCreds: twilioCreds);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to redact SMS", e, st);
      throw TwilioFlutterException(
          message: "Failed to redact SMS", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to redact SMS", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to redact SMS", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> listMessageMedia({
    required String messageSid,
    required TwilioCreds twilioCreds,
    String? pageSize,
  }) async {
    try {
      return await _smsRepository.listMessageMedia(
          messageSid: messageSid, twilioCreds: twilioCreds, pageSize: pageSize);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to list message media", e, st);
      throw TwilioFlutterException(
          message: "Failed to list message media", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> getMessageMedia({
    required String messageSid,
    required String mediaSid,
    required TwilioCreds twilioCreds,
  }) async {
    try {
      return await _smsRepository.getMessageMedia(
          messageSid: messageSid, mediaSid: mediaSid, twilioCreds: twilioCreds);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to get message media", e, st);
      throw TwilioFlutterException(
          message: "Failed to get message media", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> deleteMessageMedia({
    required String messageSid,
    required String mediaSid,
    required TwilioCreds twilioCreds,
  }) async {
    try {
      return await _smsRepository.deleteMessageMedia(
          messageSid: messageSid, mediaSid: mediaSid, twilioCreds: twilioCreds);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to delete message media", e, st);
      throw TwilioFlutterException(
          message: "Failed to delete message media", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> submitMessageFeedback({
    required String messageSid,
    required TwilioCreds twilioCreds,
    String outcome = 'confirmed',
  }) async {
    try {
      return await _smsRepository.submitMessageFeedback(
          messageSid: messageSid, twilioCreds: twilioCreds, outcome: outcome);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to submit message feedback", e, st);
      throw TwilioFlutterException(
          message: "Failed to submit message feedback", thrownException: e);
    }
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
    try {
      _smsValidator.validateDateTime(sendAt);
      logger.info("SMS Initiated from [${twilioCreds.messagingServiceSid}]");
      return await _smsRepository.sendScheduledSms(
          toNumber: toNumber,
          messageBody: messageBody,
          twilioCreds: twilioCreds,
          sendAt: sendAt,
          fromNumber: fromNumber,
          mediaUrl: mediaUrl,
          statusCallback: statusCallback,
          validityPeriod: validityPeriod);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Send scheduled SMS", e, st);
      throw TwilioFlutterException(
          message: "Failed to Send scheduled SMS", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to Send scheduled SMS", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Send scheduled SMS",
          thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> cancelScheduledSms(
      {required String messageSid,
      required TwilioMessagingServiceCreds twilioCreds}) async {
    try {
      logger.info("Cancel Scheduled SMS initiated for : [${messageSid}]");
      return await _smsRepository.cancelScheduledSms(
          messageSid: messageSid, twilioCreds: twilioCreds);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to cancel scheduled SMS", e, st);
      throw TwilioFlutterException(
          message: "Failed to cancel scheduled SMS", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to cancel scheduled SMS", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to cancel scheduled SMS",
          thrownException: e);
    }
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
    try {
      logger.info("SMS Initiated from [${twilioCreds.messagingServiceSid}]");
      return await _smsRepository.sendSms(
          toNumber: toNumber,
          messageBody: messageBody,
          twilioCreds: twilioCreds,
          fromNumber: fromNumber,
          mediaUrl: mediaUrl,
          statusCallback: statusCallback,
          validityPeriod: validityPeriod);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Send SMS via messaging service", e, st);
      throw TwilioFlutterException(
          message: "Failed to Send SMS", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe(
          "Unknown Error: Failed to Send SMS via messaging service", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Send SMS", thrownException: e);
    }
  }
}
