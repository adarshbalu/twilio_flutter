import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioEmailRepository extends NetworkRepository {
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
  });

  Future<TwilioResponse> upsertContacts({
    required Map<String, String> headers,
    required List<Map<String, dynamic>> contacts,
    List<String>? listIds,
  });

  Future<TwilioResponse> searchContacts({
    required Map<String, String> headers,
    required String query,
  });

  Future<TwilioResponse> deleteContacts({
    required Map<String, String> headers,
    required List<String> contactIds,
  });

  Future<TwilioResponse> createList({
    required Map<String, String> headers,
    required String name,
  });

  Future<TwilioResponse> listLists({
    required Map<String, String> headers,
    String? pageSize,
  });

  Future<TwilioResponse> deleteList({
    required Map<String, String> headers,
    required String listId,
  });

  Future<TwilioResponse> listTemplates({
    required Map<String, String> headers,
    String? generations,
  });

  Future<TwilioResponse> getTemplate({
    required Map<String, String> headers,
    required String templateId,
  });

  Future<TwilioResponse> listBounces({
    required Map<String, String> headers,
  });

  Future<TwilioResponse> deleteBounce({
    required Map<String, String> headers,
    required String email,
  });

  Future<TwilioResponse> listGlobalUnsubscribes({
    required Map<String, String> headers,
  });

  Future<TwilioResponse> addGlobalUnsubscribes({
    required Map<String, String> headers,
    required List<String> recipientEmails,
  });

  Future<TwilioResponse> deleteGlobalUnsubscribe({
    required Map<String, String> headers,
    required String email,
  });
}
