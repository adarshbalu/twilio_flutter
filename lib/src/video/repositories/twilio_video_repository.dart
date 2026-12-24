import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioVideoRepository extends NetworkRepository {
  Future<TwilioResponse> createRoom({
    required Map<String, String> headers,
    String? uniqueName,
    String? type,
    bool? recordParticipantsOnConnect,
    int? maxParticipants,
    String? statusCallback,
  });

  Future<TwilioResponse> listRooms({
    required Map<String, String> headers,
    String? status,
    String? uniqueName,
    String? pageSize,
  });

  Future<TwilioResponse> getRoom({
    required Map<String, String> headers,
    required String roomSidOrName,
  });

  Future<TwilioResponse> completeRoom({
    required Map<String, String> headers,
    required String roomSidOrName,
  });

  Future<TwilioResponse> listParticipants({
    required Map<String, String> headers,
    required String roomSidOrName,
    String? status,
    String? pageSize,
  });

  Future<TwilioResponse> getParticipant({
    required Map<String, String> headers,
    required String roomSidOrName,
    required String participantSidOrIdentity,
  });

  Future<TwilioResponse> disconnectParticipant({
    required Map<String, String> headers,
    required String roomSidOrName,
    required String participantSidOrIdentity,
  });

  Future<TwilioResponse> listRecordings({
    required Map<String, String> headers,
    String? status,
    String? groupingSid,
    String? pageSize,
  });

  Future<TwilioResponse> getRecording({
    required Map<String, String> headers,
    required String recordingSid,
  });

  Future<TwilioResponse> deleteRecording({
    required Map<String, String> headers,
    required String recordingSid,
  });

  Future<TwilioResponse> createComposition({
    required Map<String, String> headers,
    required String roomSid,
    List<String>? audioSources,
    Map<String, dynamic>? videoLayout,
    String? format,
    String? statusCallback,
  });

  Future<TwilioResponse> listCompositions({
    required Map<String, String> headers,
    String? roomSid,
    String? status,
    String? pageSize,
  });

  Future<TwilioResponse> getComposition({
    required Map<String, String> headers,
    required String compositionSid,
  });

  Future<TwilioResponse> deleteComposition({
    required Map<String, String> headers,
    required String compositionSid,
  });
}
