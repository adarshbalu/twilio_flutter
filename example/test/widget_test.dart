import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:example/main.dart';
import 'package:example/state/twilio_app_state.dart';

void main() {
  testWidgets('Navigates across all feature tabs', (WidgetTester tester) async {
    await tester.pumpWidget(TwilioExampleApp());

    expect(find.text('Twilio Flutter Explorer'), findsOneWidget);
    expect(find.text('SMS & MMS'), findsOneWidget);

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

  testWidgets('Generates JWT locally and sends mocked SMS',
      (WidgetTester tester) async {
    final mockClient = MockClient((http.Request request) async {
      return http.Response(
        jsonEncode({'sid': 'SM123456', 'status': 'queued'}),
        201,
      );
    });

    final state = TwilioAppState(
      accountSid: 'AC_TEST_ACCOUNT_SID',
      authToken: 'test_auth_token',
      twilioNumber: '+15550000000',
      httpClient: mockClient,
    );

    await tester.pumpWidget(TwilioExampleApp(appState: state));

    await tester.tap(find.text('Send SMS / MMS'));
    await tester.pumpAndSettle();

    expect(find.text('SID: SM123456'), findsOneWidget);
    expect(find.text('Status: queued'), findsOneWidget);

    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Generate HS256 JWT'),
      300,
    );
    await tester.tap(find.text('Generate HS256 JWT'));
    await tester.pumpAndSettle();

    expect(find.text('Copy JWT'), findsOneWidget);
  });
}
