import 'package:twilio_flutter/src/content/repositories/twilio_content_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

/// Client for Twilio Content API (`https://content.twilio.com/v1/Content`).
class TwilioContent {
  late final Map<String, String> _headers;
  late final Map<String, String> _jsonHeaders;
  late final TwilioContentRepository _contentRepository;

  /// Creates a [TwilioContent] client with [accountSid] and [authToken].
  TwilioContent({required String accountSid, required String authToken}) {
    registerServices();
    final auth = RequestUtils.generateAuthString(accountSid, authToken);
    _headers = RequestUtils.generateHeaderWithBase64(auth);
    _jsonHeaders = RequestUtils.generateBasicJsonHeaders(auth);
    _contentRepository = locator.get<TwilioContentRepository>(
        instanceName: "TwilioContentRepositoryImpl");
  }

  /// Creates a new Content Template with [friendlyName], [language], and [types].
  Future<TwilioResponse> createContent({
    required String friendlyName,
    required String language,
    required Map<String, dynamic> types,
    Map<String, dynamic>? variables,
  }) async {
    try {
      return await _contentRepository.createContent(
        jsonHeaders: _jsonHeaders,
        friendlyName: friendlyName,
        language: language,
        types: types,
        variables: variables,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to create content template', thrownException: e);
    }
  }

  /// Lists Content Templates.
  Future<TwilioResponse> listContent({String? pageSize}) async {
    try {
      return await _contentRepository.listContent(
          headers: _headers, pageSize: pageSize);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to list content templates', thrownException: e);
    }
  }

  /// Fetches a Content Template by [contentSid].
  Future<TwilioResponse> getContent(String contentSid) async {
    try {
      return await _contentRepository.getContent(
          headers: _headers, contentSid: contentSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch content template', thrownException: e);
    }
  }

  /// Deletes a Content Template by [contentSid].
  Future<TwilioResponse> deleteContent(String contentSid) async {
    try {
      return await _contentRepository.deleteContent(
          headers: _headers, contentSid: contentSid);
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete content template', thrownException: e);
    }
  }
}
