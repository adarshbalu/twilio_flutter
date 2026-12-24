# SMS, MMS, WhatsApp & Verify

Covers `TwilioFlutter` (`twilio.sms` / `twilio.flutter`).

## SMS & MMS

```dart
final twilio = TwilioClient(
  accountSid: 'AC...',
  authToken: '...',
  twilioNumber: '+15550000000',
);

// Send SMS or MMS
final res = await twilio.sms.sendSMS(
  toNumber: '+15559998888',
  messageBody: 'Hello from Twilio Flutter!',
  mediaUrl: 'https://example.com/image.png', // optional MMS
  statusCallback: 'https://example.com/status',
  validityPeriod: 600,
);
if (res.isSuccess) {
  print('Message SID: ${res.sid}');
}

// List, fetch, redact, delete, media & feedback
await twilio.sms.getSmsList(pageSize: '20', to: '+15559998888');
await twilio.sms.getSMS('SM...');
await twilio.sms.redactSMS('SM...');
await twilio.sms.deleteSMS('SM...');
await twilio.sms.listMessageMedia('SM...');
await twilio.sms.getMessageMedia('SM...', 'ME...');
await twilio.sms.deleteMessageMedia('SM...', 'ME...');
await twilio.sms.submitMessageFeedback('SM...', outcome: 'confirmed');
```

## WhatsApp

```dart
// Freeform or media message
await twilio.sms.sendWhatsApp(
  toNumber: '+15559998888',
  messageBody: 'Hello on WhatsApp!',
  mediaUrl: 'https://example.com/receipt.pdf',
);

// Approved Content Template
await twilio.sms.sendWhatsApp(
  toNumber: '+15559998888',
  contentSid: 'HX...',
  contentVariables: {'1': 'Order #1024'},
);
```

## Verify v2 (OTP, TOTP & Push MFA)

### Channel OTPs (SMS, WhatsApp, Call, Email)

```dart
final service = await twilio.sms.createVerificationService(serviceName: 'MyApp');
final serviceSid = service.sid!;

await twilio.sms.sendVerificationCode(
  verificationServiceId: serviceSid,
  recipient: '+15559998888',
  verificationChannel: VerificationChannel.SMS,
);

final check = await twilio.sms.verifyCode(
  verificationServiceId: serviceSid,
  recipient: '+15559998888',
  code: '123456',
);
```

### TOTP & Push Factors / Challenges

```dart
// Enroll a TOTP authenticator app factor
final factor = await twilio.sms.createFactor(
  verificationServiceId: serviceSid,
  identity: 'user_uuid_123',
  friendlyName: 'Authenticator App',
  factorType: 'totp',
);
final qrUri = factor.metadata?['binding']?['uri'];
final factorSid = factor.sid!;

// Verify the factor and issue challenges
await twilio.sms.verifyFactor(
  verificationServiceId: serviceSid,
  identity: 'user_uuid_123',
  factorSid: factorSid,
  authPayload: '123456',
);

final challenge = await twilio.sms.createChallenge(
  verificationServiceId: serviceSid,
  identity: 'user_uuid_123',
  factorSid: factorSid,
  message: 'Approve sign-in',
  details: {'ip': '203.0.113.10'},
);
await twilio.sms.getChallenge(
  verificationServiceId: serviceSid,
  identity: 'user_uuid_123',
  challengeSid: challenge.sid!,
);
```
