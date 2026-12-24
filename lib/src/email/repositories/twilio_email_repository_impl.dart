import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/email/repositories/twilio_email_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioEmailRepositoryImpl extends TwilioEmailRepository {
  final logger = LogHelper(className: 'TwilioEmailRepositoryImpl');

  @override
  Future<TwilioResponse> sendEmail({
    required Map<String, String> headers,
    required String fromEmail,
    required String toEmail,
    String? subject,
    String? textBody,
    String? htmlBody,
    String? fromName,
    String? toName,
    List<String>? cc,
    List<String>? bcc,
    String? replyTo,
    List<Map<String, dynamic>>? attachments,
    String? templateId,
    Map<String, dynamic>? dynamicTemplateData,
  }) async {
    final toObj = <String, String>{'email': toEmail};
    if (toName != null && toName.isNotEmpty) {
      toObj['name'] = toName;
    }

    final fromObj = <String, String>{'email': fromEmail};
    if (fromName != null && fromName.isNotEmpty) {
      fromObj['name'] = fromName;
    }

    final personalization = <String, dynamic>{
      'to': [toObj],
    };
    if (cc != null && cc.isNotEmpty) {
      personalization['cc'] = cc.map((e) => {'email': e}).toList();
    }
    if (bcc != null && bcc.isNotEmpty) {
      personalization['bcc'] = bcc.map((e) => {'email': e}).toList();
    }
    if (dynamicTemplateData != null && dynamicTemplateData.isNotEmpty) {
      personalization['dynamic_template_data'] = dynamicTemplateData;
    }

    final payload = <String, dynamic>{
      'personalizations': [personalization],
      'from': fromObj,
    };

    if (subject != null && subject.isNotEmpty) {
      payload['subject'] = subject;
    }
    if (replyTo != null && replyTo.isNotEmpty) {
      payload['reply_to'] = {'email': replyTo};
    }
    if (templateId != null && templateId.isNotEmpty) {
      payload['template_id'] = templateId;
    }

    final content = <Map<String, String>>[];
    if (textBody != null && textBody.isNotEmpty) {
      content.add({'type': 'text/plain', 'value': textBody});
    }
    if (htmlBody != null && htmlBody.isNotEmpty) {
      content.add({'type': 'text/html', 'value': htmlBody});
    }
    if (content.isNotEmpty) {
      payload['content'] = content;
    }
    if (attachments != null && attachments.isNotEmpty) {
      payload['attachments'] = attachments;
    }

    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSendGridEmailUrl(),
      headers: headers,
      body: jsonEncode(payload),
      requestType: RequestType.POST,
    );
    logger.info("Email request sent");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> upsertContacts({
    required Map<String, String> headers,
    required List<Map<String, dynamic>> contacts,
    List<String>? listIds,
  }) =>
      sendRequest(
        url: RequestUtils.generateSendGridContactsUrl(),
        headers: headers,
        body: jsonEncode({
          'contacts': contacts,
          if (listIds != null && listIds.isNotEmpty) 'list_ids': listIds,
        }),
        requestType: RequestType.PUT,
      );

  @override
  Future<TwilioResponse> searchContacts({
    required Map<String, String> headers,
    required String query,
  }) =>
      sendRequest(
        url: RequestUtils.generateSendGridContactsSearchUrl(),
        headers: headers,
        body: jsonEncode({'query': query}),
        requestType: RequestType.POST,
      );

  @override
  Future<TwilioResponse> deleteContacts({
    required Map<String, String> headers,
    required List<String> contactIds,
  }) =>
      sendRequest(
        url: RequestUtils.generateSendGridContactsUrl(ids: contactIds),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> createList({
    required Map<String, String> headers,
    required String name,
  }) =>
      sendRequest(
        url: RequestUtils.generateSendGridListsUrl(),
        headers: headers,
        body: jsonEncode({'name': name}),
        requestType: RequestType.POST,
      );

  @override
  Future<TwilioResponse> listLists({
    required Map<String, String> headers,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateSendGridListsUrl(pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> deleteList({
    required Map<String, String> headers,
    required String listId,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificSendGridListUrl(listId),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> listTemplates({
    required Map<String, String> headers,
    String? generations,
  }) =>
      sendRequest(
        url:
            RequestUtils.generateSendGridTemplatesUrl(generations: generations),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getTemplate({
    required Map<String, String> headers,
    required String templateId,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificSendGridTemplateUrl(templateId),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> listBounces({
    required Map<String, String> headers,
  }) =>
      sendRequest(
        url: RequestUtils.generateSendGridBouncesUrl(),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> deleteBounce({
    required Map<String, String> headers,
    required String email,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificSendGridBounceUrl(email),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> listGlobalUnsubscribes({
    required Map<String, String> headers,
  }) =>
      sendRequest(
        url: RequestUtils.generateSendGridGlobalUnsubscribesUrl(),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> addGlobalUnsubscribes({
    required Map<String, String> headers,
    required List<String> recipientEmails,
  }) =>
      sendRequest(
        url: RequestUtils.generateSendGridGlobalUnsubscribesUrl(),
        headers: headers,
        body: jsonEncode({'recipient_emails': recipientEmails}),
        requestType: RequestType.POST,
      );

  @override
  Future<TwilioResponse> deleteGlobalUnsubscribe({
    required Map<String, String> headers,
    required String email,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificSendGridGlobalUnsubscribeUrl(email),
        headers: headers,
        requestType: RequestType.DELETE,
      );
}
