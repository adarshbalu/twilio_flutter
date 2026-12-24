import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioSegmentRepository extends NetworkRepository {
  Future<TwilioResponse> sendEvent({
    required Map<String, String> headers,
    required String method,
    required Map<String, dynamic> payload,
    bool euRegion = false,
  });
}
