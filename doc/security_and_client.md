# Security, Access Tokens, Webhooks & Logging

## Access Token (JWT) Generator (`TwilioAccessToken`)

Generate short-lived HS256 JWTs for Twilio Video, Voice, Conversations, Sync, or TaskRouter client SDKs using an API Key SID & Secret:

```dart
final token = TwilioAccessToken(
  accountSid: 'AC...',
  apiKeySid: 'SK...',
  apiKeySecret: 'your_api_key_secret',
  identity: 'alice',
  ttl: const Duration(hours: 1),
);
token.addGrant(VideoGrant(room: 'daily-standup'));
token.addGrant(VoiceGrant(incomingAllow: true));

final jwt = token.toJwt();
```

## Webhook Signature Verification (`TwilioWebhookVerifier`)

Validate `X-Twilio-Signature` headers on incoming Twilio webhooks in Dart backends:

```dart
final verifier = TwilioWebhookVerifier(authToken: 'your_auth_token');
final isValid = verifier.validateRequest(
  url: 'https://example.com/twilio/webhook',
  params: postParams,
  expectedSignature: requestHeaders['x-twilio-signature'] ?? '',
);
```

## Structured Logging (`LogHelper`)

Enable structured, PII-safe HTTP and error logging via `package:logging`:

```dart
LogHelper.configure(
  level: Level.FINE,
  onRecord: (record) {
    print('[${record.level.name}] ${record.loggerName}: ${record.message}');
  },
);
```

## Unified Client & Zone-Scoped HTTP Client (`TwilioClient`)

`TwilioClient` lazily initializes all sub-clients and supports `withHttpClient(...)` for isolated testing or custom HTTP transport without mutating global `GetIt` state:

```dart
final client = TwilioClient(
  accountSid: 'AC...',
  authToken: '...',
  httpClient: customClient,
);
final res = await client.withHttpClient(
  () => client.sms.sendSMS(toNumber: '+15559998888', messageBody: 'Hi'),
);
```
