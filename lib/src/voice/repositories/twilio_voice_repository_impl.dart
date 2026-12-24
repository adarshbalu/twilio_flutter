import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/dto/twilio_creds.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/voice/repositories/twilio_voice_repository.dart';

class TwilioVoiceRepositoryImpl extends TwilioVoiceRepository {
  final logger = LogHelper(className: 'TwilioVoiceRepositoryImpl');

  @override
  Future<TwilioResponse> makeCall({
    required TwilioCreds twilioCreds,
    required String toNumber,
    String? fromNumber,
    String? twiml,
    String? url,
    String? statusCallback,
  }) async {
    final body = <String, String>{
      'To': toNumber,
      'From': fromNumber ?? twilioCreds.twilioNumber,
    };
    if (twiml != null && twiml.isNotEmpty) {
      body['Twiml'] = twiml;
    }
    if (url != null && url.isNotEmpty) {
      body['Url'] = url;
    }
    if (statusCallback != null && statusCallback.isNotEmpty) {
      body['StatusCallback'] = statusCallback;
    }
    final requestUrl =
        RequestUtils.generateCallsUrl(twilioCreds.effectiveAccountSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      body: body,
      requestType: RequestType.POST,
    );
    logger.info("Voice call initiated");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> getCall({
    required TwilioCreds twilioCreds,
    required String callSid,
  }) async {
    final requestUrl = RequestUtils.generateSpecificCallUrl(
        twilioCreds.effectiveAccountSid, callSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      requestType: RequestType.GET,
    );
    logger.info("Fetched call [$callSid]");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getCallList({
    required TwilioCreds twilioCreds,
    String? pageSize,
    String? to,
    String? from,
    String? status,
  }) async {
    final requestUrl = RequestUtils.generateCallsUrl(
      twilioCreds.effectiveAccountSid,
      pageSize: pageSize,
      to: to,
      from: from,
      status: status,
    );
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      requestType: RequestType.GET,
    );
    logger.info("Fetched call list");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateCall({
    required TwilioCreds twilioCreds,
    required String callSid,
    String? status,
    String? twiml,
    String? url,
  }) async {
    final body = <String, String>{};
    if (status != null && status.isNotEmpty) {
      body['Status'] = status;
    }
    if (twiml != null && twiml.isNotEmpty) {
      body['Twiml'] = twiml;
    }
    if (url != null && url.isNotEmpty) {
      body['Url'] = url;
    }
    final requestUrl = RequestUtils.generateSpecificCallUrl(
        twilioCreds.effectiveAccountSid, callSid);
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: requestUrl,
      headers: twilioCreds.headers,
      body: body,
      requestType: RequestType.POST,
    );
    logger.info("Updated call [$callSid]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }
}
