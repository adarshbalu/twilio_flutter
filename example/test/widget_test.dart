import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

import 'package:example/main.dart';
import 'package:example/state/twilio_app_state.dart';

TwilioAppState _createMockedState(List<http.Request> capturedRequests) {
  final mockClient = MockClient((http.Request request) async {
    capturedRequests.add(request);
    final url = request.url.toString();

    if (url.contains('api.sendgrid.com/v3/mail/send')) {
      return http.Response('', 202);
    }
    if (url.contains('content.twilio.com/v1/Content')) {
      return http.Response(
        jsonEncode({'sid': 'HX_TEST_1', 'friendly_name': 'order_update'}),
        201,
      );
    }
    if (url.contains('lookups.twilio.com/v2/PhoneNumbers')) {
      return http.Response(
        jsonEncode({'phone_number': '+15559998888', 'valid': true}),
        200,
      );
    }
    if (url.contains('verify.twilio.com/v2/Services') &&
        url.endsWith('/Services')) {
      return http.Response(
        jsonEncode({'sid': 'VA_TEST_1', 'friendly_name': 'My Verify Service'}),
        201,
      );
    }
    if (url.contains('/Verifications')) {
      return http.Response(
        jsonEncode({'sid': 'VE_TEST_1', 'status': 'pending'}),
        201,
      );
    }
    if (url.contains('/Factors')) {
      return http.Response(
        jsonEncode({'sid': 'YF_TEST_1', 'status': 'unverified'}),
        201,
      );
    }
    if (url.contains('/Calls.json')) {
      return http.Response(
        jsonEncode({'sid': 'CA_TEST_1', 'status': 'queued'}),
        201,
      );
    }
    if (url.contains('video.twilio.com/v1/Rooms')) {
      return http.Response(
        jsonEncode({'sid': 'RM_TEST_1', 'status': 'in-progress'}),
        201,
      );
    }
    if (url.contains('conversations.twilio.com/v1/Conversations')) {
      return http.Response(
        jsonEncode({'sid': 'CH_TEST_1', 'friendly_name': 'Support #42'}),
        201,
      );
    }
    if (url.contains('/Accounts.json') && request.method == 'POST') {
      return http.Response(
        jsonEncode({'sid': 'AC_SUB_TEST_1', 'status': 'active'}),
        201,
      );
    }
    if (url.contains('monitor.twilio.com/v1/Alerts')) {
      return http.Response(jsonEncode({'alerts': []}), 200);
    }
    if (url.contains('api.segment.io/v1/track')) {
      return http.Response(jsonEncode({'success': true}), 200);
    }
    if (url.contains('/Messages.json')) {
      final body = request.body;
      if (body.contains('whatsapp%3A')) {
        return http.Response(
          jsonEncode({'sid': 'SM_WA_1', 'status': 'queued'}),
          201,
        );
      }
      if (body.contains('messenger%3A')) {
        return http.Response(
          jsonEncode({'sid': 'SM_MSG_1', 'status': 'queued'}),
          201,
        );
      }
      return http.Response(
        jsonEncode({'sid': 'SM_SMS_1', 'status': 'queued'}),
        201,
      );
    }

    return http.Response(jsonEncode({'ok': true}), 200);
  });

  return TwilioAppState(
    accountSid: 'AC_TEST_ACCOUNT_SID',
    authToken: 'test_auth_token',
    twilioNumber: '+15550000000',
    messagingServiceSid: 'MG_TEST_SERVICE_SID',
    messengerId: 'PAGE_TEST_ID',
    sendGridApiKey: 'SG_TEST_KEY',
    syncServiceSid: 'IS_TEST_SYNC_SID',
    segmentWriteKey: 'SEG_TEST_KEY',
    apiKeySid: 'SK_TEST_KEY_SID',
    apiKeySecret: 'test_api_key_secret',
    httpClient: mockClient,
  );
}

Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _expectResponseText(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    -250,
    scrollable: find.byType(Scrollable).first,
  );
  expect(find.text(text), findsOneWidget);
}

void main() {
  testWidgets('Navigates across all feature tabs and updates credentials',
      (WidgetTester tester) async {
    await tester.pumpWidget(TwilioExampleApp());

    expect(find.text('Twilio Flutter Explorer'), findsOneWidget);
    expect(find.text('SMS & MMS'), findsOneWidget);

    await tester.tap(find.text('Credentials'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Account SID (AC...)'),
      'AC_CUSTOM_SID',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Auth Token'),
      'custom_token',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('TwilioClient configured (AC_CUSTOM_SID)'),
      findsOneWidget,
    );

    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Access Token (JWT) Generator'), findsOneWidget);

    await tester.tap(find.text('Voice/Video'));
    await tester.pumpAndSettle();
    expect(find.text('Programmable Voice'), findsOneWidget);

    await tester.tap(find.text('Email/Lookup'));
    await tester.pumpAndSettle();
    expect(find.text('SendGrid Email & Marketing'), findsOneWidget);

    await tester.tap(find.text('Platform'));
    await tester.pumpAndSettle();
    expect(find.text('Account, Phone Numbers & Usage'), findsOneWidget);
  });

  testWidgets('Messaging tab sends SMS, WhatsApp, Messenger & Scheduled SMS',
      (WidgetTester tester) async {
    final requests = <http.Request>[];
    final state = _createMockedState(requests);

    await tester.pumpWidget(TwilioExampleApp(appState: state));

    // SMS
    await _scrollAndTap(tester, find.text('Send SMS / MMS'));
    await _expectResponseText(tester, 'SID: SM_SMS_1');

    // WhatsApp
    await _scrollAndTap(tester, find.text('Send Freeform'));
    await _expectResponseText(tester, 'SID: SM_WA_1');

    // Messenger
    await tester.scrollUntilVisible(
      find.widgetWithText(TextField, 'Recipient PSID'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Recipient PSID'),
      'PSID_12345',
    );
    await _scrollAndTap(tester, find.text('Send Messenger'));
    await _expectResponseText(tester, 'SID: SM_MSG_1');

    // Messaging Service Scheduled SMS
    await _scrollAndTap(tester, find.text('Schedule SMS'));
    expect(requests.length, 4);
  });

  testWidgets('Verify & Security tab tests OTP, Factor, JWT & Webhook Verifier',
      (WidgetTester tester) async {
    final requests = <http.Request>[];
    final state = _createMockedState(requests);

    await tester.pumpWidget(TwilioExampleApp(appState: state));
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    // Create Verify Service -> Send OTP
    await _scrollAndTap(tester, find.text('Create Verify Service'));
    await _expectResponseText(tester, 'SID: VA_TEST_1');

    await _scrollAndTap(tester, find.text('Send OTP'));
    await _expectResponseText(tester, 'SID: VE_TEST_1');

    // Create TOTP Factor
    await _scrollAndTap(tester, find.text('Create TOTP Factor'));
    await _expectResponseText(tester, 'SID: YF_TEST_1');

    // Offline JWT Generator
    await _scrollAndTap(tester, find.text('Generate HS256 JWT'));
    expect(find.text('Copy JWT'), findsOneWidget);

    // Offline Webhook Verifier
    final verifier = TwilioWebhookVerifier(authToken: 'test_auth_token');
    final sig = verifier.computeSignature(
      'https://example.com/twilio/webhook',
      const {'From': '+15550000000', 'Body': 'Hello'},
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextField, 'X-Twilio-Signature Header'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'X-Twilio-Signature Header'),
      sig,
    );
    await _scrollAndTap(tester, find.text('Validate Signature'));
    expect(
      find.text('VALID: Signature matches X-Twilio-Signature.'),
      findsOneWidget,
    );
  });

  testWidgets('Voice, Video & Conversations tab executes API actions',
      (WidgetTester tester) async {
    final requests = <http.Request>[];
    final state = _createMockedState(requests);

    await tester.pumpWidget(TwilioExampleApp(appState: state));
    await tester.tap(find.text('Voice/Video'));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, find.text('Make Call'));
    await _expectResponseText(tester, 'SID: CA_TEST_1');

    await _scrollAndTap(tester, find.text('Create Room'));
    await _expectResponseText(tester, 'SID: RM_TEST_1');

    await _scrollAndTap(tester, find.text('Create Conversation'));
    await _expectResponseText(tester, 'SID: CH_TEST_1');
  });

  testWidgets('Email, Content & Lookup tab executes API actions',
      (WidgetTester tester) async {
    final requests = <http.Request>[];
    final state = _createMockedState(requests);

    await tester.pumpWidget(TwilioExampleApp(appState: state));
    await tester.tap(find.text('Email/Lookup'));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, find.text('Send Email'));
    await _expectResponseText(tester, 'SUCCESS (202)');

    await _scrollAndTap(tester, find.text('Create Content'));
    await _expectResponseText(tester, 'SID: HX_TEST_1');

    await _scrollAndTap(tester, find.text('Lookup Phone Number'));
    await _expectResponseText(tester, 'SUCCESS (200)');
  });

  testWidgets('Platform & Analytics tab executes Account, Monitor & Segment',
      (WidgetTester tester) async {
    final requests = <http.Request>[];
    final state = _createMockedState(requests);

    await tester.pumpWidget(TwilioExampleApp(appState: state));
    await tester.tap(find.text('Platform'));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, find.text('Create Subaccount'));
    await _expectResponseText(tester, 'SID: AC_SUB_TEST_1');

    await _scrollAndTap(tester, find.text('Monitor Alerts'));
    await _expectResponseText(tester, 'SUCCESS (200)');

    await _scrollAndTap(tester, find.text('Track'));
    await _expectResponseText(tester, 'SUCCESS (200)');
  });
}
