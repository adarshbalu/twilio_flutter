import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_messaging_service_creds.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/whatsapp/repositories/twilio_whatsapp_repository.dart';
import 'package:twilio_flutter/src/whatsapp/services/twilio_whatsapp_service.dart';
import 'package:twilio_flutter/src/whatsapp/validation/twilio_whatsapp_validator.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

import '../../shared/services/service_locator.dart';
import '../../shared/utils/log_helper.dart';

class TwilioWhatsAppServiceImpl extends TwilioWhatsAppService {
  late TwilioWhatsAppRepository _whatsAppRepository;

  TwilioWhatsAppServiceImpl() {
    _whatsAppRepository = locator.get<TwilioWhatsAppRepository>(
        instanceName: "TwilioWhatsAppRepositoryImpl");
  }

  final TwilioWhatsAppValidator _validator = TwilioWhatsAppValidator();
  final logger = LogHelper(className: 'TwilioWhatsAppServiceImpl');

  @override
  Future<TwilioResponse> sendWhatsAppMessage(
      {required String toNumber,
      String? messageBody,
      required TwilioCreds twilioCreds,
      String? fromNumber,
      String? mediaUrl,
      String? contentSid,
      Map<String, dynamic>? contentVariables}) async {
    try {
      logger.info("WhatsApp Message Initiated");
      return await _whatsAppRepository.sendWhatsAppMessage(
          toNumber: toNumber,
          messageBody: messageBody,
          twilioCreds: twilioCreds,
          fromNumber: fromNumber,
          mediaUrl: mediaUrl,
          contentSid: contentSid,
          contentVariables: contentVariables);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Send Whatsapp message", e, st);
      throw TwilioFlutterException(
          message: "Failed to Send Whatsapp message", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to Send Whatsapp message", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Send Whatsapp message",
          thrownException: e);
    }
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
      Map<String, dynamic>? contentVariables}) {
    try {
      _validator.validateDateTime(sendAt);
      logger.info(
          "Scheduled WhatsApp Message Initiated from [${twilioCreds.messagingServiceSid}]");
      return _whatsAppRepository.sendScheduledWhatsAppMessage(
          toNumber: toNumber,
          messageBody: messageBody,
          twilioCreds: twilioCreds,
          sendAt: sendAt,
          fromNumber: fromNumber,
          mediaUrl: mediaUrl,
          contentSid: contentSid,
          contentVariables: contentVariables);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to Send scheduled Whatsapp message", e, st);
      throw TwilioFlutterException(
          message: "Failed to Send scheduled Whatsapp message",
          thrownException: e);
    } on Exception catch (e, st) {
      logger.severe(
          "Unknown Error: Failed to Send scheduled Whatsapp message", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Send scheduled Whatsapp message",
          thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> cancelScheduledWhatsAppMessage(
      {required String messageSid,
      required TwilioMessagingServiceCreds twilioCreds}) async {
    try {
      logger.info(
          "Cancel Scheduled WhatsApp Message initiated for : [$messageSid]");
      return await _whatsAppRepository.cancelScheduledWhatsAppMessage(
          messageSid: messageSid, twilioCreds: twilioCreds);
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to cancel scheduled Whatsapp message", e, st);
      throw TwilioFlutterException(
          message: "Failed to cancel scheduled Whatsapp message",
          thrownException: e);
    } on Exception catch (e, st) {
      logger.severe(
          "Unknown Error: Failed to cancel scheduled Whatsapp message", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to cancel scheduled Whatsapp message",
          thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> sendWhatsApp(
      {required String toNumber,
      String? messageBody,
      required TwilioMessagingServiceCreds twilioCreds,
      String? fromNumber,
      String? mediaUrl,
      String? contentSid,
      Map<String, dynamic>? contentVariables}) {
    try {
      logger.info(
          "WhatsApp Message Initiated from [${twilioCreds.messagingServiceSid}]");
      return _whatsAppRepository.sendWhatsApp(
          toNumber: toNumber,
          messageBody: messageBody,
          twilioCreds: twilioCreds,
          fromNumber: fromNumber,
          mediaUrl: mediaUrl,
          contentSid: contentSid,
          contentVariables: contentVariables);
    } on HttpCallException catch (e, st) {
      logger.warning(
          "Failed to Send Whatsapp message via messaging service", e, st);
      throw TwilioFlutterException(
          message: "Failed to Send Whatsapp message", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe(
          "Unknown Error: Failed to Send Whatsapp message via messaging service",
          e,
          st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to Send Whatsapp message",
          thrownException: e);
    }
  }
}
