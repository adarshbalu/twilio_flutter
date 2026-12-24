# Messaging Services & Content API

## Messaging Services (`TwilioMessagingService`)

```dart
final ms = twilio.messagingService('MG...');

// Send immediate or scheduled SMS / WhatsApp
await ms.sendSms(toNumber: '+15559998888', messageBody: 'Hello');
final scheduled = await ms.sendScheduledSms(
  toNumber: '+15559998888',
  messageBody: 'Reminder!',
  sendAt: '2026-12-31T10:00:00Z',
);
await ms.cancelScheduledSms(messageSid: scheduled.sid!);

await ms.sendWhatsAppMessage(toNumber: '+15559998888', messageBody: 'Hi');
await ms.sendScheduledWhatsAppMessage(
  toNumber: '+15559998888',
  messageBody: 'Scheduled WA',
  sendAt: '2026-12-31T10:00:00Z',
);

// Manage services & sender pools
await TwilioMessagingService.createService(
  accountSid: 'AC...',
  authToken: '...',
  friendlyName: 'Alerts Service',
);
await ms.addPhoneNumber('PN...');
await ms.listPhoneNumbers();
await ms.addAlphaSender('MYAPP');
await ms.listAlphaSenders();
```

## Content Templates (`TwilioContent`)

```dart
final content = twilio.content;

final created = await content.createContent(
  friendlyName: 'order_update',
  language: 'en',
  types: {
    'twilio/text': {'body': 'Hi {{1}}, your order {{2}} shipped!'},
  },
);
await content.listContent(pageSize: '20');
await content.getContent(created.sid!);
await content.deleteContent(created.sid!);
```
