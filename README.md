# Twilio Flutter

A pure-Dart package for all Flutter and Dart platforms that integrates Twilio, SendGrid, and Segment REST APIs.

## Installation

Add `twilio_flutter` to your `pubspec.yaml`:

```yaml
dependencies:
  twilio_flutter: ^2.1.0
```

## Quick Start

Use `TwilioClient` as a single unified entry point (or instantiate any client standalone):

```dart
import 'package:twilio_flutter/twilio_flutter.dart';

final twilio = TwilioClient(
  accountSid: 'AC...',
  authToken: '...',
  twilioNumber: '+15550000000',
);

final res = await twilio.sms.sendSMS(
  toNumber: '+15559998888',
  messageBody: 'Hello from Twilio Flutter!',
);

if (res.isSuccess) {
  print('Sent SID: ${res.sid}');
} else {
  print('Error: ${res.errorMessage}');
}
```

## Documentation by Feature

| Guide | Covers |
|---|---|
| [SMS, MMS, WhatsApp & Verify](doc/sms_whatsapp_verify.md) | `TwilioFlutter` — SMS/MMS, media & feedback, WhatsApp, Verify OTP + TOTP/Push Factors & Challenges |
| [Messaging Services & Content](doc/messaging_services_content.md) | `TwilioMessagingService`, `TwilioContent` — sender pools, scheduled messages, Content API templates |
| [Voice, Video & Conversations](doc/voice_video_conversations.md) | `TwilioVoice`, `TwilioVideo`, `TwilioConversations` — calls, recordings, conferences, video rooms/compositions, conversations |
| [Account, Studio, Sync, TaskRouter, Monitor & Serverless](doc/account_studio_sync_monitor_serverless.md) | `TwilioAccount`, `TwilioStudio`, `TwilioSync`, `TwilioTaskRouter`, `TwilioMonitor`, `TwilioServerless` |
| [Email (SendGrid), Messenger, Lookup & Segment](doc/email_messenger_lookup_segment.md) | `TwilioEmail` (mail + contacts/lists/templates/suppressions), `TwilioMessenger`, `TwilioLookup`, `TwilioSegment` |
| [Security, Access Tokens, Webhooks & Logging](doc/security_and_client.md) | `TwilioAccessToken` (JWT), `TwilioWebhookVerifier`, `LogHelper`, `TwilioClient.withHttpClient` |

## Example App

See the [example app](example/lib/main.dart) for a complete Flutter integration.

## Contributing & Changelog

- Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a Pull Request.
- See [CHANGELOG.md](CHANGELOG.md) for release history.
