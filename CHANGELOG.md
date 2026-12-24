## [2.2.0] 2026-12-25

- **Minor release**: Comprehensive Material 3 Flutter example app integrating all `twilio_flutter` features
- Rebuilt `example/` into modular feature screens for Messaging (SMS/MMS, WhatsApp, Messenger, Messaging Services), Verify & Security (OTP, TOTP/Push MFA, offline `TwilioAccessToken` JWT generator, offline `TwilioWebhookVerifier`), Voice/Video/Conversations, Email/Content/Lookup, and Platform & Analytics (Account, Studio, Sync, TaskRouter, Monitor, Serverless, Segment)
- Added `TwilioAppState` with `TwilioClient.withHttpClient` support, `ResponseInspector` for JSON/SID/status inspection, and a live `LogHelper` output sheet
- Updated `example/test/widget_test.dart` with navigation, mocked SMS, and local JWT tests

## [2.1.0] 2026-12-25

- **Minor release**: Expanded Twilio, SendGrid, Segment, Security, Docs, and Logging
- Added Verify v2 TOTP & Push Factors and Challenges (`createFactor`, `listFactors`, `getFactor`, `verifyFactor`, `deleteFactor`, `createChallenge`, `getChallenge`, `updateChallenge`) on `TwilioFlutter`
- Added `TwilioVideo` (`video.twilio.com/v1`) for Rooms, Participants, Recordings, and Compositions
- Added `TwilioTaskRouter` (`taskrouter.twilio.com/v1`) for Workspaces, Tasks, Workers, TaskQueues, Activities, and Reservations
- Added `TwilioMonitor` (`monitor.twilio.com/v1`) for Alerts and audit Events
- Added `TwilioServerless` (`serverless.twilio.com/v1`) for Services, Environments, Functions, Variables, Builds, and Deployments
- Added `TwilioSegment` (`api.segment.io/v1` and EU region) for `identify`, `track`, `screen`, `page`, `group`, `alias`, and `batch`
- Extended `TwilioEmail` (SendGrid v3) with Marketing Contacts (`upsertContacts`, `searchContacts`, `deleteContacts`), Lists, Templates, Bounces, and Global Unsubscribes
- Added pure-Dart `TwilioAccessToken` (HS256 JWTs with Video/Voice/Chat/Sync/TaskRouter grants) and `TwilioWebhookVerifier` (`X-Twilio-Signature` validation)
- Improved `LogHelper` with `configure(...)`, `redact(...)`, and HTTP/API error telemetry in `NetworkHelper` and `NetworkRepository`
- Split documentation into focused `doc/*.md` guides linked from `README.md`, improved `CONTRIBUTING.md`, and added unit tests in `test/v2_1_features_test.dart`

## [2.0.0] 2026-12-25

- **Major release**: Expanded coverage across Twilio REST APIs
- Added Message Media (`listMessageMedia`, `getMessageMedia`, `deleteMessageMedia`) and Delivery Feedback (`submitMessageFeedback`) on `TwilioFlutter`
- Added `TwilioContent` for Twilio Content API (`createContent`, `listContent`, `getContent`, `deleteContent`)
- Added `TwilioConversations` for Twilio Conversations API (conversations, participants, and messages CRUD)
- Added `TwilioAccount` for Subaccounts, Available/Incoming Phone Numbers, and Usage Records
- Added Voice Recordings, Transcriptions, and Conferences (including participant mute/hold/kick) to `TwilioVoice`
- Added `TwilioStudio` for triggering, listing, fetching, and stopping Studio Flow executions
- Added `TwilioSync` for Sync Documents, Lists, and Maps
- Updated `README.md` and added unit tests in `test/v2_features_test.dart`

## [1.1.0] 2026-12-25

- Added `deleteSMS` and `redactSMS` on `TwilioFlutter`
- Added optional `mediaUrl` (MMS), `statusCallback`, and `validityPeriod` to SMS methods, plus `to`, `from`, `dateSent`, and `pageToken` filters on `getSmsList`
- Added `VerificationChannel.EMAIL`, `locale`, `customFriendlyName`, and `cancelVerification` to Twilio Verify
- Added `cc`, `bcc`, `replyTo`, `attachments`, `templateId`, and `dynamicTemplateData` to `TwilioEmail.sendEmail`
- Added Messaging Services management (`createService`, `listServices`, `fetchService`, `updateService`, `deleteService`, phone numbers, and alpha senders) on `TwilioMessagingService`
- Added `TwilioLookup` (Twilio Lookup v2) and `TwilioVoice` (Programmable Voice REST API)
- Updated `README.md` and added unit tests for all new features

## [1.0.4] 2026-12-25

- Fix dartdoc library and unresolved reference warnings (0 Pana warnings)
- Add Pana-equivalent checks (pub downgrade, dartdoc, format, analyze) to CI

## [1.0.3] 2026-12-25

- Format Dart codebase with `dart format` and enforce formatting in CI

## [1.0.2] 2026-12-25

- Switch pub.dev publishing to tag-triggered OIDC workflow

## [1.0.1] 2026-12-24

- Release v1.0.1

## [1.0.0] 2026-12-25

- **Major release**: Requires Dart SDK `>=3.0.0 <4.0.0` and upgrades `get_it` support up to `9.3.0`
- Added `TwilioEmail` (Twilio SendGrid v3 `/v3/mail/send`) with `202 Accepted` support
- Added WhatsApp media attachments (`mediaUrl`) and Content API templates (`contentSid`, `contentVariables`)
- Added optional `subaccountSid` support across `TwilioFlutter`, `TwilioMessagingService`, and `TwilioMessenger`
- Added Alphanumeric Sender ID support & validation (`TwilioSmsValidator.validateAlphanumericSenderId`)
- Fixed `NetworkHelper.getRequest` runtime `TypeError` on `getSmsList` and `getSMS`
- Fixed `fromNumber` forwarding for WhatsApp and scheduled messages
- Fixed `verifyCode` returning `ResponseState.SUCCESS` when OTP `status != 'approved'`
- Hardened `RequestUtils` URL path/query encoding, added 30s HTTP timeouts, reused `http.Client`, cached auth headers, and redacted PII from logs
- Added comprehensive unit test suite (`dart test`) and updated `README.md` and Dartdocs

## [0.9.3] 2026-12-24

- Release v0.9.3

## [0.9.2] 2026-12-24

- Release v0.9.2

## [0.9.1] 2026-12-24

- Release v0.9.1

## [0.9.0] 2024-06-23

- Send SMS and whatsapp using messaging service
- Update README and update function signatures

## [0.8.0] 2024-06-16

- Add twilio verify service

## [0.7.0] 2024-06-16

- Add facebook messenger service

## [0.6.0] 2024-06-16

- Breaking change: Update the response of all API to `TwilioResponse`

## [0.5.0] 2024-06-15

- Export return types for use after processing

## [0.4.1] 2024-06-15

- Minor fixes and improvements

## [0.4.0] 2024-06-15

- #### Breaking changes for Scheduled SMS and Whatsapp messages
- #### Introduce `TwilioMessagingService` to deal with Twilio messaging service related functions
- Option to pass twilio number other than default twilio number
- Better exception support

## [0.3.0] 2024-02-21

- Add Cancel scheduled SMS messages
- Add Cancel scheduled WhatsApp messages

## [0.2.2] 2024-02-20

- Improve documentation

## [0.2.1] 2024-02-20

- Improve documentation

## [0.2.0] 2024-02-20

- Added Scheduled WhatsApp message feature

## [0.1.1] 2024-02-19

- Minor improvements

## [0.1.0] 2024-02-18

- Updated SMS and WhatsApp features for improving performance
- Added Scheduled SMS feature
- Updated Readme

## [0.0.9] 2021-04-04

- Updated Readme.
- Migrated to Null safe code

## [0.0.8] 2021-04-03

- Updated Readme.
- Improved API Docs.

## [0.0.7] 2021-04-02

- Updated API DOCS.
- Fixed issues with all current methods.

## [0.0.6] 2021-04-01

- Upgraded dependencies.

## [0.0.5] 2020-05-10

- Updated Readme.

## [0.0.4] 2020-05-02

- Added Sms Listing .
- Added Single Sms viewing.
- Updated Readme.

## [0.0.3] 2020-05-01

- Updated README .

## [0.0.2] 2020-04-29

- Added experimental WhatsApp message functionality.

## [0.0.1] - 2020-04-28

- First release includes only SMS sending functionality.
