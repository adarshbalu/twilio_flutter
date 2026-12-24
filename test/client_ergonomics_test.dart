import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

void main() {
  tearDown(() async {
    await locator.reset();
  });

  group('TwilioClient unified facade', () {
    test('shares credentials and supports per-client httpClient via zone',
        () async {
      final mockClient = MockClient((request) async {
        return http.Response(
            jsonEncode({'sid': 'SM_UNIFIED', 'status': 'queued'}), 201);
      });

      final client = TwilioClient(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
        messagingServiceSid: 'MG123',
        sendGridApiKey: 'SG.key',
        syncServiceSid: 'IS123',
        httpClient: mockClient,
      );

      final res = await client.withHttpClient(() => client.sms.sendSMS(
            toNumber: '+15559998888',
            messageBody: 'Unified!',
          ));

      expect(res.isSuccess, isTrue);
      expect(res.isFailed, isFalse);
      expect(res.sid, 'SM_UNIFIED');
      expect(res.status, 'queued');
      expect(res.errorMessage, isNull);

      expect(client.voice, isA<TwilioVoice>());
      expect(client.lookup, isA<TwilioLookup>());
      expect(client.account, isA<TwilioAccount>());
      expect(client.content, isA<TwilioContent>());
      expect(client.conversations, isA<TwilioConversations>());
      expect(client.studio, isA<TwilioStudio>());
      expect(client.messagingService(), isA<TwilioMessagingService>());
      expect(client.email(), isA<TwilioEmail>());
      expect(client.sync(), isA<TwilioSync>());
    });

    test('TwilioFlutter and TwilioVoice allow omitting twilioNumber', () async {
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode({'messages': []}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final flutter = TwilioFlutter(accountSid: 'AC123', authToken: 'token');
      final voice = TwilioVoice(accountSid: 'AC123', authToken: 'token');

      final res = await flutter.getSmsList();
      final calls = await voice.getCallList();
      expect(res.isSuccess, isTrue);
      expect(calls.isSuccess, isTrue);
    });
  });

  group('ErrorData.fromJson & TwilioResponse helpers', () {
    test('parses SendGrid errors array and string error codes safely', () {
      final sgErr = ErrorData.fromJson({
        'errors': [
          {'message': 'The from address does not match a verified Sender'}
        ],
        'status': '403',
        'code': '1001',
      });
      expect(
          sgErr.message, 'The from address does not match a verified Sender');
      expect(sgErr.status, 403);
      expect(sgErr.code, 1001);

      final res = TwilioResponse.fromJson(
        responseCode: 403,
        errorData: sgErr,
      );
      expect(res.isFailed, isTrue);
      expect(res.isSuccess, isFalse);
      expect(res.errorMessage,
          'The from address does not match a verified Sender');
    });
  });
}
