import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioLookupRepository extends NetworkRepository {
  Future<TwilioResponse> lookupPhoneNumber({
    required Map<String, String> headers,
    required String phoneNumber,
    List<String>? fields,
    String? countryCode,
  });
}
