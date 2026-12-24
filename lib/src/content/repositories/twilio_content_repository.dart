import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioContentRepository extends NetworkRepository {
  Future<TwilioResponse> createContent({
    required Map<String, String> jsonHeaders,
    required String friendlyName,
    required String language,
    required Map<String, dynamic> types,
    Map<String, dynamic>? variables,
  });

  Future<TwilioResponse> listContent({
    required Map<String, String> headers,
    String? pageSize,
  });

  Future<TwilioResponse> getContent({
    required Map<String, String> headers,
    required String contentSid,
  });

  Future<TwilioResponse> deleteContent({
    required Map<String, String> headers,
    required String contentSid,
  });
}
