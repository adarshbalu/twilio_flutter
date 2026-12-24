import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/http_call_guard.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/video/repositories/twilio_video_repository.dart';

/// Client for Twilio Programmable Video REST API (`https://video.twilio.com/v1`).
class TwilioVideo {
  late final Map<String, String> _headers;
  late final TwilioVideoRepository _repo;

  /// Creates a [TwilioVideo] client with [accountSid] and [authToken].
  TwilioVideo({required String accountSid, required String authToken}) {
    registerServices();
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _repo = locator.get<TwilioVideoRepository>(
        instanceName: "TwilioVideoRepositoryImpl");
  }

  /// Creates a Video Room.
  Future<TwilioResponse> createRoom({
    String? uniqueName,
    String? type,
    bool? recordParticipantsOnConnect,
    int? maxParticipants,
    String? statusCallback,
  }) =>
      guardHttpCall(
        () => _repo.createRoom(
          headers: _headers,
          uniqueName: uniqueName,
          type: type,
          recordParticipantsOnConnect: recordParticipantsOnConnect,
          maxParticipants: maxParticipants,
          statusCallback: statusCallback,
        ),
        'Failed to create Video room',
      );

  /// Lists Video Rooms filtered by [status] or [uniqueName].
  Future<TwilioResponse> listRooms({
    String? status,
    String? uniqueName,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listRooms(
          headers: _headers,
          status: status,
          uniqueName: uniqueName,
          pageSize: pageSize,
        ),
        'Failed to list Video rooms',
      );

  /// Fetches a Video Room by SID or unique name.
  Future<TwilioResponse> getRoom(String roomSidOrName) => guardHttpCall(
        () => _repo.getRoom(headers: _headers, roomSidOrName: roomSidOrName),
        'Failed to fetch Video room',
      );

  /// Marks an in-progress Video Room as `'completed'`.
  Future<TwilioResponse> completeRoom(String roomSidOrName) => guardHttpCall(
        () =>
            _repo.completeRoom(headers: _headers, roomSidOrName: roomSidOrName),
        'Failed to complete Video room',
      );

  /// Lists participants in [roomSidOrName].
  Future<TwilioResponse> listParticipants(
    String roomSidOrName, {
    String? status,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listParticipants(
          headers: _headers,
          roomSidOrName: roomSidOrName,
          status: status,
          pageSize: pageSize,
        ),
        'Failed to list Video participants',
      );

  /// Fetches a participant in [roomSidOrName].
  Future<TwilioResponse> getParticipant({
    required String roomSidOrName,
    required String participantSidOrIdentity,
  }) =>
      guardHttpCall(
        () => _repo.getParticipant(
          headers: _headers,
          roomSidOrName: roomSidOrName,
          participantSidOrIdentity: participantSidOrIdentity,
        ),
        'Failed to fetch Video participant',
      );

  /// Disconnects a connected participant from [roomSidOrName].
  Future<TwilioResponse> disconnectParticipant({
    required String roomSidOrName,
    required String participantSidOrIdentity,
  }) =>
      guardHttpCall(
        () => _repo.disconnectParticipant(
          headers: _headers,
          roomSidOrName: roomSidOrName,
          participantSidOrIdentity: participantSidOrIdentity,
        ),
        'Failed to disconnect Video participant',
      );

  /// Lists Video Recordings.
  Future<TwilioResponse> listRecordings({
    String? status,
    String? groupingSid,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listRecordings(
          headers: _headers,
          status: status,
          groupingSid: groupingSid,
          pageSize: pageSize,
        ),
        'Failed to list Video recordings',
      );

  /// Fetches a Video Recording by [recordingSid].
  Future<TwilioResponse> getRecording(String recordingSid) => guardHttpCall(
        () => _repo.getRecording(headers: _headers, recordingSid: recordingSid),
        'Failed to fetch Video recording',
      );

  /// Deletes a Video Recording by [recordingSid].
  Future<TwilioResponse> deleteRecording(String recordingSid) => guardHttpCall(
        () => _repo.deleteRecording(
            headers: _headers, recordingSid: recordingSid),
        'Failed to delete Video recording',
      );

  /// Creates a Video Composition for [roomSid].
  Future<TwilioResponse> createComposition({
    required String roomSid,
    List<String>? audioSources,
    Map<String, dynamic>? videoLayout,
    String? format,
    String? statusCallback,
  }) =>
      guardHttpCall(
        () => _repo.createComposition(
          headers: _headers,
          roomSid: roomSid,
          audioSources: audioSources,
          videoLayout: videoLayout,
          format: format,
          statusCallback: statusCallback,
        ),
        'Failed to create Video composition',
      );

  /// Lists Video Compositions.
  Future<TwilioResponse> listCompositions({
    String? roomSid,
    String? status,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listCompositions(
          headers: _headers,
          roomSid: roomSid,
          status: status,
          pageSize: pageSize,
        ),
        'Failed to list Video compositions',
      );

  /// Fetches a Video Composition by [compositionSid].
  Future<TwilioResponse> getComposition(String compositionSid) => guardHttpCall(
        () => _repo.getComposition(
            headers: _headers, compositionSid: compositionSid),
        'Failed to fetch Video composition',
      );

  /// Deletes a Video Composition by [compositionSid].
  Future<TwilioResponse> deleteComposition(String compositionSid) =>
      guardHttpCall(
        () => _repo.deleteComposition(
            headers: _headers, compositionSid: compositionSid),
        'Failed to delete Video composition',
      );
}
