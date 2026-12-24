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
  static const String _contentBaseUri = "https://content.twilio.com";
  static const String _contentVersion = 'v1';
  static const String _conversationsBaseUri =
      "https://conversations.twilio.com";
  static const String _conversationsVersion = 'v1';
  static const String _studioBaseUri = "https://studio.twilio.com";
  static const String _studioVersion = 'v2';
  static const String _syncBaseUri = "https://sync.twilio.com";
  static const String _syncVersion = 'v1';
  static const String _sendGridEmailUrl =
      "https://api.sendgrid.com/v3/mail/send";

  static String _withQuery(String base, Map<String, String?> params) {
    final filtered = <String, String>{};
    params.forEach((key, value) {
      if (value != null && value.isNotEmpty) {
        filtered[key] = value;
      }
    });
    if (filtered.isEmpty) return base;
    return Uri.parse(base).replace(queryParameters: filtered).toString();
  }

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

  static String generateMessageMediaUrl(String accountSid, String messageSid,
      {String? pageSize}) {
    final encodedAccountSid = Uri.encodeComponent(accountSid);
    final encodedMessageSid = Uri.encodeComponent(messageSid);
    return _withQuery(
      '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccountSid/Messages/$encodedMessageSid/Media.json',
      {'PageSize': pageSize},
    );
  }

  static String generateSpecificMessageMediaUrl(
      String accountSid, String messageSid, String mediaSid) {
    final encodedAccountSid = Uri.encodeComponent(accountSid);
    final encodedMessageSid = Uri.encodeComponent(messageSid);
    final encodedMediaSid = Uri.encodeComponent(mediaSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccountSid/Messages/$encodedMessageSid/Media/$encodedMediaSid.json';
  }

  static String generateMessageFeedbackUrl(
      String accountSid, String messageSid) {
    final encodedAccountSid = Uri.encodeComponent(accountSid);
    final encodedMessageSid = Uri.encodeComponent(messageSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccountSid/Messages/$encodedMessageSid/Feedback.json';
  }

  static String generateContentUrl({String? pageSize}) {
    return _withQuery('$_contentBaseUri/$_contentVersion/Content', {
      'PageSize': pageSize,
    });
  }

  static String generateSpecificContentUrl(String contentSid) {
    final encodedSid = Uri.encodeComponent(contentSid);
    return '$_contentBaseUri/$_contentVersion/Content/$encodedSid';
  }

  static String generateConversationsUrl({String? pageSize}) {
    return _withQuery(
        '$_conversationsBaseUri/$_conversationsVersion/Conversations',
        {'PageSize': pageSize});
  }

  static String generateSpecificConversationUrl(String conversationSid) {
    final encodedSid = Uri.encodeComponent(conversationSid);
    return '$_conversationsBaseUri/$_conversationsVersion/Conversations/$encodedSid';
  }

  static String generateConversationParticipantsUrl(String conversationSid,
      {String? pageSize}) {
    return _withQuery(
      '${generateSpecificConversationUrl(conversationSid)}/Participants',
      {'PageSize': pageSize},
    );
  }

  static String generateSpecificConversationParticipantUrl(
      String conversationSid, String participantSid) {
    final encodedParticipant = Uri.encodeComponent(participantSid);
    return '${generateSpecificConversationUrl(conversationSid)}/Participants/$encodedParticipant';
  }

  static String generateConversationMessagesUrl(String conversationSid,
      {String? pageSize}) {
    return _withQuery(
      '${generateSpecificConversationUrl(conversationSid)}/Messages',
      {'PageSize': pageSize},
    );
  }

  static String generateSpecificConversationMessageUrl(
      String conversationSid, String messageSid) {
    final encodedMsg = Uri.encodeComponent(messageSid);
    return '${generateSpecificConversationUrl(conversationSid)}/Messages/$encodedMsg';
  }

  static String generateAccountsUrl(
      {String? friendlyName, String? status, String? pageSize}) {
    return _withQuery('$_messagesBaseUri/$_messagesVersion/Accounts.json', {
      'FriendlyName': friendlyName,
      'Status': status,
      'PageSize': pageSize,
    });
  }

  static String generateSpecificAccountUrl(String accountSid) {
    final encodedSid = Uri.encodeComponent(accountSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedSid.json';
  }

  static String generateAvailableNumbersUrl(
    String accountSid,
    String countryCode,
    String type, {
    String? areaCode,
    String? contains,
    bool? smsEnabled,
    bool? voiceEnabled,
    String? pageSize,
  }) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    final encodedCountry = Uri.encodeComponent(countryCode);
    final encodedType = Uri.encodeComponent(type);
    return _withQuery(
      '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/AvailablePhoneNumbers/$encodedCountry/$encodedType.json',
      {
        'AreaCode': areaCode,
        'Contains': contains,
        'SmsEnabled': smsEnabled?.toString(),
        'VoiceEnabled': voiceEnabled?.toString(),
        'PageSize': pageSize,
      },
    );
  }

  static String generateIncomingNumbersUrl(
    String accountSid, {
    String? phoneNumber,
    String? friendlyName,
    String? pageSize,
  }) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    return _withQuery(
      '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/IncomingPhoneNumbers.json',
      {
        'PhoneNumber': phoneNumber,
        'FriendlyName': friendlyName,
        'PageSize': pageSize,
      },
    );
  }

  static String generateSpecificIncomingNumberUrl(
      String accountSid, String phoneNumberSid) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    final encodedNumber = Uri.encodeComponent(phoneNumberSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/IncomingPhoneNumbers/$encodedNumber.json';
  }

  static String generateUsageRecordsUrl(
    String accountSid, {
    String? category,
    String? startDate,
    String? endDate,
    String? pageSize,
  }) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    return _withQuery(
      '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Usage/Records.json',
      {
        'Category': category,
        'StartDate': startDate,
        'EndDate': endDate,
        'PageSize': pageSize,
      },
    );
  }

  static String generateRecordingsUrl(String accountSid,
      {String? callSid, String? pageSize}) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    return _withQuery(
      '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Recordings.json',
      {'CallSid': callSid, 'PageSize': pageSize},
    );
  }

  static String generateSpecificRecordingUrl(
      String accountSid, String recordingSid) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    final encodedRec = Uri.encodeComponent(recordingSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Recordings/$encodedRec.json';
  }

  static String generateTranscriptionsUrl(String accountSid,
      {String? pageSize}) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    return _withQuery(
      '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Transcriptions.json',
      {'PageSize': pageSize},
    );
  }

  static String generateSpecificTranscriptionUrl(
      String accountSid, String transcriptionSid) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    final encodedTrans = Uri.encodeComponent(transcriptionSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Transcriptions/$encodedTrans.json';
  }

  static String generateConferencesUrl(String accountSid,
      {String? friendlyName, String? status, String? pageSize}) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    return _withQuery(
      '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Conferences.json',
      {
        'FriendlyName': friendlyName,
        'Status': status,
        'PageSize': pageSize,
      },
    );
  }

  static String generateSpecificConferenceUrl(
      String accountSid, String conferenceSid) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    final encodedConf = Uri.encodeComponent(conferenceSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Conferences/$encodedConf.json';
  }

  static String generateConferenceParticipantsUrl(
      String accountSid, String conferenceSid,
      {bool? muted, bool? hold, String? pageSize}) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    final encodedConf = Uri.encodeComponent(conferenceSid);
    return _withQuery(
      '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Conferences/$encodedConf/Participants.json',
      {
        'Muted': muted?.toString(),
        'Hold': hold?.toString(),
        'PageSize': pageSize,
      },
    );
  }

  static String generateSpecificConferenceParticipantUrl(
      String accountSid, String conferenceSid, String callSid) {
    final encodedAccount = Uri.encodeComponent(accountSid);
    final encodedConf = Uri.encodeComponent(conferenceSid);
    final encodedCall = Uri.encodeComponent(callSid);
    return '$_messagesBaseUri/$_messagesVersion/Accounts/$encodedAccount/Conferences/$encodedConf/Participants/$encodedCall.json';
  }

  static String generateStudioExecutionsUrl(String flowSid,
      {String? pageSize}) {
    final encodedFlow = Uri.encodeComponent(flowSid);
    return _withQuery(
      '$_studioBaseUri/$_studioVersion/Flows/$encodedFlow/Executions',
      {'PageSize': pageSize},
    );
  }

  static String generateSpecificStudioExecutionUrl(
      String flowSid, String executionSid) {
    final encodedFlow = Uri.encodeComponent(flowSid);
    final encodedExec = Uri.encodeComponent(executionSid);
    return '$_studioBaseUri/$_studioVersion/Flows/$encodedFlow/Executions/$encodedExec';
  }

  static String generateSyncDocumentsUrl(String serviceSid) {
    final encodedService = Uri.encodeComponent(serviceSid);
    return '$_syncBaseUri/$_syncVersion/Services/$encodedService/Documents';
  }

  static String generateSpecificSyncDocumentUrl(
      String serviceSid, String documentSidOrName) {
    final encodedDoc = Uri.encodeComponent(documentSidOrName);
    return '${generateSyncDocumentsUrl(serviceSid)}/$encodedDoc';
  }

  static String generateSyncListsUrl(String serviceSid) {
    final encodedService = Uri.encodeComponent(serviceSid);
    return '$_syncBaseUri/$_syncVersion/Services/$encodedService/Lists';
  }

  static String generateSpecificSyncListUrl(
      String serviceSid, String listSidOrName) {
    final encodedList = Uri.encodeComponent(listSidOrName);
    return '${generateSyncListsUrl(serviceSid)}/$encodedList';
  }

  static String generateSyncListItemsUrl(
      String serviceSid, String listSidOrName,
      {String? pageSize}) {
    return _withQuery(
      '${generateSpecificSyncListUrl(serviceSid, listSidOrName)}/Items',
      {'PageSize': pageSize},
    );
  }

  static String generateSyncMapsUrl(String serviceSid) {
    final encodedService = Uri.encodeComponent(serviceSid);
    return '$_syncBaseUri/$_syncVersion/Services/$encodedService/Maps';
  }

  static String generateSpecificSyncMapUrl(
      String serviceSid, String mapSidOrName) {
    final encodedMap = Uri.encodeComponent(mapSidOrName);
    return '${generateSyncMapsUrl(serviceSid)}/$encodedMap';
  }

  static String generateSyncMapItemsUrl(
      String serviceSid, String mapSidOrName) {
    return '${generateSpecificSyncMapUrl(serviceSid, mapSidOrName)}/Items';
  }

  static String generateSpecificSyncMapItemUrl(
      String serviceSid, String mapSidOrName, String key) {
    final encodedKey = Uri.encodeComponent(key);
    return '${generateSyncMapItemsUrl(serviceSid, mapSidOrName)}/$encodedKey';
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

  static Map<String, String> generateBasicJsonHeaders(String cred) {
    final bytes = utf8.encode(cred);
    final base64Str = base64.encode(bytes);
    return Map.unmodifiable({
      'Authorization': 'Basic $base64Str',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    });
  }

  static Map<String, String> generateBearerJsonHeaders(String apiKey) {
    return Map.unmodifiable({
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    });
  }
}
