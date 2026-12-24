import 'package:twilio_flutter/src/account/repositories/twilio_account_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

/// Client for Twilio Accounts, Subaccounts, Phone Numbers, and Usage Records.
class TwilioAccount {
  late final String _effectiveAccountSid;
  late final Map<String, String> _headers;
  late final TwilioAccountRepository _repo;

  /// Creates a [TwilioAccount] client with [accountSid] and [authToken].
  /// Pass [subaccountSid] to scope phone number and usage requests to a subaccount.
  TwilioAccount({
    required String accountSid,
    required String authToken,
    String? subaccountSid,
  }) {
    registerServices();
    _effectiveAccountSid = subaccountSid ?? accountSid;
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _repo = locator.get<TwilioAccountRepository>(
        instanceName: "TwilioAccountRepositoryImpl");
  }

  /// Creates a new subaccount with [friendlyName].
  Future<TwilioResponse> createSubaccount(
      {required String friendlyName}) async {
    try {
      return await _repo.createSubaccount(
          headers: _headers, friendlyName: friendlyName);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to create subaccount', thrownException: e);
    }
  }

  /// Lists subaccounts, optionally filtered by [friendlyName] or [status].
  Future<TwilioResponse> listSubaccounts({
    String? friendlyName,
    String? status,
    String? pageSize,
  }) async {
    try {
      return await _repo.listSubaccounts(
        headers: _headers,
        friendlyName: friendlyName,
        status: status,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list subaccounts', thrownException: e);
    }
  }

  /// Fetches an account or subaccount by [sid].
  Future<TwilioResponse> getSubaccount(String sid) async {
    try {
      return await _repo.getSubaccount(headers: _headers, sid: sid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch subaccount', thrownException: e);
    }
  }

  /// Updates a subaccount's [friendlyName] or [status] (`'active'`, `'suspended'`, `'closed'`).
  Future<TwilioResponse> updateSubaccount({
    required String sid,
    String? friendlyName,
    String? status,
  }) async {
    try {
      return await _repo.updateSubaccount(
        headers: _headers,
        sid: sid,
        friendlyName: friendlyName,
        status: status,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to update subaccount', thrownException: e);
    }
  }

  /// Searches available phone numbers in [countryCode] (e.g. `'US'`).
  /// [type] can be `'Local'`, `'TollFree'`, or `'Mobile'`.
  Future<TwilioResponse> searchAvailableNumbers({
    required String countryCode,
    String type = 'Local',
    String? areaCode,
    String? contains,
    bool? smsEnabled,
    bool? voiceEnabled,
    String? pageSize,
  }) async {
    try {
      return await _repo.searchAvailableNumbers(
        headers: _headers,
        accountSid: _effectiveAccountSid,
        countryCode: countryCode,
        type: type,
        areaCode: areaCode,
        contains: contains,
        smsEnabled: smsEnabled,
        voiceEnabled: voiceEnabled,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to search available numbers', thrownException: e);
    }
  }

  /// Purchases a phone number ([phoneNumber] or by [areaCode]).
  Future<TwilioResponse> buyPhoneNumber({
    String? phoneNumber,
    String? areaCode,
    String? friendlyName,
    String? smsUrl,
    String? voiceUrl,
  }) async {
    try {
      return await _repo.buyPhoneNumber(
        headers: _headers,
        accountSid: _effectiveAccountSid,
        phoneNumber: phoneNumber,
        areaCode: areaCode,
        friendlyName: friendlyName,
        smsUrl: smsUrl,
        voiceUrl: voiceUrl,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to purchase phone number', thrownException: e);
    }
  }

  /// Lists incoming phone numbers owned by the account.
  Future<TwilioResponse> listIncomingNumbers({
    String? phoneNumber,
    String? friendlyName,
    String? pageSize,
  }) async {
    try {
      return await _repo.listIncomingNumbers(
        headers: _headers,
        accountSid: _effectiveAccountSid,
        phoneNumber: phoneNumber,
        friendlyName: friendlyName,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list incoming numbers', thrownException: e);
    }
  }

  /// Fetches an incoming phone number by [phoneNumberSid].
  Future<TwilioResponse> getIncomingNumber(String phoneNumberSid) async {
    try {
      return await _repo.getIncomingNumber(
        headers: _headers,
        accountSid: _effectiveAccountSid,
        phoneNumberSid: phoneNumberSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch incoming number', thrownException: e);
    }
  }

  /// Updates an incoming phone number's [friendlyName], [smsUrl], or [voiceUrl].
  Future<TwilioResponse> updateIncomingNumber({
    required String phoneNumberSid,
    String? friendlyName,
    String? smsUrl,
    String? voiceUrl,
  }) async {
    try {
      return await _repo.updateIncomingNumber(
        headers: _headers,
        accountSid: _effectiveAccountSid,
        phoneNumberSid: phoneNumberSid,
        friendlyName: friendlyName,
        smsUrl: smsUrl,
        voiceUrl: voiceUrl,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to update incoming number', thrownException: e);
    }
  }

  /// Releases (deletes) an incoming phone number by [phoneNumberSid].
  Future<TwilioResponse> releasePhoneNumber(String phoneNumberSid) async {
    try {
      return await _repo.releasePhoneNumber(
        headers: _headers,
        accountSid: _effectiveAccountSid,
        phoneNumberSid: phoneNumberSid,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to release phone number', thrownException: e);
    }
  }

  /// Queries account usage records, optionally filtered by [category],
  /// [startDate] (YYYY-MM-DD), and [endDate] (YYYY-MM-DD).
  Future<TwilioResponse> getUsageRecords({
    String? category,
    String? startDate,
    String? endDate,
    String? pageSize,
  }) async {
    try {
      return await _repo.getUsageRecords(
        headers: _headers,
        accountSid: _effectiveAccountSid,
        category: category,
        startDate: startDate,
        endDate: endDate,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch usage records', thrownException: e);
    }
  }
}
