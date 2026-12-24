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
}
