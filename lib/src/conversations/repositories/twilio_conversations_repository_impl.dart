import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/conversations/repositories/twilio_conversations_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioConversationsRepositoryImpl extends TwilioConversationsRepository {
  final logger = LogHelper(className: 'TwilioConversationsRepositoryImpl');

  @override
  Future<TwilioResponse> createConversation({
    required Map<String, String> headers,
    String? friendlyName,
    String? uniqueName,
  }) async {
    final body = <String, String>{};
    if (friendlyName != null && friendlyName.isNotEmpty) {
      body['FriendlyName'] = friendlyName;
    }
    if (uniqueName != null && uniqueName.isNotEmpty) {
      body['UniqueName'] = uniqueName;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateConversationsUrl(),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listConversations({
    required Map<String, String> headers,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateConversationsUrl(pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getConversation({
    required Map<String, String> headers,
    required String conversationSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificConversationUrl(conversationSid),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateConversation({
    required Map<String, String> headers,
    required String conversationSid,
    String? friendlyName,
    String? uniqueName,
  }) async {
    final body = <String, String>{};
    if (friendlyName != null && friendlyName.isNotEmpty) {
      body['FriendlyName'] = friendlyName;
    }
    if (uniqueName != null && uniqueName.isNotEmpty) {
      body['UniqueName'] = uniqueName;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificConversationUrl(conversationSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> deleteConversation({
    required Map<String, String> headers,
    required String conversationSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificConversationUrl(conversationSid),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> addParticipant({
    required Map<String, String> headers,
    required String conversationSid,
    String? identity,
    String? messagingBindingAddress,
    String? messagingBindingProxyAddress,
  }) async {
    final body = <String, String>{};
    if (identity != null && identity.isNotEmpty) {
      body['Identity'] = identity;
    }
    if (messagingBindingAddress != null && messagingBindingAddress.isNotEmpty) {
      body['MessagingBinding.Address'] = messagingBindingAddress;
    }
    if (messagingBindingProxyAddress != null &&
        messagingBindingProxyAddress.isNotEmpty) {
      body['MessagingBinding.ProxyAddress'] = messagingBindingProxyAddress;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateConversationParticipantsUrl(conversationSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listParticipants({
    required Map<String, String> headers,
    required String conversationSid,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateConversationParticipantsUrl(conversationSid,
          pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> removeParticipant({
    required Map<String, String> headers,
    required String conversationSid,
    required String participantSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificConversationParticipantUrl(
          conversationSid, participantSid),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> sendMessage({
    required Map<String, String> headers,
    required String conversationSid,
    String? author,
    String? body,
  }) async {
    final payload = <String, String>{};
    if (author != null && author.isNotEmpty) payload['Author'] = author;
    if (body != null && body.isNotEmpty) payload['Body'] = body;
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateConversationMessagesUrl(conversationSid),
      headers: headers,
      body: payload,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listMessages({
    required Map<String, String> headers,
    required String conversationSid,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateConversationMessagesUrl(conversationSid,
          pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> deleteMessage({
    required Map<String, String> headers,
    required String conversationSid,
    required String messageSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificConversationMessageUrl(
          conversationSid, messageSid),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }
}
