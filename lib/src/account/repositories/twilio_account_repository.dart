import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioAccountRepository extends NetworkRepository {
  Future<TwilioResponse> createSubaccount({
    required Map<String, String> headers,
    required String friendlyName,
  });

  Future<TwilioResponse> listSubaccounts({
    required Map<String, String> headers,
    String? friendlyName,
    String? status,
    String? pageSize,
  });

  Future<TwilioResponse> getSubaccount({
    required Map<String, String> headers,
    required String sid,
  });

  Future<TwilioResponse> updateSubaccount({
    required Map<String, String> headers,
    required String sid,
    String? friendlyName,
    String? status,
  });

  Future<TwilioResponse> searchAvailableNumbers({
    required Map<String, String> headers,
    required String accountSid,
    required String countryCode,
    String type = 'Local',
    String? areaCode,
    String? contains,
    bool? smsEnabled,
    bool? voiceEnabled,
    String? pageSize,
  });

  Future<TwilioResponse> buyPhoneNumber({
    required Map<String, String> headers,
    required String accountSid,
    String? phoneNumber,
    String? areaCode,
    String? friendlyName,
    String? smsUrl,
    String? voiceUrl,
  });

  Future<TwilioResponse> listIncomingNumbers({
    required Map<String, String> headers,
    required String accountSid,
    String? phoneNumber,
    String? friendlyName,
    String? pageSize,
  });

  Future<TwilioResponse> getIncomingNumber({
    required Map<String, String> headers,
    required String accountSid,
    required String phoneNumberSid,
  });

  Future<TwilioResponse> updateIncomingNumber({
    required Map<String, String> headers,
    required String accountSid,
    required String phoneNumberSid,
    String? friendlyName,
    String? smsUrl,
    String? voiceUrl,
  });

  Future<TwilioResponse> releasePhoneNumber({
    required Map<String, String> headers,
    required String accountSid,
    required String phoneNumberSid,
  });

  Future<TwilioResponse> getUsageRecords({
    required Map<String, String> headers,
    required String accountSid,
    String? category,
    String? startDate,
    String? endDate,
    String? pageSize,
  });
}
