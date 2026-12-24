import 'package:twilio_flutter/src/email/repositories/twilio_email_repository.dart';
import 'package:twilio_flutter/src/email/services/twilio_email_service.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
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
}
