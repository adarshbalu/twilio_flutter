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

  Future<TwilioResponse> listRecordings({
    required TwilioCreds twilioCreds,
    String? callSid,
    String? pageSize,
  });

  Future<TwilioResponse> getRecording({
    required TwilioCreds twilioCreds,
    required String recordingSid,
  });

  Future<TwilioResponse> deleteRecording({
    required TwilioCreds twilioCreds,
    required String recordingSid,
  });

  Future<TwilioResponse> listTranscriptions({
    required TwilioCreds twilioCreds,
    String? pageSize,
  });

  Future<TwilioResponse> getTranscription({
    required TwilioCreds twilioCreds,
    required String transcriptionSid,
  });

  Future<TwilioResponse> deleteTranscription({
    required TwilioCreds twilioCreds,
    required String transcriptionSid,
  });

  Future<TwilioResponse> listConferences({
    required TwilioCreds twilioCreds,
    String? friendlyName,
    String? status,
    String? pageSize,
  });

  Future<TwilioResponse> getConference({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
  });

  Future<TwilioResponse> updateConference({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
    required String status,
  });

  Future<TwilioResponse> listConferenceParticipants({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
    bool? muted,
    bool? hold,
    String? pageSize,
  });

  Future<TwilioResponse> updateConferenceParticipant({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
    required String callSid,
    bool? muted,
    bool? hold,
  });

  Future<TwilioResponse> kickConferenceParticipant({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
    required String callSid,
  });
}
