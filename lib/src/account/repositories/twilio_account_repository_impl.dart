import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/account/repositories/twilio_account_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioAccountRepositoryImpl extends TwilioAccountRepository {
  @override
  Future<TwilioResponse> createSubaccount({
    required Map<String, String> headers,
    required String friendlyName,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateAccountsUrl(),
      headers: headers,
      body: {'FriendlyName': friendlyName},
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listSubaccounts({
    required Map<String, String> headers,
    String? friendlyName,
    String? status,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateAccountsUrl(
          friendlyName: friendlyName, status: status, pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getSubaccount({
    required Map<String, String> headers,
    required String sid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificAccountUrl(sid),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateSubaccount({
    required Map<String, String> headers,
    required String sid,
    String? friendlyName,
    String? status,
  }) async {
    final body = <String, String>{};
    if (friendlyName != null && friendlyName.isNotEmpty) {
      body['FriendlyName'] = friendlyName;
    }
    if (status != null && status.isNotEmpty) {
      body['Status'] = status;
    }
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificAccountUrl(sid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> searchAvailableNumbers({
    required Map<String, String> headers,
    required String accountSid,
    required String countryCode,
    String type = 'Local',
    String? areaCode,
    String? contains,
    bool? smsEnabled,
    bool? voiceEnabled,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateAvailableNumbersUrl(
        accountSid,
        countryCode,
        type,
        areaCode: areaCode,
        contains: contains,
        smsEnabled: smsEnabled,
        voiceEnabled: voiceEnabled,
        pageSize: pageSize,
      ),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> buyPhoneNumber({
    required Map<String, String> headers,
    required String accountSid,
    String? phoneNumber,
    String? areaCode,
    String? friendlyName,
    String? smsUrl,
    String? voiceUrl,
  }) async {
    final body = <String, String>{};
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      body['PhoneNumber'] = phoneNumber;
    }
    if (areaCode != null && areaCode.isNotEmpty) body['AreaCode'] = areaCode;
    if (friendlyName != null && friendlyName.isNotEmpty) {
      body['FriendlyName'] = friendlyName;
    }
    if (smsUrl != null && smsUrl.isNotEmpty) body['SmsUrl'] = smsUrl;
    if (voiceUrl != null && voiceUrl.isNotEmpty) body['VoiceUrl'] = voiceUrl;

    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateIncomingNumbersUrl(accountSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> listIncomingNumbers({
    required Map<String, String> headers,
    required String accountSid,
    String? phoneNumber,
    String? friendlyName,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateIncomingNumbersUrl(
        accountSid,
        phoneNumber: phoneNumber,
        friendlyName: friendlyName,
        pageSize: pageSize,
      ),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> getIncomingNumber({
    required Map<String, String> headers,
    required String accountSid,
    required String phoneNumberSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificIncomingNumberUrl(
          accountSid, phoneNumberSid),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateIncomingNumber({
    required Map<String, String> headers,
    required String accountSid,
    required String phoneNumberSid,
    String? friendlyName,
    String? smsUrl,
    String? voiceUrl,
  }) async {
    final body = <String, String>{};
    if (friendlyName != null && friendlyName.isNotEmpty) {
      body['FriendlyName'] = friendlyName;
    }
    if (smsUrl != null && smsUrl.isNotEmpty) body['SmsUrl'] = smsUrl;
    if (voiceUrl != null && voiceUrl.isNotEmpty) body['VoiceUrl'] = voiceUrl;

    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificIncomingNumberUrl(
          accountSid, phoneNumberSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> releasePhoneNumber({
    required Map<String, String> headers,
    required String accountSid,
    required String phoneNumberSid,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificIncomingNumberUrl(
          accountSid, phoneNumberSid),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> getUsageRecords({
    required Map<String, String> headers,
    required String accountSid,
    String? category,
    String? startDate,
    String? endDate,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateUsageRecordsUrl(
        accountSid,
        category: category,
        startDate: startDate,
        endDate: endDate,
        pageSize: pageSize,
      ),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }
}
