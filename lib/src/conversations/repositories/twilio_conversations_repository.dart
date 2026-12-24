import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioConversationsRepository extends NetworkRepository {
  Future<TwilioResponse> createConversation({
    required Map<String, String> headers,
    String? friendlyName,
    String? uniqueName,
  });

  Future<TwilioResponse> listConversations({
    required Map<String, String> headers,
    String? pageSize,
  });

  Future<TwilioResponse> getConversation({
    required Map<String, String> headers,
    required String conversationSid,
  });

  Future<TwilioResponse> updateConversation({
    required Map<String, String> headers,
    required String conversationSid,
    String? friendlyName,
    String? uniqueName,
  });

  Future<TwilioResponse> deleteConversation({
    required Map<String, String> headers,
    required String conversationSid,
  });

  Future<TwilioResponse> addParticipant({
    required Map<String, String> headers,
    required String conversationSid,
    String? identity,
    String? messagingBindingAddress,
    String? messagingBindingProxyAddress,
  });

  Future<TwilioResponse> listParticipants({
    required Map<String, String> headers,
    required String conversationSid,
    String? pageSize,
  });

  Future<TwilioResponse> removeParticipant({
    required Map<String, String> headers,
    required String conversationSid,
    required String participantSid,
  });

  Future<TwilioResponse> sendMessage({
    required Map<String, String> headers,
    required String conversationSid,
    String? author,
    String? body,
  });

  Future<TwilioResponse> listMessages({
    required Map<String, String> headers,
    required String conversationSid,
    String? pageSize,
  });

  Future<TwilioResponse> deleteMessage({
    required Map<String, String> headers,
    required String conversationSid,
    required String messageSid,
  });
}
