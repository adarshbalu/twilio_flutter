import 'dart:convert';

class RequestUtils {
  static const String _messagesBaseUri = "https://api.twilio.com";
  static const String _messagesVersion = '2010-04-01';
  static const String _verifyVersion = 'v2';
  static const String _verifyBaseUri = "https://verify.twilio.com";
  static const String _sendGridEmailUrl =
      "https://api.sendgrid.com/v3/mail/send";

  static String get messagesBaseUri => _messagesBaseUri;

  static String get messagesVersion => _messagesVersion;

  static String generateMessagesUrl(String accountSid) {
    final encodedSid = Uri.encodeComponent(accountSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedSid/Messages.json';
  }

  static String generateCreateVerifyServiceUrl() {
    return '$_verifyBaseUri/$_verifyVersion/Services';
  }

  static String generateSendVerifyCodeUrl(String verificationServiceId) {
    final encodedId = Uri.encodeComponent(verificationServiceId);
    return '$_verifyBaseUri/$_verifyVersion/Services/$encodedId/Verifications';
  }

  static String generateVerifyCodeUrl(String verificationServiceId) {
    final encodedId = Uri.encodeComponent(verificationServiceId);
    return '$_verifyBaseUri/$_verifyVersion/Services/$encodedId/VerificationCheck';
  }

  static String generateSmsListUrl(String accountSid, String pageSize) {
    final encodedPageSize = Uri.encodeQueryComponent(pageSize);
    return '${generateMessagesUrl(accountSid)}?PageSize=$encodedPageSize';
  }

  static String generateSpecificSmsUrl(String accountSid, String messageSid) {
    final encodedAccountSid = Uri.encodeComponent(accountSid);
    final encodedMessageSid = Uri.encodeComponent(messageSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccountSid/Messages/$encodedMessageSid.json';
  }

  static String generateSendGridEmailUrl() {
    return _sendGridEmailUrl;
  }

  static String generateAuthString(String accountSid, String authToken) {
    return '$accountSid:$authToken';
  }

  static Map<String, String> generateHeaderWithBase64(String cred) {
    final bytes = utf8.encode(cred);
    final base64Str = base64.encode(bytes);
    return Map.unmodifiable(
        {'Authorization': 'Basic $base64Str', 'Accept': 'application/json'});
  }

  static Map<String, String> generateBearerJsonHeaders(String apiKey) {
    return Map.unmodifiable({
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    });
  }
}
