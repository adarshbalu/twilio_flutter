import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';

abstract class TwilioEmailService {
  Future<TwilioResponse> sendEmail({
    required Map<String, String> headers,
    required String fromEmail,
    required String toEmail,
    required String subject,
    String? textBody,
    String? htmlBody,
    String? fromName,
    String? toName,
  });
}
