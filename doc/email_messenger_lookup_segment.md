# Email (SendGrid), Messenger, Lookup & Segment

## SendGrid Email, Contacts, Templates & Suppressions (`TwilioEmail`)

```dart
final email = twilio.email('SG...');

// Transactional email
await email.sendEmail(
  fromEmail: 'noreply@example.com',
  toEmail: 'user@example.com',
  subject: 'Welcome!',
  htmlBody: '<h1>Hello!</h1>',
);

// Marketing contacts, lists, templates & suppressions
await email.upsertContacts(
  contacts: [{'email': 'user@example.com', 'first_name': 'Alice'}],
  listIds: ['list_1'],
);
await email.searchContacts("email LIKE 'user%'");
await email.createList('Newsletter');
await email.listTemplates(generations: 'dynamic');
await email.listBounces();
await email.listGlobalUnsubscribes();
```

## Facebook Messenger (`TwilioMessenger`)

```dart
await twilio.messenger('PAGE_ID').sendMessenger(
  toNumber: 'RECIPIENT_PSID',
  messageBody: 'Hello from Messenger!',
);
```

## Lookup v2 (`TwilioLookup`)

```dart
final lookup = await twilio.lookup.lookupPhoneNumber(
  phoneNumber: '+15559998888',
  fields: ['line_type_intelligence'],
);
```

## Twilio Segment HTTP Tracking API (`TwilioSegment`)

```dart
final segment = twilio.segment('WRITE_KEY'); // or euRegion: true

await segment.identify(userId: 'u1', traits: {'plan': 'pro'});
await segment.track(
  userId: 'u1',
  event: 'Order Completed',
  properties: {'revenue': 49.0, 'currency': 'USD'},
);
await segment.screen(userId: 'u1', name: 'Checkout');
await segment.batch([
  {'type': 'track', 'userId': 'u1', 'event': 'App Opened'},
]);
```
