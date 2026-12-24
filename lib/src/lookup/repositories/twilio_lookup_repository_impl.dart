import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/lookup/repositories/twilio_lookup_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/utils/log_helper.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioLookupRepositoryImpl extends TwilioLookupRepository {
  final logger = LogHelper(className: 'TwilioLookupRepositoryImpl');

  @override
  Future<TwilioResponse> lookupPhoneNumber({
    required Map<String, String> headers,
    required String phoneNumber,
    List<String>? fields,
    String? countryCode,
  }) async {
    final url = RequestUtils.generateLookupUrl(
      phoneNumber,
      fields: fields,
      countryCode: countryCode,
    );
    final http.Response response = await NetworkHelper.handleNetworkRequest(
      url: url,
      headers: headers,
      requestType: RequestType.GET,
    );
    logger.info("Lookup request completed");
    return handleRequest(response: response, requestType: RequestType.GET);
  }
}
