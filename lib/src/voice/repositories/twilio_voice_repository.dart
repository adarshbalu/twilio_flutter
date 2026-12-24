import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioVoiceRepository extends NetworkRepository {
  Future<TwilioResponse> makeCall({
    required TwilioCreds twilioCreds,
    required String toNumber,
    String? fromNumber,
    String? twiml,
    String? url,
    String? statusCallback,
  });

  Future<TwilioResponse> getCall({
    required TwilioCreds twilioCreds,
    required String callSid,
  });

  Future<TwilioResponse> getCallList({
    required TwilioCreds twilioCreds,
    String? pageSize,
    String? to,
    String? from,
    String? status,
  });

  Future<TwilioResponse> updateCall({
    required TwilioCreds twilioCreds,
    required String callSid,
    String? status,
    String? twiml,
    String? url,
  });
}
