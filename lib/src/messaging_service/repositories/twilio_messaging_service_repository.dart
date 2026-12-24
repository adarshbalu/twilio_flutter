import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioMessagingServiceRepository extends NetworkRepository {
  Future<TwilioResponse> createService({
    required Map<String, String> headers,
    required String friendlyName,
    String? inboundRequestUrl,
    String? statusCallback,
  });

  Future<TwilioResponse> listServices({
    required Map<String, String> headers,
    String? pageSize,
  });

  Future<TwilioResponse> fetchService({
    required Map<String, String> headers,
    required String serviceSid,
  });

  Future<TwilioResponse> updateService({
    required Map<String, String> headers,
    required String serviceSid,
    String? friendlyName,
    String? inboundRequestUrl,
    String? statusCallback,
  });

  Future<TwilioResponse> deleteService({
    required Map<String, String> headers,
    required String serviceSid,
  });

  Future<TwilioResponse> addPhoneNumber({
    required Map<String, String> headers,
    required String serviceSid,
    required String phoneNumberSid,
  });

  Future<TwilioResponse> removePhoneNumber({
    required Map<String, String> headers,
    required String serviceSid,
    required String phoneNumberSid,
  });

  Future<TwilioResponse> listPhoneNumbers({
    required Map<String, String> headers,
    required String serviceSid,
    String? pageSize,
  });

  Future<TwilioResponse> addAlphaSender({
    required Map<String, String> headers,
    required String serviceSid,
    required String alphaSender,
  });

  Future<TwilioResponse> removeAlphaSender({
    required Map<String, String> headers,
    required String serviceSid,
    required String alphaSenderSid,
  });

  Future<TwilioResponse> listAlphaSenders({
    required Map<String, String> headers,
    required String serviceSid,
    String? pageSize,
  });
}
