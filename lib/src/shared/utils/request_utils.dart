import 'dart:convert';

class RequestUtils {
  static const String _messagesBaseUri = "https://api.twilio.com";
  static const String _messagesVersion = '2010-04-01';
  static const String _verifyVersion = 'v2';
  static const String _verifyBaseUri = "https://verify.twilio.com";
  static const String _lookupBaseUri = "https://lookups.twilio.com";
  static const String _lookupVersion = 'v2';
  static const String _messagingBaseUri = "https://messaging.twilio.com";
  static const String _messagingVersion = 'v1';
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

  static String generateCancelVerifyUrl(
      String verificationServiceId, String verificationSid) {
    final encodedServiceId = Uri.encodeComponent(verificationServiceId);
    final encodedVerificationSid = Uri.encodeComponent(verificationSid);
    return '$_verifyBaseUri/$_verifyVersion/Services/$encodedServiceId/Verifications/$encodedVerificationSid';
  }

  static String generateSmsListUrl(
    String accountSid,
    String pageSize, {
    String? to,
    String? from,
    String? dateSent,
    String? pageToken,
  }) {
    final params = <String, String>{'PageSize': pageSize};
    if (to != null && to.isNotEmpty) params['To'] = to;
    if (from != null && from.isNotEmpty) params['From'] = from;
    if (dateSent != null && dateSent.isNotEmpty) params['DateSent'] = dateSent;
    if (pageToken != null && pageToken.isNotEmpty) {
      params['PageToken'] = pageToken;
    }
    return Uri.parse(generateMessagesUrl(accountSid))
        .replace(queryParameters: params)
        .toString();
  }

  static String generateSpecificSmsUrl(String accountSid, String messageSid) {
    final encodedAccountSid = Uri.encodeComponent(accountSid);
    final encodedMessageSid = Uri.encodeComponent(messageSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccountSid/Messages/$encodedMessageSid.json';
  }

  static String generateLookupUrl(
    String phoneNumber, {
    List<String>? fields,
    String? countryCode,
  }) {
    final encodedNumber = Uri.encodeComponent(phoneNumber);
    final base = '$_lookupBaseUri/$_lookupVersion/PhoneNumbers/$encodedNumber';
    final params = <String, String>{};
    if (fields != null && fields.isNotEmpty) {
      params['Fields'] = fields.join(',');
    }
    if (countryCode != null && countryCode.isNotEmpty) {
      params['CountryCode'] = countryCode;
    }
    if (params.isEmpty) return base;
    return Uri.parse(base).replace(queryParameters: params).toString();
  }

  static String generateMessagingServicesUrl({String? pageSize}) {
    final base = '$_messagingBaseUri/$_messagingVersion/Services';
    if (pageSize != null && pageSize.isNotEmpty) {
      return Uri.parse(base)
          .replace(queryParameters: {'PageSize': pageSize}).toString();
    }
    return base;
  }

  static String generateSpecificMessagingServiceUrl(String serviceSid) {
    final encodedSid = Uri.encodeComponent(serviceSid);
    return '$_messagingBaseUri/$_messagingVersion/Services/$encodedSid';
  }

  static String generateMessagingServicePhoneNumbersUrl(String serviceSid,
      {String? pageSize}) {
    final base =
        '${generateSpecificMessagingServiceUrl(serviceSid)}/PhoneNumbers';
    if (pageSize != null && pageSize.isNotEmpty) {
      return Uri.parse(base)
          .replace(queryParameters: {'PageSize': pageSize}).toString();
    }
    return base;
  }

  static String generateSpecificMessagingServicePhoneNumberUrl(
      String serviceSid, String phoneNumberSid) {
    final encodedPhoneSid = Uri.encodeComponent(phoneNumberSid);
    return '${generateSpecificMessagingServiceUrl(serviceSid)}/PhoneNumbers/$encodedPhoneSid';
  }

  static String generateMessagingServiceAlphaSendersUrl(String serviceSid,
      {String? pageSize}) {
    final base =
        '${generateSpecificMessagingServiceUrl(serviceSid)}/AlphaSenders';
    if (pageSize != null && pageSize.isNotEmpty) {
      return Uri.parse(base)
          .replace(queryParameters: {'PageSize': pageSize}).toString();
    }
    return base;
  }

  static String generateSpecificMessagingServiceAlphaSenderUrl(
      String serviceSid, String alphaSenderSid) {
    final encodedAlphaSid = Uri.encodeComponent(alphaSenderSid);
    return '${generateSpecificMessagingServiceUrl(serviceSid)}/AlphaSenders/$encodedAlphaSid';
  }

  static String generateCallsUrl(
    String accountSid, {
    String? pageSize,
    String? to,
    String? from,
    String? status,
  }) {
    final encodedSid = Uri.encodeComponent(accountSid);
    final base =
        '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedSid/Calls.json';
    final params = <String, String>{};
    if (pageSize != null && pageSize.isNotEmpty) params['PageSize'] = pageSize;
    if (to != null && to.isNotEmpty) params['To'] = to;
    if (from != null && from.isNotEmpty) params['From'] = from;
    if (status != null && status.isNotEmpty) params['Status'] = status;
    if (params.isEmpty) return base;
    return Uri.parse(base).replace(queryParameters: params).toString();
  }

  static String generateSpecificCallUrl(String accountSid, String callSid) {
    final encodedAccountSid = Uri.encodeComponent(accountSid);
    final encodedCallSid = Uri.encodeComponent(callSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccountSid/Calls/$encodedCallSid.json';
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
