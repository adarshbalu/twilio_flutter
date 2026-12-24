import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/messaging_service/repositories/twilio_messaging_service_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioMessagingServiceRepositoryImpl
    extends TwilioMessagingServiceRepository {
  final logger = LogHelper(className: 'TwilioMessagingServiceRepositoryImpl');

  @override
  Future<TwilioResponse> createService({
    required Map<String, String> headers,
    required String friendlyName,
    String? inboundRequestUrl,
    String? statusCallback,
  }) async {
    final body = <String, String>{'FriendlyName': friendlyName};
    if (inboundRequestUrl != null && inboundRequestUrl.isNotEmpty) {
      body['InboundRequestUrl'] = inboundRequestUrl;
    }
    if (statusCallback != null && statusCallback.isNotEmpty) {
      body['StatusCallback'] = statusCallback;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateMessagingServicesUrl(),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    logger.info("Messaging Service created");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listServices({
    required Map<String, String> headers,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateMessagingServicesUrl(pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    logger.info("Listed Messaging Services");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> fetchService({
    required Map<String, String> headers,
    required String serviceSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificMessagingServiceUrl(serviceSid),
      headers: headers,
      requestType: RequestType.GET,
    );
    logger.info("Fetched Messaging Service [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateService({
    required Map<String, String> headers,
    required String serviceSid,
    String? friendlyName,
    String? inboundRequestUrl,
    String? statusCallback,
  }) async {
    final body = <String, String>{};
    if (friendlyName != null && friendlyName.isNotEmpty) {
      body['FriendlyName'] = friendlyName;
    }
    if (inboundRequestUrl != null && inboundRequestUrl.isNotEmpty) {
      body['InboundRequestUrl'] = inboundRequestUrl;
    }
    if (statusCallback != null && statusCallback.isNotEmpty) {
      body['StatusCallback'] = statusCallback;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificMessagingServiceUrl(serviceSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    logger.info("Updated Messaging Service [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> deleteService({
    required Map<String, String> headers,
    required String serviceSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificMessagingServiceUrl(serviceSid),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    logger.info("Deleted Messaging Service [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> addPhoneNumber({
    required Map<String, String> headers,
    required String serviceSid,
    required String phoneNumberSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateMessagingServicePhoneNumbersUrl(serviceSid),
      headers: headers,
      body: {'PhoneNumberSid': phoneNumberSid},
      requestType: RequestType.POST,
    );
    logger.info("Added phone number [$phoneNumberSid] to [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> removePhoneNumber({
    required Map<String, String> headers,
    required String serviceSid,
    required String phoneNumberSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificMessagingServicePhoneNumberUrl(
          serviceSid, phoneNumberSid),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    logger.info("Removed phone number [$phoneNumberSid] from [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> listPhoneNumbers({
    required Map<String, String> headers,
    required String serviceSid,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateMessagingServicePhoneNumbersUrl(serviceSid,
          pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    logger.info("Listed phone numbers for [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> addAlphaSender({
    required Map<String, String> headers,
    required String serviceSid,
    required String alphaSender,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateMessagingServiceAlphaSendersUrl(serviceSid),
      headers: headers,
      body: {'AlphaSender': alphaSender},
      requestType: RequestType.POST,
    );
    logger.info("Added alpha sender to [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> removeAlphaSender({
    required Map<String, String> headers,
    required String serviceSid,
    required String alphaSenderSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificMessagingServiceAlphaSenderUrl(
          serviceSid, alphaSenderSid),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    logger.info("Removed alpha sender [$alphaSenderSid] from [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> listAlphaSenders({
    required Map<String, String> headers,
    required String serviceSid,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateMessagingServiceAlphaSendersUrl(serviceSid,
          pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    logger.info("Listed alpha senders for [$serviceSid]");
    return handleRequest(response: response, requestType: RequestType.GET);
  }
}
