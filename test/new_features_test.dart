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

  group('SMS management & MMS options', () {
    test('deleteSMS, redactSMS, sendSMS MMS options, and getSmsList filters',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') {
          return http.Response('', 204);
        }
        return http.Response(jsonEncode({'sid': 'SM1', 'body': ''}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      await twilio.sendSMS(
        toNumber: '+15559998888',
        messageBody: 'With media',
        mediaUrl: 'https://example.com/pic.png',
        statusCallback: 'https://example.com/cb',
        validityPeriod: 600,
      );
      await twilio.getSmsList(
        pageSize: '15',
        to: '+15559998888',
        from: '+15550000000',
        dateSent: '2026-12-25',
        pageToken: 'PT123',
      );
      final redactRes = await twilio.redactSMS('SM1');
      final delRes = await twilio.deleteSMS('SM1');

      expect(requests[0].bodyFields['MediaUrl'], 'https://example.com/pic.png');
      expect(
          requests[0].bodyFields['StatusCallback'], 'https://example.com/cb');
      expect(requests[0].bodyFields['ValidityPeriod'], '600');

      expect(requests[1].url.queryParameters['PageSize'], '15');
      expect(requests[1].url.queryParameters['To'], '+15559998888');
      expect(requests[1].url.queryParameters['PageToken'], 'PT123');

      expect(requests[2].method, 'POST');
      expect(requests[2].bodyFields['Body'], '');
      expect(redactRes.responseState, ResponseState.SUCCESS);

      expect(requests[3].method, 'DELETE');
      expect(delRes.responseCode, 204);
      expect(delRes.responseState, ResponseState.SUCCESS);
    });
  });

  group('Verify enhancements', () {
    test('supports EMAIL channel, locale, customFriendlyName, and cancel',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        return http.Response(
            jsonEncode({'sid': 'VE1', 'status': 'canceled'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      await twilio.sendVerificationCode(
        verificationServiceId: 'VA123',
        recipient: 'user@example.com',
        verificationChannel: VerificationChannel.EMAIL,
        locale: 'en',
        customFriendlyName: 'MyApp',
      );
      await twilio.cancelVerification(
        verificationServiceId: 'VA123',
        verificationSid: 'VE1',
      );

      expect(requests[0].bodyFields['Channel'], 'email');
      expect(requests[0].bodyFields['Locale'], 'en');
      expect(requests[0].bodyFields['CustomFriendlyName'], 'MyApp');
      expect(requests[1].url.path, '/v2/Services/VA123/Verifications/VE1');
      expect(requests[1].bodyFields['Status'], 'canceled');
    });
  });

  group('TwilioEmail enhancements', () {
    test('supports cc, bcc, replyTo, attachments, and dynamic templates',
        () async {
      late Map<String, dynamic> payload;
      final mockClient = MockClient((request) async {
        payload = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response('', 202);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final email = TwilioEmail(apiKey: 'SG.key');
      final res = await email.sendEmail(
        fromEmail: 'from@example.com',
        toEmail: 'to@example.com',
        cc: ['cc@example.com'],
        bcc: ['bcc@example.com'],
        replyTo: 'reply@example.com',
        templateId: 'd-123456',
        dynamicTemplateData: {'name': 'Ada'},
        attachments: [
          {'content': 'aGk=', 'filename': 'hi.txt', 'type': 'text/plain'}
        ],
      );

      expect(res.responseState, ResponseState.SUCCESS);
      expect(payload['template_id'], 'd-123456');
      expect(payload['reply_to'], {'email': 'reply@example.com'});
      expect(payload['personalizations'][0]['cc'], [
        {'email': 'cc@example.com'}
      ]);
      expect(payload['personalizations'][0]['bcc'], [
        {'email': 'bcc@example.com'}
      ]);
      expect(payload['personalizations'][0]['dynamic_template_data'],
          {'name': 'Ada'});
      expect((payload['attachments'] as List).length, 1);
    });
  });

  group('TwilioLookup', () {
    test('lookupPhoneNumber builds Lookup v2 request', () async {
      late Uri capturedUrl;
      final mockClient = MockClient((request) async {
        capturedUrl = request.url;
        return http.Response(
            jsonEncode({'phone_number': '+15551234567', 'valid': true}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final lookup = TwilioLookup(accountSid: 'AC123', authToken: 'token');
      final res = await lookup.lookupPhoneNumber(
        phoneNumber: '+15551234567',
        fields: ['line_type_intelligence', 'caller_name'],
        countryCode: 'US',
      );

      expect(res.responseState, ResponseState.SUCCESS);
      expect(capturedUrl.host, 'lookups.twilio.com');
      expect(capturedUrl.path, '/v2/PhoneNumbers/%2B15551234567');
      expect(capturedUrl.queryParameters['Fields'],
          'line_type_intelligence,caller_name');
      expect(capturedUrl.queryParameters['CountryCode'], 'US');
    });
  });

  group('TwilioMessagingService admin', () {
    test('create, list, fetch, update, delete, and sender pool operations',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') {
          return http.Response('', 204);
        }
        return http.Response(jsonEncode({'sid': 'MG123'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      await TwilioMessagingService.createService(
        accountSid: 'AC123',
        authToken: 'token',
        friendlyName: 'MyService',
      );
      await TwilioMessagingService.listServices(
        accountSid: 'AC123',
        authToken: 'token',
        pageSize: '5',
      );

      final svc = TwilioMessagingService(
        accountSid: 'AC123',
        authToken: 'token',
        messagingServiceSid: 'MG123',
      );
      await svc.fetchService();
      await svc.updateService(friendlyName: 'Updated');
      await svc.addPhoneNumber('PN123');
      await svc.listPhoneNumbers();
      await svc.removePhoneNumber('PN123');
      await svc.addAlphaSender('MYBRAND');
      await svc.listAlphaSenders();
      await svc.removeAlphaSender('AI123');
      await svc.deleteService();

      expect(requests[0].url.toString(),
          'https://messaging.twilio.com/v1/Services');
      expect(requests[1].url.queryParameters['PageSize'], '5');
      expect(requests[2].url.path, '/v1/Services/MG123');
      expect(requests[3].bodyFields['FriendlyName'], 'Updated');
      expect(requests[4].bodyFields['PhoneNumberSid'], 'PN123');
      expect(requests[6].method, 'DELETE');
      expect(requests[7].bodyFields['AlphaSender'], 'MYBRAND');
      expect(requests[9].method, 'DELETE');
      expect(requests[10].method, 'DELETE');
    });
  });

  group('TwilioVoice', () {
    test('makeCall, getCall, getCallList, and updateCall work', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        return http.Response(jsonEncode({'sid': 'CA123'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final voice = TwilioVoice(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      await voice.makeCall(
        toNumber: '+15559998888',
        twiml: '<Response><Say>Hi</Say></Response>',
      );
      await voice.getCall('CA123');
      await voice.getCallList(pageSize: '10', status: 'completed');
      await voice.updateCall(callSid: 'CA123', status: 'completed');

      expect(requests[0].url.path, '/2010-04-01/Accounts/AC123/Calls.json');
      expect(requests[0].bodyFields['Twiml'],
          '<Response><Say>Hi</Say></Response>');
      expect(
          requests[1].url.path, '/2010-04-01/Accounts/AC123/Calls/CA123.json');
      expect(requests[2].url.queryParameters['Status'], 'completed');
      expect(requests[3].bodyFields['Status'], 'completed');
    });

    test(
        'makeCall throws TwilioFlutterException when twiml and url are missing',
        () async {
      final voice = TwilioVoice(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );
      expect(
        () => voice.makeCall(toNumber: '+15559998888'),
        throwsA(isA<TwilioFlutterException>()),
      );
    });
  });
}
