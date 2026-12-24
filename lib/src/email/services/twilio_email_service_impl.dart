import 'package:twilio_flutter/src/email/repositories/twilio_email_repository.dart';
import 'package:twilio_flutter/src/email/services/twilio_email_service.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/http_call_guard.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';

class TwilioEmailServiceImpl extends TwilioEmailService {
  late final TwilioEmailRepository _emailRepository;
  final logger = LogHelper(className: 'TwilioEmailServiceImpl');

  TwilioEmailServiceImpl() {
    _emailRepository = locator.get<TwilioEmailRepository>(
        instanceName: "TwilioEmailRepositoryImpl");
  }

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
    try {
      final hasText = textBody != null && textBody.isNotEmpty;
      final hasHtml = htmlBody != null && htmlBody.isNotEmpty;
      final hasTemplate = templateId != null && templateId.isNotEmpty;
      if (!hasTemplate && !hasText && !hasHtml) {
        throw const FormatException(
            'Either templateId, textBody, or htmlBody must be provided');
      }
      logger.info("Email sending initiated");
      return await _emailRepository.sendEmail(
        headers: headers,
        fromEmail: fromEmail,
        toEmail: toEmail,
        subject: subject,
        textBody: textBody,
        htmlBody: htmlBody,
        fromName: fromName,
        toName: toName,
        cc: cc,
        bcc: bcc,
        replyTo: replyTo,
        attachments: attachments,
        templateId: templateId,
        dynamicTemplateData: dynamicTemplateData,
      );
    } on HttpCallException catch (e, st) {
      logger.warning("Failed to send email", e, st);
      throw TwilioFlutterException(
          message: "Failed to send email", thrownException: e);
    } on Exception catch (e, st) {
      logger.severe("Unknown Error: Failed to send email", e, st);
      throw TwilioFlutterException(
          message: "Unknown Error: Failed to send email", thrownException: e);
    }
  }

  @override
  Future<TwilioResponse> upsertContacts({
    required Map<String, String> headers,
    required List<Map<String, dynamic>> contacts,
    List<String>? listIds,
  }) =>
      guardHttpCall(
        () => _emailRepository.upsertContacts(
          headers: headers,
          contacts: contacts,
          listIds: listIds,
        ),
        'Failed to upsert SendGrid contacts',
      );

  @override
  Future<TwilioResponse> searchContacts({
    required Map<String, String> headers,
    required String query,
  }) =>
      guardHttpCall(
        () => _emailRepository.searchContacts(headers: headers, query: query),
        'Failed to search SendGrid contacts',
      );

  @override
  Future<TwilioResponse> deleteContacts({
    required Map<String, String> headers,
    required List<String> contactIds,
  }) =>
      guardHttpCall(
        () => _emailRepository.deleteContacts(
            headers: headers, contactIds: contactIds),
        'Failed to delete SendGrid contacts',
      );

  @override
  Future<TwilioResponse> createList({
    required Map<String, String> headers,
    required String name,
  }) =>
      guardHttpCall(
        () => _emailRepository.createList(headers: headers, name: name),
        'Failed to create SendGrid list',
      );

  @override
  Future<TwilioResponse> listLists({
    required Map<String, String> headers,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _emailRepository.listLists(headers: headers, pageSize: pageSize),
        'Failed to list SendGrid lists',
      );

  @override
  Future<TwilioResponse> deleteList({
    required Map<String, String> headers,
    required String listId,
  }) =>
      guardHttpCall(
        () => _emailRepository.deleteList(headers: headers, listId: listId),
        'Failed to delete SendGrid list',
      );

  @override
  Future<TwilioResponse> listTemplates({
    required Map<String, String> headers,
    String? generations,
  }) =>
      guardHttpCall(
        () => _emailRepository.listTemplates(
            headers: headers, generations: generations),
        'Failed to list SendGrid templates',
      );

  @override
  Future<TwilioResponse> getTemplate({
    required Map<String, String> headers,
    required String templateId,
  }) =>
      guardHttpCall(
        () => _emailRepository.getTemplate(
            headers: headers, templateId: templateId),
        'Failed to fetch SendGrid template',
      );

  @override
  Future<TwilioResponse> listBounces({
    required Map<String, String> headers,
  }) =>
      guardHttpCall(
        () => _emailRepository.listBounces(headers: headers),
        'Failed to list SendGrid bounces',
      );

  @override
  Future<TwilioResponse> deleteBounce({
    required Map<String, String> headers,
    required String email,
  }) =>
      guardHttpCall(
        () => _emailRepository.deleteBounce(headers: headers, email: email),
        'Failed to delete SendGrid bounce',
      );

  @override
  Future<TwilioResponse> listGlobalUnsubscribes({
    required Map<String, String> headers,
  }) =>
      guardHttpCall(
        () => _emailRepository.listGlobalUnsubscribes(headers: headers),
        'Failed to list SendGrid global unsubscribes',
      );

  @override
  Future<TwilioResponse> addGlobalUnsubscribes({
    required Map<String, String> headers,
    required List<String> recipientEmails,
  }) =>
      guardHttpCall(
        () => _emailRepository.addGlobalUnsubscribes(
          headers: headers,
          recipientEmails: recipientEmails,
        ),
        'Failed to add SendGrid global unsubscribes',
      );

  @override
  Future<TwilioResponse> deleteGlobalUnsubscribe({
    required Map<String, String> headers,
    required String email,
  }) =>
      guardHttpCall(
        () => _emailRepository.deleteGlobalUnsubscribe(
            headers: headers, email: email),
        'Failed to delete SendGrid global unsubscribe',
      );
}
