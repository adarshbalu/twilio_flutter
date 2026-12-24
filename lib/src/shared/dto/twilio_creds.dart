import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioCreds {
  /// [accountSid] : The SID of the Account used for authentication.
  /// [authToken]: AuthToken associated with the Twilio account.
  /// [twilioNumber]: Twilio number from which the message needs to be sent.
  /// [subaccountSid]: Optional subaccount SID to scope resource URLs to a subaccount.
  /// [authString]: Generated Auth String.
  /// [headers]: Precomputed HTTP Basic auth headers.
  final String accountSid, authToken;
  final String? subaccountSid;
  late final String authString;
  late final Map<String, String> headers;
  String twilioNumber;

  /// The account SID used in Twilio resource URLs ([subaccountSid] if provided,
  /// otherwise [accountSid]).
  String get effectiveAccountSid => subaccountSid ?? accountSid;

  TwilioCreds(
      {required this.accountSid,
      required this.authToken,
      required this.twilioNumber,
      this.subaccountSid}) {
    authString = RequestUtils.generateAuthString(accountSid, authToken);
    headers = RequestUtils.generateHeaderWithBase64(authString);
  }
}
