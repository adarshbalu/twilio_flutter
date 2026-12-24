import 'package:twilio_flutter/src/shared/dto/error_data.dart';
import 'package:twilio_flutter/src/shared/enums/response_state.dart';

/// [TwilioResponse] wraps the response of all the APIs
/// [responseCode] give the response code of the requests
/// [responseState] shows if the request fails or completes properly
/// [errorData] has the error object
/// [metadata] has all the info from the response as json
class TwilioResponse {
  final int responseCode;
  final ResponseState responseState;
  final ErrorData? errorData;
  final Map<String, dynamic>? metadata;

  /// Whether the request succeeded (`responseState == ResponseState.SUCCESS`).
  bool get isSuccess => responseState == ResponseState.SUCCESS;

  /// Whether the request failed (`responseState == ResponseState.FAILED`).
  bool get isFailed => responseState == ResponseState.FAILED;

  /// Convenience getter for `metadata?['sid']`.
  String? get sid => metadata?['sid'] as String?;

  /// Convenience getter for `metadata?['status']`.
  String? get status => metadata?['status'] as String?;

  /// Convenience getter for `errorData?.message`.
  String? get errorMessage => errorData?.message;

  @override
  String toString() {
    return 'TwilioResponse{responseCode: $responseCode,'
        ' responseState: $responseState, '
        'errorData: $errorData, '
        'metadata: $metadata}';
  }

  TwilioResponse(
      {required this.responseCode,
      required this.responseState,
      required this.errorData,
      required this.metadata});

  factory TwilioResponse.fromJson(
      {Map<String, dynamic>? metadata,
      required int responseCode,
      ErrorData? errorData}) {
    ResponseState responseState = ResponseState.FAILED;
    if (responseCode >= 200 && responseCode < 300) {
      responseState = ResponseState.SUCCESS;
    }
    return TwilioResponse(
        responseCode: responseCode,
        responseState: responseState,
        errorData: errorData,
        metadata: metadata);
  }
}
