import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/dto/error_data.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/enums/response_state.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/verify/repository/twilio_verify_repository.dart';

class TwilioVerifyRepositoryImpl extends TwilioVerifyRepository {
  final logger = LogHelper(className: 'TwilioVerifyRepositoryImpl');

  @override
  Future<TwilioResponse> createVerificationService(
      {required TwilioCreds twilioCreds, required String serviceName}) async {
    final headers = twilioCreds.headers;
    final body = {
      'FriendlyName': serviceName,
    };
    final String url = RequestUtils.generateCreateVerifyServiceUrl();
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, body: body, requestType: RequestType.POST);
    logger.info("Verification service request sent");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> sendVerificationCode({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String recipient,
    required String verificationChannel,
    String? locale,
    String? customFriendlyName,
  }) async {
    final headers = twilioCreds.headers;
    final body = <String, String>{
      'To': recipient,
      'Channel': verificationChannel,
    };
    if (locale != null && locale.isNotEmpty) {
      body['Locale'] = locale;
    }
    if (customFriendlyName != null && customFriendlyName.isNotEmpty) {
      body['CustomFriendlyName'] = customFriendlyName;
    }
    final String url =
        RequestUtils.generateSendVerifyCodeUrl(verificationServiceId);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, body: body, requestType: RequestType.POST);
    logger.info("Verification code sent via [$verificationChannel]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> verifyCode(
      {required TwilioCreds twilioCreds,
      required String verificationServiceId,
      required String recipient,
      required String code}) async {
    final headers = twilioCreds.headers;
    final body = {'To': recipient, 'Code': code};
    final String url =
        RequestUtils.generateVerifyCodeUrl(verificationServiceId);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
        url: url, headers: headers, body: body, requestType: RequestType.POST);
    logger.info("Verification code check sent");
    final twilioResponse =
        handleRequest(response: response, requestType: RequestType.POST);
    if (twilioResponse.responseState == ResponseState.SUCCESS) {
      final status = twilioResponse.metadata?['status'];
      if (status != 'approved') {
        return TwilioResponse(
          responseCode: twilioResponse.responseCode,
          responseState: ResponseState.FAILED,
          errorData: ErrorData(
            null,
            'Verification failed: invalid or expired code (status: ${status ?? 'unknown'})',
            null,
            twilioResponse.responseCode,
          ),
          metadata: twilioResponse.metadata,
        );
      }
    }
    return twilioResponse;
  }

  @override
  Future<TwilioResponse> cancelVerification({
    required TwilioCreds twilioCreds,
    required String verificationServiceId,
    required String verificationSid,
  }) async {
    final String url = RequestUtils.generateCancelVerifyUrl(
        verificationServiceId, verificationSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: url,
      headers: twilioCreds.headers,
      body: {'Status': 'canceled'},
      requestType: RequestType.POST,
    );
    logger.info("Verification [$verificationSid] canceled");
    return handleRequest(response: response, requestType: RequestType.POST);
  }
}
