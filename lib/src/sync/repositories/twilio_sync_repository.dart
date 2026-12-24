import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioSyncRepository extends NetworkRepository {
  Future<TwilioResponse> createDocument({
    required Map<String, String> headers,
    required String serviceSid,
    String? uniqueName,
    Map<String, dynamic>? data,
    int? ttl,
  });

  Future<TwilioResponse> getDocument({
    required Map<String, String> headers,
    required String serviceSid,
    required String documentSidOrName,
  });

  Future<TwilioResponse> updateDocument({
    required Map<String, String> headers,
    required String serviceSid,
    required String documentSidOrName,
    required Map<String, dynamic> data,
    int? ttl,
  });

  Future<TwilioResponse> deleteDocument({
    required Map<String, String> headers,
    required String serviceSid,
    required String documentSidOrName,
  });

  Future<TwilioResponse> createList({
    required Map<String, String> headers,
    required String serviceSid,
    String? uniqueName,
    int? ttl,
  });

  Future<TwilioResponse> addListItem({
    required Map<String, String> headers,
    required String serviceSid,
    required String listSidOrName,
    required Map<String, dynamic> data,
    int? ttl,
  });

  Future<TwilioResponse> getListItems({
    required Map<String, String> headers,
    required String serviceSid,
    required String listSidOrName,
    String? pageSize,
  });

  Future<TwilioResponse> deleteList({
    required Map<String, String> headers,
    required String serviceSid,
    required String listSidOrName,
  });

  Future<TwilioResponse> createMap({
    required Map<String, String> headers,
    required String serviceSid,
    String? uniqueName,
    int? ttl,
  });

  Future<TwilioResponse> setMapItem({
    required Map<String, String> headers,
    required String serviceSid,
    required String mapSidOrName,
    required String key,
    required Map<String, dynamic> data,
    int? ttl,
  });

  Future<TwilioResponse> getMapItem({
    required Map<String, String> headers,
    required String serviceSid,
    required String mapSidOrName,
    required String key,
  });

  Future<TwilioResponse> deleteMap({
    required Map<String, String> headers,
    required String serviceSid,
    required String mapSidOrName,
  });
}
