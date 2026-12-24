import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioMessengerCreds {
  /// [accountSid] : The SID of the Account that will create the resource.
  /// [authToken]: AuthToken associated with the Twilio account
  /// [messengerId]: Facebook page ID from which the message needs to be sent
  /// [url] : Generated URL
  /// [cred]: Generated Auth String
  /// [headers]: Precomputed HTTP Basic auth headers
  final String accountSid, authToken;
  late final String url, cred;
  late final Map<String, String> headers;
  String messengerId;

  TwilioMessengerCreds(
      {required this.accountSid,
      required this.authToken,
      required this.messengerId}) {
    url = RequestUtils.generateMessagesUrl(accountSid);
    cred = RequestUtils.generateAuthString(accountSid, authToken);
    headers = RequestUtils.generateHeaderWithBase64(cred);
  }
}
