import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioMessagingServiceCreds {
  /// [accountSid] : The SID of the Account used for authentication.
  /// [authToken]: AuthToken associated with the Twilio account.
  /// [messagingServiceSid]: Twilio messaging service sid.
  /// [subaccountSid]: Optional subaccount SID to scope resource URLs to a subaccount.
  /// [url] : Generated URL.
  /// [cred]: Generated Auth String.
  /// [headers]: Precomputed HTTP Basic auth headers.
  final String accountSid, authToken, messagingServiceSid;
  final String? subaccountSid;
  late final String url, cred;
  late final Map<String, String> headers;

  /// The account SID used in Twilio resource URLs ([subaccountSid] if provided,
  /// otherwise [accountSid]).
  String get effectiveAccountSid => subaccountSid ?? accountSid;

  TwilioMessagingServiceCreds(
      {required this.accountSid,
      required this.authToken,
      required this.messagingServiceSid,
      this.subaccountSid}) {
    url = RequestUtils.generateMessagesUrl(effectiveAccountSid);
    cred = RequestUtils.generateAuthString(accountSid, authToken);
    headers = RequestUtils.generateHeaderWithBase64(cred);
  }
}
