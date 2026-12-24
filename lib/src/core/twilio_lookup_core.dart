import 'package:twilio_flutter/src/lookup/repositories/twilio_lookup_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

/// Client for Twilio Lookup v2 (`https://lookups.twilio.com/v2/PhoneNumbers`).
class TwilioLookup {
  late final Map<String, String> _headers;
  late final TwilioLookupRepository _lookupRepository;

  /// Creates a [TwilioLookup] client with [accountSid] and [authToken].
  TwilioLookup({required String accountSid, required String authToken}) {
    registerServices();
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _lookupRepository = locator.get<TwilioLookupRepository>(
        instanceName: "TwilioLookupRepositoryImpl");
  }

  /// Looks up information for [phoneNumber] (E.164 or national format with [countryCode]).
  ///
  /// Pass optional [fields] such as `['line_type_intelligence', 'caller_name']`
  /// to request additional Lookup v2 data packages.
  Future<TwilioResponse> lookupPhoneNumber({
    required String phoneNumber,
    List<String>? fields,
    String? countryCode,
  }) async {
    try {
      return await _lookupRepository.lookupPhoneNumber(
        headers: _headers,
        phoneNumber: phoneNumber,
        fields: fields,
        countryCode: countryCode,
      );
    } on HttpCallException catch (e) {
      throw TwilioFlutterException(
          message: 'Failed to look up phone number', thrownException: e);
    }
  }
}
