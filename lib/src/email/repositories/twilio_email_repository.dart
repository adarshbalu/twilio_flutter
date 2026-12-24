import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioEmailRepository extends NetworkRepository {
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
