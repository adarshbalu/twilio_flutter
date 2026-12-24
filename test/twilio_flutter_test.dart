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

  group('TwilioFlutter with MockClient', () {
    test('sendSMS and getSmsList work end-to-end', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'POST') {
          expect(request.bodyFields['From'], '+15550001111');
          expect(request.bodyFields['To'], '+15559998888');
          expect(request.bodyFields['Body'], 'Hello');
          return http.Response(jsonEncode({'sid': 'SM1'}), 201);
        }
        expect(request.url.queryParameters['PageSize'], '10');
        return http.Response(jsonEncode({'messages': []}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      final sendRes = await twilio.sendSMS(
        toNumber: '+15559998888',
        messageBody: 'Hello',
        fromNumber: '+15550001111',
      );
      expect(sendRes.responseState, ResponseState.SUCCESS);
      expect(sendRes.metadata?['sid'], 'SM1');

      final listRes = await twilio.getSmsList(pageSize: '10');
      expect(listRes.responseState, ResponseState.SUCCESS);
      expect(listRes.metadata?['messages'], isEmpty);
    });

    test('sendWhatsApp forwards custom fromNumber', () async {
      final mockClient = MockClient((request) async {
        expect(request.bodyFields['From'], 'whatsapp:+15550002222');
        expect(request.bodyFields['To'], 'whatsapp:+15559998888');
        return http.Response(jsonEncode({'sid': 'SM2'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      final res = await twilio.sendWhatsApp(
        toNumber: '+15559998888',
        messageBody: 'Hi WA',
        fromNumber: '+15550002222',
      );
      expect(res.responseState, ResponseState.SUCCESS);
    });

    test('verifyCode returns SUCCESS when approved and FAILED when pending',
        () async {
      final mockClient = MockClient((request) async {
        final code = request.bodyFields['Code'];
        if (code == '123456') {
          return http.Response(
              jsonEncode({'status': 'approved', 'valid': true}), 200);
        }
        return http.Response(
            jsonEncode({'status': 'pending', 'valid': false}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      final validRes = await twilio.verifyCode(
        verificationServiceId: 'VA123',
        recipient: '+15559998888',
        code: '123456',
      );
      expect(validRes.responseState, ResponseState.SUCCESS);
      expect(validRes.metadata?['status'], 'approved');
      expect(validRes.errorData, isNull);

      final invalidRes = await twilio.verifyCode(
        verificationServiceId: 'VA123',
        recipient: '+15559998888',
        code: '000000',
      );
      expect(invalidRes.responseState, ResponseState.FAILED);
      expect(invalidRes.metadata?['status'], 'pending');
      expect(
          invalidRes.errorData?.message, contains('invalid or expired code'));
    });

    test('sendWhatsApp supports mediaUrl and contentSid templates', () async {
      final bodies = <Map<String, String>>[];
      final mockClient = MockClient((request) async {
        bodies.add(request.bodyFields);
        return http.Response(jsonEncode({'sid': 'SM_WA'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      await twilio.sendWhatsApp(
        toNumber: '+15559998888',
        messageBody: 'Check this image',
        mediaUrl: 'https://example.com/image.png',
      );
      await twilio.sendWhatsApp(
        toNumber: '+15559998888',
        contentSid: 'HX123456',
        contentVariables: {'1': 'Ada'},
      );

      expect(bodies[0]['MediaUrl'], 'https://example.com/image.png');
      expect(bodies[0]['Body'], 'Check this image');
      expect(bodies[1]['ContentSid'], 'HX123456');
      expect(bodies[1]['ContentVariables'], '{"1":"Ada"}');
      expect(bodies[1].containsKey('Body'), isFalse);
    });

    test('subaccountSid scopes request URL while keeping master auth',
        () async {
      late Uri capturedUrl;
      late String authHeader;
      final mockClient = MockClient((request) async {
        capturedUrl = request.url;
        authHeader = request.headers['Authorization'] ?? '';
        return http.Response(jsonEncode({'sid': 'SM_SUB'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC_MASTER',
        authToken: 'master_token',
        twilioNumber: '+15550000000',
        subaccountSid: 'AC_SUB',
      );

      await twilio.sendSMS(
        toNumber: '+15559998888',
        messageBody: 'From subaccount',
        fromNumber: 'MyBrand',
      );

      expect(capturedUrl.path, '/2010-04-01/Accounts/AC_SUB/Messages.json');
      final expectedAuth =
          'Basic ${base64Encode(utf8.encode('AC_MASTER:master_token'))}';
      expect(authHeader, expectedAuth);
    });

    test(
        'getSMS, changeDefaultTwilioNumber, createVerificationService, and sendVerificationCode work',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/Services')) {
          return http.Response(jsonEncode({'sid': 'VA_NEW'}), 201);
        }
        return http.Response(
            jsonEncode({'sid': 'SM_ONE', 'status': 'pending'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );
      twilio.changeDefaultTwilioNumber('+15551112222');

      final smsRes = await twilio.getSMS('SM_ONE');
      expect(smsRes.responseState, ResponseState.SUCCESS);
      expect(requests[0].url.path,
          '/2010-04-01/Accounts/AC123/Messages/SM_ONE.json');

      final svcRes =
          await twilio.createVerificationService(serviceName: 'AuthSvc');
      expect(svcRes.metadata?['sid'], 'VA_NEW');

      await twilio.sendVerificationCode(
        verificationServiceId: 'VA_NEW',
        recipient: '+15559998888',
        verificationChannel: VerificationChannel.CALL,
      );
      expect(requests[2].bodyFields['Channel'], 'call');
    });
  });

  group('TwilioMessagingService with MockClient', () {
    test(
        'sendSms, cancelScheduledSms, sendWhatsAppMessage, and cancelScheduledWhatsAppMessage work',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        return http.Response(
            jsonEncode({'sid': 'SM_MS', 'status': 'canceled'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final service = TwilioMessagingService(
        accountSid: 'AC123',
        authToken: 'token',
        messagingServiceSid: 'MG123',
      );

      await service.sendSms(
        toNumber: '+15559998888',
        messageBody: 'Hi',
        fromNumber: 'MyBrand',
      );
      await service.cancelScheduledSms(messageSid: 'SM_SCH_1');
      await service.sendWhatsAppMessage(
        toNumber: '+15559998888',
        contentSid: 'HX999',
      );
      await service.cancelScheduledWhatsAppMessage(messageSid: 'SM_SCH_2');

      expect(requests[0].bodyFields['From'], 'MyBrand');
      expect(requests[1].bodyFields['Status'], 'canceled');
      expect(requests[2].bodyFields['ContentSid'], 'HX999');
      expect(requests[3].bodyFields['Status'], 'canceled');
    });
    test('sendScheduledSms and sendScheduledWhatsAppMessage forward fromNumber',
        () async {
      final bodies = <Map<String, String>>[];
      final mockClient = MockClient((request) async {
        bodies.add(request.bodyFields);
        return http.Response(jsonEncode({'sid': 'SM3'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final service = TwilioMessagingService(
        accountSid: 'AC123',
        authToken: 'token',
        messagingServiceSid: 'MG123',
      );

      final sendAt = DateTime.now()
          .toUtc()
          .add(const Duration(minutes: 25))
          .toIso8601String();

      await service.sendScheduledSms(
        toNumber: '+15559998888',
        messageBody: 'Scheduled SMS',
        sendAt: sendAt,
        fromNumber: '+15550003333',
      );
      await service.sendScheduledWhatsAppMessage(
        toNumber: '+15559998888',
        messageBody: 'Scheduled WA',
        sendAt: sendAt,
        fromNumber: '+15550004444',
      );

      expect(bodies[0]['From'], '+15550003333');
      expect(bodies[0]['ScheduleType'], 'fixed');
      expect(bodies[1]['From'], 'whatsapp:+15550004444');
    });
  });

  group('TwilioMessenger with MockClient', () {
    test('sendMessenger prefixes messenger: on From and To', () async {
      final fromValues = <String>[];
      final mockClient = MockClient((request) async {
        fromValues.add(request.bodyFields['From']!);
        expect(request.bodyFields['To'], 'messenger:user456');
        return http.Response(jsonEncode({'sid': 'SM4'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final messenger = TwilioMessenger(
        accountSid: 'AC123',
        authToken: 'token',
        messengerId: 'page123',
      );

      final res = await messenger.sendMessenger(
        recipient: 'user456',
        messageBody: 'Hi FB',
      );
      expect(res.responseState, ResponseState.SUCCESS);

      messenger.changeDefaultMessengerId('page789');
      await messenger.sendMessenger(
        recipient: 'user456',
        messageBody: 'Hi again',
      );
      expect(fromValues, ['messenger:page123', 'messenger:page789']);
    });
  });

  group('TwilioEmail with MockClient', () {
    test('sendEmail handles SendGrid error response', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Unauthorized', 'code': 401}),
          401,
        );
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final email = TwilioEmail(apiKey: 'SG.bad-key');
      final res = await email.sendEmail(
        fromEmail: 'from@example.com',
        toEmail: 'to@example.com',
        subject: 'Fail',
        textBody: 'Hi',
      );
      expect(res.responseState, ResponseState.FAILED);
      expect(res.responseCode, 401);
      expect(res.errorData?.message, 'Unauthorized');
    });

    test('TwilioResponse.toString formats cleanly', () {
      final res = TwilioResponse.fromJson(
        responseCode: 200,
        metadata: {'sid': 'SM1'},
      );
      expect(res.toString(), contains('errorData: null'));
      expect(res.toString(), contains('responseState: ResponseState.SUCCESS'));
    });
    test('sendEmail sends SendGrid JSON payload and handles 202 Accepted',
        () async {
      late Map<String, dynamic> capturedPayload;
      late Map<String, String> capturedHeaders;
      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'https://api.sendgrid.com/v3/mail/send');
        capturedHeaders = request.headers;
        capturedPayload = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response('', 202);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final email = TwilioEmail(apiKey: 'SG.test-key');
      final res = await email.sendEmail(
        fromEmail: 'from@example.com',
        fromName: 'Sender',
        toEmail: 'to@example.com',
        toName: 'Recipient',
        subject: 'Hello',
        textBody: 'Hi there',
        htmlBody: '<p>Hi there</p>',
      );

      expect(res.responseState, ResponseState.SUCCESS);
      expect(res.responseCode, 202);
      expect(capturedHeaders['Authorization'], 'Bearer SG.test-key');
      expect(capturedPayload['subject'], 'Hello');
      expect(capturedPayload['from'],
          {'email': 'from@example.com', 'name': 'Sender'});
      expect((capturedPayload['content'] as List).length, 2);
    });

    test('sendEmail throws TwilioFlutterException when body is missing',
        () async {
      final email = TwilioEmail(apiKey: 'SG.test-key');
      expect(
        () => email.sendEmail(
          fromEmail: 'from@example.com',
          toEmail: 'to@example.com',
          subject: 'Empty',
        ),
        throwsA(isA<TwilioFlutterException>()),
      );
    });
  });
}
