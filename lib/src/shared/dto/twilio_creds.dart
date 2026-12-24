import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioCreds {
  /// [accountSid] : The SID of the Account that will create the resource.
  /// [authToken]: AuthToken associated with the Twilio account
  /// [twilioNumber]: Twilio number from which the message needs to be sent
  /// [authString]: Generated Auth String
  /// [headers]: Precomputed HTTP Basic auth headers
  final String accountSid, authToken;
  late final String authString;
  late final Map<String, String> headers;
  String twilioNumber;

  TwilioCreds(
      {required this.accountSid,
      required this.authToken,
      required this.twilioNumber}) {
    authString = RequestUtils.generateAuthString(accountSid, authToken);
    headers = RequestUtils.generateHeaderWithBase64(authString);
  }
}
