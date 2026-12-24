import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/voice/repositories/twilio_voice_repository.dart';

class TwilioVoiceRepositoryImpl extends TwilioVoiceRepository {
  final logger = LogHelper(className: 'TwilioVoiceRepositoryImpl');

  @override
  Future<TwilioResponse> makeCall({
    required TwilioCreds twilioCreds,
    required String toNumber,
    String? fromNumber,
    String? twiml,
    String? url,
    String? statusCallback,
  }) async {
    final body = <String, String>{
      'To': toNumber,
      'From': fromNumber ?? twilioCreds.twilioNumber,
    };
    if (twiml != null && twiml.isNotEmpty) {
      body['Twiml'] = twiml;
    }
    if (url != null && url.isNotEmpty) {
      body['Url'] = url;
    }
    if (statusCallback != null && statusCallback.isNotEmpty) {
      body['StatusCallback'] = statusCallback;
    }
    final requestUrl =
        RequestUtils.generateCallsUrl(twilioCreds.effectiveAccountSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      body: body,
      requestType: RequestType.POST,
    );
    logger.info("Voice call initiated");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> getCall({
    required TwilioCreds twilioCreds,
    required String callSid,
  }) async {
    final requestUrl = RequestUtils.generateSpecificCallUrl(
        twilioCreds.effectiveAccountSid, callSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      requestType: RequestType.GET,
    );
    logger.info("Fetched call [$callSid]");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getCallList({
    required TwilioCreds twilioCreds,
    String? pageSize,
    String? to,
    String? from,
    String? status,
  }) async {
    final requestUrl = RequestUtils.generateCallsUrl(
      twilioCreds.effectiveAccountSid,
      pageSize: pageSize,
      to: to,
      from: from,
      status: status,
    );
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      requestType: RequestType.GET,
    );
    logger.info("Fetched call list");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateCall({
    required TwilioCreds twilioCreds,
    required String callSid,
    String? status,
    String? twiml,
    String? url,
  }) async {
    final body = <String, String>{};
    if (status != null && status.isNotEmpty) {
      body['Status'] = status;
    }
    if (twiml != null && twiml.isNotEmpty) {
      body['Twiml'] = twiml;
    }
    if (url != null && url.isNotEmpty) {
      body['Url'] = url;
    }
    final requestUrl = RequestUtils.generateSpecificCallUrl(
        twilioCreds.effectiveAccountSid, callSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      body: body,
      requestType: RequestType.POST,
    );
    logger.info("Updated call [$callSid]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listRecordings({
    required TwilioCreds twilioCreds,
    String? callSid,
    String? pageSize,
  }) async {
    final requestUrl = RequestUtils.generateRecordingsUrl(
        twilioCreds.effectiveAccountSid,
        callSid: callSid,
        pageSize: pageSize);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.GET);
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getRecording({
    required TwilioCreds twilioCreds,
    required String recordingSid,
  }) async {
    final requestUrl = RequestUtils.generateSpecificRecordingUrl(
        twilioCreds.effectiveAccountSid, recordingSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.GET);
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> deleteRecording({
    required TwilioCreds twilioCreds,
    required String recordingSid,
  }) async {
    final requestUrl = RequestUtils.generateSpecificRecordingUrl(
        twilioCreds.effectiveAccountSid, recordingSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.DELETE);
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> listTranscriptions({
    required TwilioCreds twilioCreds,
    String? pageSize,
  }) async {
    final requestUrl = RequestUtils.generateTranscriptionsUrl(
        twilioCreds.effectiveAccountSid,
        pageSize: pageSize);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.GET);
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getTranscription({
    required TwilioCreds twilioCreds,
    required String transcriptionSid,
  }) async {
    final requestUrl = RequestUtils.generateSpecificTranscriptionUrl(
        twilioCreds.effectiveAccountSid, transcriptionSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.GET);
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> deleteTranscription({
    required TwilioCreds twilioCreds,
    required String transcriptionSid,
  }) async {
    final requestUrl = RequestUtils.generateSpecificTranscriptionUrl(
        twilioCreds.effectiveAccountSid, transcriptionSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.DELETE);
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> listConferences({
    required TwilioCreds twilioCreds,
    String? friendlyName,
    String? status,
    String? pageSize,
  }) async {
    final requestUrl = RequestUtils.generateConferencesUrl(
        twilioCreds.effectiveAccountSid,
        friendlyName: friendlyName,
        status: status,
        pageSize: pageSize);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.GET);
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getConference({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
  }) async {
    final requestUrl = RequestUtils.generateSpecificConferenceUrl(
        twilioCreds.effectiveAccountSid, conferenceSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.GET);
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateConference({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
    required String status,
  }) async {
    final requestUrl = RequestUtils.generateSpecificConferenceUrl(
        twilioCreds.effectiveAccountSid, conferenceSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      body: {'Status': status},
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listConferenceParticipants({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
    bool? muted,
    bool? hold,
    String? pageSize,
  }) async {
    final requestUrl = RequestUtils.generateConferenceParticipantsUrl(
      twilioCreds.effectiveAccountSid,
      conferenceSid,
      muted: muted,
      hold: hold,
      pageSize: pageSize,
    );
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.GET);
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateConferenceParticipant({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
    required String callSid,
    bool? muted,
    bool? hold,
  }) async {
    final body = <String, String>{};
    if (muted != null) body['Muted'] = muted.toString();
    if (hold != null) body['Hold'] = hold.toString();
    final requestUrl = RequestUtils.generateSpecificConferenceParticipantUrl(
        twilioCreds.effectiveAccountSid, conferenceSid, callSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> kickConferenceParticipant({
    required TwilioCreds twilioCreds,
    required String conferenceSid,
    required String callSid,
  }) async {
    final requestUrl = RequestUtils.generateSpecificConferenceParticipantUrl(
        twilioCreds.effectiveAccountSid, conferenceSid, callSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: requestUrl,
        headers: twilioCreds.headers,
        requestType: RequestType.DELETE);
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }
}
