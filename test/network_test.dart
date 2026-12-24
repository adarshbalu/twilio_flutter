import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/services/network.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

class _TestRepository extends NetworkRepository {}

void main() {
  tearDown(() async {
    await locator.reset();
  });

  group('NetworkHelper', () {
    test('getRequest returns http.Response using registered client', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        return http.Response(jsonEncode({'messages': []}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final response = await NetworkHelper.handleNetworkRequest(
        url: 'https://api.twilio.com/2010-04-01/Accounts/AC123/Messages.json',
        headers: {'Authorization': 'Basic abc'},
        requestType: RequestType.GET,
      );

      expect(response, isA<http.Response>());
      expect(response.statusCode, 200);
    });

    test('createRequest sends POST body and returns http.Response', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.bodyFields['To'], '+15551234567');
        return http.Response(jsonEncode({'sid': 'SM123'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final response = await NetworkHelper.handleNetworkRequest(
        url: 'https://api.twilio.com/2010-04-01/Accounts/AC123/Messages.json',
        headers: {'Authorization': 'Basic abc'},
        body: {'To': '+15551234567', 'Body': 'hi'},
        requestType: RequestType.POST,
      );

      expect(response.statusCode, 201);
    });

    test('throws HttpCallException when POST body is null', () {
      expect(
        () => NetworkHelper.handleNetworkRequest(
          url: 'https://api.twilio.com/test',
          headers: {},
          requestType: RequestType.POST,
        ),
        throwsA(isA<HttpCallException>()),
      );
    });
  });

  group('NetworkRepository.handleRequest', () {
    final repo = _TestRepository();

    test('returns SUCCESS with parsed metadata on 200/201 JSON', () {
      final res = repo.handleRequest(
        response: http.Response(jsonEncode({'sid': 'SM123'}), 201),
        requestType: RequestType.POST,
      );
      expect(res.responseState, ResponseState.SUCCESS);
      expect(res.responseCode, 201);
      expect(res.metadata?['sid'], 'SM123');
      expect(res.errorData, isNull);
    });

    test('handles empty or non-JSON 200 body without throwing', () {
      final emptyRes = repo.handleRequest(
        response: http.Response('', 200),
        requestType: RequestType.GET,
      );
      expect(emptyRes.responseState, ResponseState.SUCCESS);
      expect(emptyRes.metadata, isNull);

      final htmlRes = repo.handleRequest(
        response: http.Response('<html>OK</html>', 200),
        requestType: RequestType.GET,
      );
      expect(htmlRes.responseState, ResponseState.SUCCESS);
      expect(htmlRes.metadata, isNull);
    });

    test('handles non-JSON error body with fallback ErrorData', () {
      final res = repo.handleRequest(
        response:
            http.Response('Bad Gateway', 502, reasonPhrase: 'Bad Gateway'),
        requestType: RequestType.POST,
      );
      expect(res.responseState, ResponseState.FAILED);
      expect(res.responseCode, 502);
      expect(res.errorData?.message, 'Bad Gateway');
      expect(res.errorData?.status, 502);
    });
  });

  group('RequestUtils URL encoding', () {
    test('encodes path segments and query parameters safely', () {
      final url = RequestUtils.generateSpecificSmsUrl('AC../123', 'SM/456');
      expect(url, contains('Accounts/AC..%2F123/Messages/SM%2F456.json'));

      final listUrl = RequestUtils.generateSmsListUrl('AC123', '10&From=evil');
      expect(listUrl, endsWith('?PageSize=10%26From%3Devil'));
    });
  });
}
