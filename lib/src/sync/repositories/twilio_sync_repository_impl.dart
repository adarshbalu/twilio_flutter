import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/sync/repositories/twilio_sync_repository.dart';

class TwilioSyncRepositoryImpl extends TwilioSyncRepository {
  @override
  Future<TwilioResponse> createDocument({
    required Map<String, String> headers,
    required String serviceSid,
    String? uniqueName,
    Map<String, dynamic>? data,
    int? ttl,
  }) async {
    final body = <String, String>{};
    if (uniqueName != null && uniqueName.isNotEmpty) {
      body['UniqueName'] = uniqueName;
    }
    if (data != null) body['Data'] = jsonEncode(data);
    if (ttl != null) body['Ttl'] = ttl.toString();
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSyncDocumentsUrl(serviceSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> getDocument({
    required Map<String, String> headers,
    required String serviceSid,
    required String documentSidOrName,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificSyncDocumentUrl(
          serviceSid, documentSidOrName),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> updateDocument({
    required Map<String, String> headers,
    required String serviceSid,
    required String documentSidOrName,
    required Map<String, dynamic> data,
    int? ttl,
  }) async {
    final body = <String, String>{'Data': jsonEncode(data)};
    if (ttl != null) body['Ttl'] = ttl.toString();
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificSyncDocumentUrl(
          serviceSid, documentSidOrName),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> deleteDocument({
    required Map<String, String> headers,
    required String serviceSid,
    required String documentSidOrName,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificSyncDocumentUrl(
          serviceSid, documentSidOrName),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> createList({
    required Map<String, String> headers,
    required String serviceSid,
    String? uniqueName,
    int? ttl,
  }) async {
    final body = <String, String>{};
    if (uniqueName != null && uniqueName.isNotEmpty) {
      body['UniqueName'] = uniqueName;
    }
    if (ttl != null) body['Ttl'] = ttl.toString();
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSyncListsUrl(serviceSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> addListItem({
    required Map<String, String> headers,
    required String serviceSid,
    required String listSidOrName,
    required Map<String, dynamic> data,
    int? ttl,
  }) async {
    final body = <String, String>{'Data': jsonEncode(data)};
    if (ttl != null) body['Ttl'] = ttl.toString();
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSyncListItemsUrl(serviceSid, listSidOrName),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> getListItems({
    required Map<String, String> headers,
    required String serviceSid,
    required String listSidOrName,
    String? pageSize,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSyncListItemsUrl(serviceSid, listSidOrName,
          pageSize: pageSize),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> deleteList({
    required Map<String, String> headers,
    required String serviceSid,
    required String listSidOrName,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificSyncListUrl(serviceSid, listSidOrName),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }

  @override
  Future<TwilioResponse> createMap({
    required Map<String, String> headers,
    required String serviceSid,
    String? uniqueName,
    int? ttl,
  }) async {
    final body = <String, String>{};
    if (uniqueName != null && uniqueName.isNotEmpty) {
      body['UniqueName'] = uniqueName;
    }
    if (ttl != null) body['Ttl'] = ttl.toString();
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSyncMapsUrl(serviceSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> setMapItem({
    required Map<String, String> headers,
    required String serviceSid,
    required String mapSidOrName,
    required String key,
    required Map<String, dynamic> data,
    int? ttl,
  }) async {
    final body = <String, String>{'Key': key, 'Data': jsonEncode(data)};
    if (ttl != null) body['Ttl'] = ttl.toString();
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSyncMapItemsUrl(serviceSid, mapSidOrName),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
    return handleRequest(response: response, requestType: RequestType.POST);
  }

  @override
  Future<TwilioResponse> getMapItem({
    required Map<String, String> headers,
    required String serviceSid,
    required String mapSidOrName,
    required String key,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificSyncMapItemUrl(
          serviceSid, mapSidOrName, key),
      headers: headers,
      requestType: RequestType.GET,
    );
    return handleRequest(response: response, requestType: RequestType.GET);
  }

  @override
  Future<TwilioResponse> deleteMap({
    required Map<String, String> headers,
    required String serviceSid,
    required String mapSidOrName,
  }) async {
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: RequestUtils.generateSpecificSyncMapUrl(serviceSid, mapSidOrName),
      headers: headers,
      requestType: RequestType.DELETE,
    );
    return handleRequest(response: response, requestType: RequestType.DELETE);
  }
}
