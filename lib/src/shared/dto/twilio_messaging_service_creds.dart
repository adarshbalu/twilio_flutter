import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioMessagingServiceCreds {
  /// [accountSid] : The SID of the Account that will create the resource.
  /// [authToken]: AuthToken associated with the Twilio account
  /// [messagingServiceSid]: Twilio messaging service sid
  /// [url] : Generated URL
  /// [cred]: Generated Auth String
  /// [headers]: Precomputed HTTP Basic auth headers
  final String accountSid, authToken, messagingServiceSid;
  late final String url, cred;
  late final Map<String, String> headers;

  TwilioMessagingServiceCreds(
      {required this.accountSid,
      required this.authToken,
      required this.messagingServiceSid}) {
    url = RequestUtils.generateMessagesUrl(accountSid);
    cred = RequestUtils.generateAuthString(accountSid, authToken);
    headers = RequestUtils.generateHeaderWithBase64(cred);
  }
}
