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
    required String subject,
    String? textBody,
    String? htmlBody,
    String? fromName,
    String? toName,
  }) async {
    final toObj = <String, String>{'email': toEmail};
    if (toName != null && toName.isNotEmpty) {
      toObj['name'] = toName;
    }

    final fromObj = <String, String>{'email': fromEmail};
    if (fromName != null && fromName.isNotEmpty) {
      fromObj['name'] = fromName;
    }

    final content = <Map<String, String>>[];
    if (textBody != null && textBody.isNotEmpty) {
      content.add({'type': 'text/plain', 'value': textBody});
    }
    if (htmlBody != null && htmlBody.isNotEmpty) {
      content.add({'type': 'text/html', 'value': htmlBody});
    }

    final payload = <String, dynamic>{
      'personalizations': [
        {
          'to': [toObj]
        }
      ],
      'from': fromObj,
      'subject': subject,
      'content': content,
    };

    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSendGridEmailUrl(),
      headers: headers,
      body: jsonEncode(payload),
      requestType: RequestType.POST,
    );
    logger.info("Email request sent");
    return handleRequest(response: response, requestType: RequestType.POST);
  }
}
