import 'dart:convert';

import 'package:twilio_flutter/src/segment/repositories/twilio_segment_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioSegmentRepositoryImpl extends TwilioSegmentRepository {
  @override
  Future<TwilioResponse> sendEvent({
    required Map<String, String> headers,
    required String method,
    required Map<String, dynamic> payload,
    bool euRegion = false,
  }) =>
      sendRequest(
        url: RequestUtils.generateSegmentUrl(method, euRegion: euRegion),
        headers: headers,
        body: jsonEncode(payload),
        requestType: RequestType.POST,
      );
}
