import 'package:twilio_flutter/src/email/services/twilio_email_service.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

/// Twilio SendGrid Email client for sending transactional emails via
/// `https://api.sendgrid.com/v3/mail/send`.
class TwilioEmail {
  late final Map<String, String> _headers;
  late final TwilioEmailService _emailService;

  /// Creates a [TwilioEmail] object with your SendGrid [apiKey].
  TwilioEmail({required String apiKey}) {
    registerServices();
    _headers = RequestUtils.generateBearerJsonHeaders(apiKey);
    _emailService =
        locator.get<TwilioEmailService>(instanceName: "TwilioEmailServiceImpl");
  }

  /// Sends an email via Twilio SendGrid.
  ///
  /// Either [templateId] or at least one of [textBody] or [htmlBody] must be provided.
  /// Supports optional [cc], [bcc], [replyTo], [attachments], and
  /// SendGrid Dynamic Templates ([templateId], [dynamicTemplateData]).
  /// Returns [TwilioResponse] with `responseCode == 202` and
  /// `ResponseState.SUCCESS` when accepted by SendGrid.
  Future<TwilioResponse> sendEmail({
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
    return await _emailService.sendEmail(
      headers: _headers,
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
  }

  /// Creates or updates SendGrid Marketing Contacts (`PUT /v3/marketing/contacts`).
  Future<TwilioResponse> upsertContacts({
    required List<Map<String, dynamic>> contacts,
    List<String>? listIds,
  }) =>
      _emailService.upsertContacts(
        headers: _headers,
        contacts: contacts,
        listIds: listIds,
      );

  /// Searches SendGrid Marketing Contacts using SGQL [query].
  Future<TwilioResponse> searchContacts(String query) =>
      _emailService.searchContacts(headers: _headers, query: query);

  /// Deletes SendGrid Marketing Contacts by [contactIds].
  Future<TwilioResponse> deleteContacts(List<String> contactIds) =>
      _emailService.deleteContacts(headers: _headers, contactIds: contactIds);

  /// Creates a SendGrid Marketing List.
  Future<TwilioResponse> createList(String name) =>
      _emailService.createList(headers: _headers, name: name);

  /// Lists SendGrid Marketing Lists.
  Future<TwilioResponse> listLists({String? pageSize}) =>
      _emailService.listLists(headers: _headers, pageSize: pageSize);

  /// Deletes a SendGrid Marketing List by [listId].
  Future<TwilioResponse> deleteList(String listId) =>
      _emailService.deleteList(headers: _headers, listId: listId);

  /// Lists SendGrid Email Templates (`generations` e.g. `'dynamic'`).
  Future<TwilioResponse> listTemplates({String? generations}) =>
      _emailService.listTemplates(headers: _headers, generations: generations);

  /// Fetches a SendGrid Email Template by [templateId].
  Future<TwilioResponse> getTemplate(String templateId) =>
      _emailService.getTemplate(headers: _headers, templateId: templateId);

  /// Lists SendGrid Bounces.
  Future<TwilioResponse> listBounces() =>
      _emailService.listBounces(headers: _headers);

  /// Removes an [email] from SendGrid Bounces.
  Future<TwilioResponse> deleteBounce(String email) =>
      _emailService.deleteBounce(headers: _headers, email: email);

  /// Lists SendGrid Global Unsubscribes.
  Future<TwilioResponse> listGlobalUnsubscribes() =>
      _emailService.listGlobalUnsubscribes(headers: _headers);

  /// Adds [recipientEmails] to SendGrid Global Unsubscribes.
  Future<TwilioResponse> addGlobalUnsubscribes(List<String> recipientEmails) =>
      _emailService.addGlobalUnsubscribes(
          headers: _headers, recipientEmails: recipientEmails);

  /// Removes an [email] from SendGrid Global Unsubscribes.
  Future<TwilioResponse> deleteGlobalUnsubscribe(String email) =>
      _emailService.deleteGlobalUnsubscribe(headers: _headers, email: email);
}
