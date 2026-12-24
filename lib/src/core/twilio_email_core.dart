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
    _emailService = locator.get<TwilioEmailService>(
        instanceName: "TwilioEmailServiceImpl");
  }

  /// Sends an email via Twilio SendGrid.
  ///
  /// At least one of [textBody] or [htmlBody] must be provided.
  /// Returns [TwilioResponse] with `responseCode == 202` and
  /// `ResponseState.SUCCESS` when accepted by SendGrid.
  Future<TwilioResponse> sendEmail({
    required String fromEmail,
    required String toEmail,
    required String subject,
    String? textBody,
    String? htmlBody,
    String? fromName,
    String? toName,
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
    );
  }
}
