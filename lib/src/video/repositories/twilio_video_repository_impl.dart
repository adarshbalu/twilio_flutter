import 'dart:convert';

import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/video/repositories/twilio_video_repository.dart';

class TwilioVideoRepositoryImpl extends TwilioVideoRepository {
  @override
  Future<TwilioResponse> createRoom({
    required Map<String, String> headers,
    String? uniqueName,
    String? type,
    bool? recordParticipantsOnConnect,
    int? maxParticipants,
    String? statusCallback,
  }) {
    final body = <String, String>{};
    if (uniqueName != null && uniqueName.isNotEmpty) {
      body['UniqueName'] = uniqueName;
    }
    if (type != null && type.isNotEmpty) body['Type'] = type;
    if (recordParticipantsOnConnect != null) {
      body['RecordParticipantsOnConnect'] =
          recordParticipantsOnConnect.toString();
    }
    if (maxParticipants != null) {
      body['MaxParticipants'] = maxParticipants.toString();
    }
    if (statusCallback != null && statusCallback.isNotEmpty) {
      body['StatusCallback'] = statusCallback;
    }
    return sendRequest(
      url: RequestUtils.generateVideoRoomsUrl(),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> listRooms({
    required Map<String, String> headers,
    String? status,
    String? uniqueName,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateVideoRoomsUrl(
          status: status,
          uniqueName: uniqueName,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getRoom({
    required Map<String, String> headers,
    required String roomSidOrName,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificVideoRoomUrl(roomSidOrName),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> completeRoom({
    required Map<String, String> headers,
    required String roomSidOrName,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificVideoRoomUrl(roomSidOrName),
        headers: headers,
        body: {'Status': 'completed'},
        requestType: RequestType.POST,
      );

  @override
  Future<TwilioResponse> listParticipants({
    required Map<String, String> headers,
    required String roomSidOrName,
    String? status,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateVideoParticipantsUrl(
          roomSidOrName,
          status: status,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getParticipant({
    required Map<String, String> headers,
    required String roomSidOrName,
    required String participantSidOrIdentity,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificVideoParticipantUrl(
          roomSidOrName,
          participantSidOrIdentity,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> disconnectParticipant({
    required Map<String, String> headers,
    required String roomSidOrName,
    required String participantSidOrIdentity,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificVideoParticipantUrl(
          roomSidOrName,
          participantSidOrIdentity,
        ),
        headers: headers,
        body: {'Status': 'disconnected'},
        requestType: RequestType.POST,
      );

  @override
  Future<TwilioResponse> listRecordings({
    required Map<String, String> headers,
    String? status,
    String? groupingSid,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateVideoRecordingsUrl(
          status: status,
          groupingSid: groupingSid,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getRecording({
    required Map<String, String> headers,
    required String recordingSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificVideoRecordingUrl(recordingSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> deleteRecording({
    required Map<String, String> headers,
    required String recordingSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificVideoRecordingUrl(recordingSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> createComposition({
    required Map<String, String> headers,
    required String roomSid,
    List<String>? audioSources,
    Map<String, dynamic>? videoLayout,
    String? format,
    String? statusCallback,
  }) {
    final body = <String, String>{'RoomSid': roomSid};
    if (audioSources != null && audioSources.isNotEmpty) {
      body['AudioSources'] = audioSources.join(',');
    }
    if (videoLayout != null && videoLayout.isNotEmpty) {
      body['VideoLayout'] = jsonEncode(videoLayout);
    }
    if (format != null && format.isNotEmpty) body['Format'] = format;
    if (statusCallback != null && statusCallback.isNotEmpty) {
      body['StatusCallback'] = statusCallback;
    }
    return sendRequest(
      url: RequestUtils.generateVideoCompositionsUrl(),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> listCompositions({
    required Map<String, String> headers,
    String? roomSid,
    String? status,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateVideoCompositionsUrl(
          roomSid: roomSid,
          status: status,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getComposition({
    required Map<String, String> headers,
    required String compositionSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificVideoCompositionUrl(compositionSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> deleteComposition({
    required Map<String, String> headers,
    required String compositionSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificVideoCompositionUrl(compositionSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );
}
