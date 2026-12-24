import 'package:twilio_flutter/src/conversations/repositories/twilio_conversations_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

/// Client for Twilio Conversations API (`https://conversations.twilio.com/v1`).
class TwilioConversations {
  late final Map<String, String> _headers;
  late final TwilioConversationsRepository _repo;

  /// Creates a [TwilioConversations] client with [accountSid] and [authToken].
  TwilioConversations({required String accountSid, required String authToken}) {
    registerServices();
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _repo = locator.get<TwilioConversationsRepository>(
        instanceName: "TwilioConversationsRepositoryImpl");
  }

  /// Creates a new conversation.
  Future<TwilioResponse> createConversation({
    String? friendlyName,
    String? uniqueName,
  }) async {
    try {
      return await _repo.createConversation(
        headers: _headers,
        friendlyName: friendlyName,
        uniqueName: uniqueName,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to create conversation', thrownException: e);
    }
  }

  /// Lists conversations.
  Future<TwilioResponse> listConversations({String? pageSize}) async {
    try {
      return await _repo.listConversations(
          headers: _headers, pageSize: pageSize);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list conversations', thrownException: e);
    }
  }

  /// Fetches a conversation by [conversationSid].
  Future<TwilioResponse> getConversation(String conversationSid) async {
    try {
      return await _repo.getConversation(
          headers: _headers, conversationSid: conversationSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch conversation', thrownException: e);
    }
  }

  /// Updates a conversation's [friendlyName] or [uniqueName].
  Future<TwilioResponse> updateConversation({
    required String conversationSid,
    String? friendlyName,
    String? uniqueName,
  }) async {
    try {
      return await _repo.updateConversation(
        headers: _headers,
        conversationSid: conversationSid,
        friendlyName: friendlyName,
        uniqueName: uniqueName,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to update conversation', thrownException: e);
    }
  }

  /// Deletes a conversation by [conversationSid].
  Future<TwilioResponse> deleteConversation(String conversationSid) async {
    try {
      return await _repo.deleteConversation(
          headers: _headers, conversationSid: conversationSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete conversation', thrownException: e);
    }
  }

  /// Adds a chat ([identity]) or SMS/WhatsApp ([messagingBindingAddress]) participant.
  Future<TwilioResponse> addParticipant({
    required String conversationSid,
    String? identity,
    String? messagingBindingAddress,
    String? messagingBindingProxyAddress,
  }) async {
    try {
      return await _repo.addParticipant(
        headers: _headers,
        conversationSid: conversationSid,
        identity: identity,
        messagingBindingAddress: messagingBindingAddress,
        messagingBindingProxyAddress: messagingBindingProxyAddress,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to add participant', thrownException: e);
    }
  }

  /// Lists participants in [conversationSid].
  Future<TwilioResponse> listParticipants(String conversationSid,
      {String? pageSize}) async {
    try {
      return await _repo.listParticipants(
        headers: _headers,
        conversationSid: conversationSid,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list participants', thrownException: e);
    }
  }

  /// Removes a participant ([participantSid]) from [conversationSid].
  Future<TwilioResponse> removeParticipant({
    required String conversationSid,
    required String participantSid,
  }) async {
    try {
      return await _repo.removeParticipant(
        headers: _headers,
        conversationSid: conversationSid,
        participantSid: participantSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to remove participant', thrownException: e);
    }
  }

  /// Sends a message to [conversationSid].
  Future<TwilioResponse> sendMessage({
    required String conversationSid,
    String? author,
    String? body,
  }) async {
    try {
      return await _repo.sendMessage(
        headers: _headers,
        conversationSid: conversationSid,
        author: author,
        body: body,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to send conversation message', thrownException: e);
    }
  }

  /// Lists messages in [conversationSid].
  Future<TwilioResponse> listMessages(String conversationSid,
      {String? pageSize}) async {
    try {
      return await _repo.listMessages(
        headers: _headers,
        conversationSid: conversationSid,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list conversation messages', thrownException: e);
    }
  }

  /// Deletes a message ([messageSid]) from [conversationSid].
  Future<TwilioResponse> deleteMessage({
    required String conversationSid,
    required String messageSid,
  }) async {
    try {
      return await _repo.deleteMessage(
        headers: _headers,
        conversationSid: conversationSid,
        messageSid: messageSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete conversation message', thrownException: e);
    }
  }
}
