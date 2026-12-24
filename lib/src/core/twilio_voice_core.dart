import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/voice/repositories/twilio_voice_repository.dart';

/// Client for Twilio Programmable Voice REST API (`/Accounts/{AccountSid}/Calls.json`).
class TwilioVoice {
  late final TwilioCreds _twilioCreds;
  late final TwilioVoiceRepository _voiceRepository;

  /// Creates a [TwilioVoice] client with [accountSid], [authToken], and [twilioNumber].
  /// Pass [subaccountSid] to scope requests to a subaccount.
  TwilioVoice({
    required String accountSid,
    required String authToken,
    required String twilioNumber,
    String? subaccountSid,
  }) {
    registerServices();
    _twilioCreds = TwilioCreds(
      accountSid: accountSid,
      authToken: authToken,
      twilioNumber: twilioNumber,
      subaccountSid: subaccountSid,
    );
    _voiceRepository = locator.get<TwilioVoiceRepository>(
        instanceName: "TwilioVoiceRepositoryImpl");
  }

  /// Updates the default [twilioNumber] used for outbound calls.
  void changeDefaultTwilioNumber(String twilioNumber) {
    _twilioCreds.twilioNumber = twilioNumber;
  }

  /// Initiates an outbound call to [toNumber].
  ///
  /// Either [twiml] or [url] must be provided so Twilio knows how to handle the call.
  Future<TwilioResponse> makeCall({
    required String toNumber,
    String? fromNumber,
    String? twiml,
    String? url,
    String? statusCallback,
  }) async {
    final hasTwiml = twiml != null && twiml.isNotEmpty;
    final hasUrl = url != null && url.isNotEmpty;
    if (!hasTwiml && !hasUrl) {
      throw TwilioFlutterException(
        message: 'Failed to make call',
        thrownException: const FormatException(
            'Either twiml or url must be provided when making a call'),
      );
    }
    try {
      return await _voiceRepository.makeCall(
        twilioCreds: _twilioCreds,
        toNumber: toNumber,
        fromNumber: fromNumber,
        twiml: twiml,
        url: url,
        statusCallback: statusCallback,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to make call', thrownException: e);
    }
  }

  /// Fetches details of a single call resource identified by [callSid].
  Future<TwilioResponse> getCall(String callSid) async {
    try {
      return await _voiceRepository.getCall(
        twilioCreds: _twilioCreds,
        callSid: callSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch call', thrownException: e);
    }
  }

  /// Lists calls associated with the account, with optional filters.
  Future<TwilioResponse> getCallList({
    String? pageSize,
    String? to,
    String? from,
    String? status,
  }) async {
    try {
      return await _voiceRepository.getCallList(
        twilioCreds: _twilioCreds,
        pageSize: pageSize,
        to: to,
        from: from,
        status: status,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list calls', thrownException: e);
    }
  }

  /// Updates an active or queued call (e.g. set [status] to `'completed'` or `'canceled'`,
  /// or redirect with [twiml] / [url]).
  Future<TwilioResponse> updateCall({
    required String callSid,
    String? status,
    String? twiml,
    String? url,
  }) async {
    try {
      return await _voiceRepository.updateCall(
        twilioCreds: _twilioCreds,
        callSid: callSid,
        status: status,
        twiml: twiml,
        url: url,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to update call', thrownException: e);
    }
  }

  /// Lists call recordings, optionally filtered by [callSid].
  Future<TwilioResponse> listRecordings(
      {String? callSid, String? pageSize}) async {
    try {
      return await _voiceRepository.listRecordings(
        twilioCreds: _twilioCreds,
        callSid: callSid,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list recordings', thrownException: e);
    }
  }

  /// Fetches a single recording resource by [recordingSid].
  Future<TwilioResponse> getRecording(String recordingSid) async {
    try {
      return await _voiceRepository.getRecording(
          twilioCreds: _twilioCreds, recordingSid: recordingSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch recording', thrownException: e);
    }
  }

  /// Deletes a recording resource by [recordingSid].
  Future<TwilioResponse> deleteRecording(String recordingSid) async {
    try {
      return await _voiceRepository.deleteRecording(
          twilioCreds: _twilioCreds, recordingSid: recordingSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete recording', thrownException: e);
    }
  }

  /// Lists call transcriptions.
  Future<TwilioResponse> listTranscriptions({String? pageSize}) async {
    try {
      return await _voiceRepository.listTranscriptions(
          twilioCreds: _twilioCreds, pageSize: pageSize);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list transcriptions', thrownException: e);
    }
  }

  /// Fetches a single transcription resource by [transcriptionSid].
  Future<TwilioResponse> getTranscription(String transcriptionSid) async {
    try {
      return await _voiceRepository.getTranscription(
          twilioCreds: _twilioCreds, transcriptionSid: transcriptionSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch transcription', thrownException: e);
    }
  }

  /// Deletes a transcription resource by [transcriptionSid].
  Future<TwilioResponse> deleteTranscription(String transcriptionSid) async {
    try {
      return await _voiceRepository.deleteTranscription(
          twilioCreds: _twilioCreds, transcriptionSid: transcriptionSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete transcription', thrownException: e);
    }
  }

  /// Lists conferences, optionally filtered by [friendlyName] or [status].
  Future<TwilioResponse> listConferences({
    String? friendlyName,
    String? status,
    String? pageSize,
  }) async {
    try {
      return await _voiceRepository.listConferences(
        twilioCreds: _twilioCreds,
        friendlyName: friendlyName,
        status: status,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list conferences', thrownException: e);
    }
  }

  /// Fetches a single conference by [conferenceSid].
  Future<TwilioResponse> getConference(String conferenceSid) async {
    try {
      return await _voiceRepository.getConference(
          twilioCreds: _twilioCreds, conferenceSid: conferenceSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch conference', thrownException: e);
    }
  }

  /// Updates a conference [status] (e.g., `'completed'`).
  Future<TwilioResponse> updateConference({
    required String conferenceSid,
    required String status,
  }) async {
    try {
      return await _voiceRepository.updateConference(
        twilioCreds: _twilioCreds,
        conferenceSid: conferenceSid,
        status: status,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to update conference', thrownException: e);
    }
  }

  /// Lists participants in [conferenceSid].
  Future<TwilioResponse> listConferenceParticipants(
    String conferenceSid, {
    bool? muted,
    bool? hold,
    String? pageSize,
  }) async {
    try {
      return await _voiceRepository.listConferenceParticipants(
        twilioCreds: _twilioCreds,
        conferenceSid: conferenceSid,
        muted: muted,
        hold: hold,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list conference participants',
          thrownException: e);
    }
  }

  /// Mutes/unmutes or holds/unholds a conference participant.
  Future<TwilioResponse> updateConferenceParticipant({
    required String conferenceSid,
    required String callSid,
    bool? muted,
    bool? hold,
  }) async {
    try {
      return await _voiceRepository.updateConferenceParticipant(
        twilioCreds: _twilioCreds,
        conferenceSid: conferenceSid,
        callSid: callSid,
        muted: muted,
        hold: hold,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to update conference participant',
          thrownException: e);
    }
  }

  /// Removes (kicks) a participant ([callSid]) from [conferenceSid].
  Future<TwilioResponse> kickConferenceParticipant({
    required String conferenceSid,
    required String callSid,
  }) async {
    try {
      return await _voiceRepository.kickConferenceParticipant(
        twilioCreds: _twilioCreds,
        conferenceSid: conferenceSid,
        callSid: callSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to remove conference participant',
          thrownException: e);
    }
  }
}
