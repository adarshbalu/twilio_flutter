import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/sync/repositories/twilio_sync_repository.dart';

/// Client for Twilio Sync v1 (`https://sync.twilio.com/v1/Services/{ServiceSid}`).
class TwilioSync {
  late final String _serviceSid;
  late final Map<String, String> _headers;
  late final TwilioSyncRepository _repo;

  /// Creates a [TwilioSync] client for [serviceSid] with [accountSid] and [authToken].
  TwilioSync({
    required String accountSid,
    required String authToken,
    required String serviceSid,
  }) {
    registerServices();
    _serviceSid = serviceSid;
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _repo = locator.get<TwilioSyncRepository>(
        instanceName: "TwilioSyncRepositoryImpl");
  }

  /// Creates a Sync Document.
  Future<TwilioResponse> createDocument({
    String? uniqueName,
    Map<String, dynamic>? data,
    int? ttl,
  }) async {
    try {
      return await _repo.createDocument(
        headers: _headers,
        serviceSid: _serviceSid,
        uniqueName: uniqueName,
        data: data,
        ttl: ttl,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to create Sync document', thrownException: e);
    }
  }

  /// Fetches a Sync Document by [documentSidOrName].
  Future<TwilioResponse> getDocument(String documentSidOrName) async {
    try {
      return await _repo.getDocument(
        headers: _headers,
        serviceSid: _serviceSid,
        documentSidOrName: documentSidOrName,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch Sync document', thrownException: e);
    }
  }

  /// Updates a Sync Document's [data] (and optional [ttl]).
  Future<TwilioResponse> updateDocument({
    required String documentSidOrName,
    required Map<String, dynamic> data,
    int? ttl,
  }) async {
    try {
      return await _repo.updateDocument(
        headers: _headers,
        serviceSid: _serviceSid,
        documentSidOrName: documentSidOrName,
        data: data,
        ttl: ttl,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to update Sync document', thrownException: e);
    }
  }

  /// Deletes a Sync Document by [documentSidOrName].
  Future<TwilioResponse> deleteDocument(String documentSidOrName) async {
    try {
      return await _repo.deleteDocument(
        headers: _headers,
        serviceSid: _serviceSid,
        documentSidOrName: documentSidOrName,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete Sync document', thrownException: e);
    }
  }

  /// Creates a Sync List.
  Future<TwilioResponse> createList({String? uniqueName, int? ttl}) async {
    try {
      return await _repo.createList(
        headers: _headers,
        serviceSid: _serviceSid,
        uniqueName: uniqueName,
        ttl: ttl,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to create Sync list', thrownException: e);
    }
  }

  /// Appends an item to [listSidOrName].
  Future<TwilioResponse> addListItem({
    required String listSidOrName,
    required Map<String, dynamic> data,
    int? ttl,
  }) async {
    try {
      return await _repo.addListItem(
        headers: _headers,
        serviceSid: _serviceSid,
        listSidOrName: listSidOrName,
        data: data,
        ttl: ttl,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to add Sync list item', thrownException: e);
    }
  }

  /// Lists items in [listSidOrName].
  Future<TwilioResponse> getListItems(String listSidOrName,
      {String? pageSize}) async {
    try {
      return await _repo.getListItems(
        headers: _headers,
        serviceSid: _serviceSid,
        listSidOrName: listSidOrName,
        pageSize: pageSize,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch Sync list items', thrownException: e);
    }
  }

  /// Deletes a Sync List by [listSidOrName].
  Future<TwilioResponse> deleteList(String listSidOrName) async {
    try {
      return await _repo.deleteList(
        headers: _headers,
        serviceSid: _serviceSid,
        listSidOrName: listSidOrName,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete Sync list', thrownException: e);
    }
  }

  /// Creates a Sync Map.
  Future<TwilioResponse> createMap({String? uniqueName, int? ttl}) async {
    try {
      return await _repo.createMap(
        headers: _headers,
        serviceSid: _serviceSid,
        uniqueName: uniqueName,
        ttl: ttl,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to create Sync map', thrownException: e);
    }
  }

  /// Sets a [key]/[data] entry in [mapSidOrName].
  Future<TwilioResponse> setMapItem({
    required String mapSidOrName,
    required String key,
    required Map<String, dynamic> data,
    int? ttl,
  }) async {
    try {
      return await _repo.setMapItem(
        headers: _headers,
        serviceSid: _serviceSid,
        mapSidOrName: mapSidOrName,
        key: key,
        data: data,
        ttl: ttl,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to set Sync map item', thrownException: e);
    }
  }

  /// Fetches a Sync Map item by [key] from [mapSidOrName].
  Future<TwilioResponse> getMapItem({
    required String mapSidOrName,
    required String key,
  }) async {
    try {
      return await _repo.getMapItem(
        headers: _headers,
        serviceSid: _serviceSid,
        mapSidOrName: mapSidOrName,
        key: key,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to fetch Sync map item', thrownException: e);
    }
  }

  /// Deletes a Sync Map by [mapSidOrName].
  Future<TwilioResponse> deleteMap(String mapSidOrName) async {
    try {
      return await _repo.deleteMap(
        headers: _headers,
        serviceSid: _serviceSid,
        mapSidOrName: mapSidOrName,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to delete Sync map', thrownException: e);
    }
  }
}
