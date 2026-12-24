# Twilio Flutter

A Dart package for all platforms which helps developers with Twilio API services.
This Dart Package can be integrated into any Flutter application to make use of Twilio API.

## Features

* Send SMS & MMS programmatically (with optional `mediaUrl`, `statusCallback`, `validityPeriod`)
* Get all SMS related to a Twilio account (with filtering & pagination)
* Get, redact, or delete individual SMS resources, manage message media, and submit delivery feedback
* Send WhatsApp messages programmatically (text, media, and Content Templates)
* Create and manage Content Templates via `TwilioContent`
* Send Scheduled SMS & WhatsApp messages and cancel them
* Manage Messaging Services & sender pools (phone numbers and alphanumeric senders)
* Twilio verification supporting multiple channels (SMS, WhatsApp, Call, Email)
* Look up phone number metadata via Twilio Lookup v2
* Initiate and manage Programmable Voice calls, recordings, transcriptions, and conferences
* Manage multi-party Conversations (`TwilioConversations`)
* Manage Subaccounts, Phone Numbers, and Usage Records (`TwilioAccount`)
* Trigger and manage Twilio Studio Flows (`TwilioStudio`) and Sync Documents/Lists/Maps (`TwilioSync`)
* Send Messenger Texts
* Send Emails via Twilio SendGrid (text, HTML, CC/BCC, attachments, and Dynamic Templates)

## Getting Started

Check out our comprehensive [Example](https://github.com/adarshbalu/twilio_flutter/blob/master/example/lib/main.dart)
provided with this plugin.

To use this package :

- add the dependency to your pubspec.yaml file.

```yaml
dependencies:
  flutter:
    sdk: flutter
  twilio_flutter: ^2.0.0
```

## How to use

Please find the following values from [Twilio Console](https://console.twilio.com/):

- Account SID
- Twilio Number
- Auth Token
- Messaging Service SID (Optional, required for features like scheduled messages)
- Verification service SID (Optional, required for Twilio verify feature)
- Subaccount SID (Optional, pass `subaccountSid` to `TwilioFlutter`, `TwilioMessagingService`, or `TwilioMessenger` to scope requests to a subaccount)
- SendGrid API Key (Optional, required for `TwilioEmail`)


## Features and service list

Use `TwilioClient` as a single unified entry point for all services, or instantiate individual classes standalone:

```dart
final twilio = TwilioClient(
  accountSid: '',
  authToken: '',
  twilioNumber: '', // optional
);

final res = await twilio.sms.sendSMS(toNumber: '+15559998888', messageBody: 'Hi');
if (res.isSuccess) {
  print('Sent SID: ${res.sid}');
}
```

| Service                | Feature                           | Feature info                                  |
|------------------------|-----------------------------------|-----------------------------------------------|
| **TwilioFlutter**          | Send SMS / MMS                    | Send SMS or MMS to a mobile number using a Twilio number         |
| **TwilioFlutter**          | Send WhatsApp message             | Send whatsApp message to any number  from assigned Twilio number          |
| **TwilioFlutter**          | Get SMS list                      | Get all SMS from the account (supports filtering and pagination) |
| **TwilioFlutter**          | Get SMS details                   | Get all data related to a single SMS resource |
| **TwilioFlutter**          | Redact / Delete SMS               | Redact message body (`redactSMS`) or delete a message (`deleteSMS`) |
| **TwilioFlutter**          | Media & Feedback                  | List/get/delete message media and submit delivery feedback |
| **TwilioFlutter**          | Create verification service       | Create a Twilio Verify service |
| **TwilioFlutter**          | Send verification code            | Send verification code via SMS, WhatsApp, Call, or Email |
| **TwilioFlutter**          | Verify / Cancel code              | Check a verification code (`verifyCode`) or cancel a pending verification (`cancelVerification`) |
| **TwilioFlutter**          | Change default Twilio number      | Update the default Twilio number |
| **TwilioMessagingService** | Send scheduled SMS                | Send SMS messages according to a time set, message will be sent from the service pool or send from custom number    |
| **TwilioMessagingService** | Cancel scheduled SMS              | Cancel scheduled SMS message                  |
| **TwilioMessagingService** | Send scheduled whatsapp message   | Send WhatsApp message according to a time set, message will be sent from the service pool  or send from custom number|
| **TwilioMessagingService** | Cancel scheduled whatsapp message | Cancel a scheduled whatsapp message           |
| **TwilioMessagingService** | Send SMS / MMS            | Send SMS/MMS message using messaging service, from the service pool or a custom number |
| **TwilioMessagingService** | Send whatsapp message   | Send WhatsApp message, message will be sent from the service pool or send from custom number |
| **TwilioMessagingService** | Manage Messaging Services | Create, list, fetch, update, delete services and manage phone numbers / alpha senders |
| **TwilioContent**          | Content Templates         | Create, list, fetch, and delete Twilio Content API templates |
| **TwilioConversations**    | Conversations API         | Create/manage conversations, participants, and messages |
| **TwilioAccount**          | Account & Numbers         | Manage subaccounts, search/buy/update/release phone numbers, and query usage |
| **TwilioLookup**           | Phone number lookup       | Validate and inspect phone numbers via Twilio Lookup v2 |
| **TwilioVoice**            | Voice, Recordings & Conf  | Make/manage calls, recordings, transcriptions, and conferences |
| **TwilioStudio**           | Studio Flows              | Trigger, list, fetch, and stop Twilio Studio Flow executions |
| **TwilioSync**             | Sync state                | Manage Twilio Sync Documents, Lists, and Maps |
| **TwilioMessenger** | Send FB messenger message   | Send FB messenger message |
| **TwilioMessenger** | Change default Messenger ID | Update the default FB page ID |
| **TwilioEmail** | Send Email | Send transactional email via Twilio SendGrid (text, HTML, CC/BCC, attachments, templates) |

---

## TwilioFlutter features

Create a new **TwilioFlutter** object and initialize with required values
```dart

final TwilioFlutter twilioFlutter = TwilioFlutter(
    accountSid: '', // replace with Account SID
    authToken: '', // replace with Auth Token
    twilioNumber: '' // replace with Twilio Number(With country code)
);
```
### SMS
The following are the SMS related features in **TwilioFlutter**.

#### Send SMS

`twilioFlutter.sendSMS()` can be used to send SMS with required message body to any mobile number by providing the number and proper country code.

| parameter      | type   | mandatory | remarks                                                                                     |
| -------------- | ------ | --------- | ------------------------------------------------------------------------------------------- |
| toNumber       | String | Yes       | The number to which the message has to sent to, should be a mobile number with country code |
| messageBody    | String | Yes       | The body of the SMS message                                                                 |
| fromNumber     | String | No        | A custom Twilio number or Alphanumeric Sender ID (up to 11 characters)                      |
| mediaUrl       | String | No        | URL of a media attachment to send as MMS                                                    |
| statusCallback | String | No        | Webhook URL for delivery status updates                                                     |
| validityPeriod | int    | No        | Time in seconds (1–36000) the message can remain in Twilio's queue                          |


- Use sendSMS with the recipient number and message body using the default `twilioNumber`.


```dart
TwilioResponse response = await twilioFlutter.sendSMS(
toNumber : '',
messageBody : 'hello world');
```

- Use sendSMS with the recipient number and message body using custom `twilioNumber`.

```dart
TwilioResponse response = await twilioFlutter.sendSMS(
toNumber : '',
messageBody : 'hello world',
fromNumber:''
);
```

### WhatsApp
The following are the WhatsApp related features in **TwilioFlutter**.
#### Send WhatsApp Message
`twilioFlutter.sendWhatsApp()` can be used to send WhatsApp message with required message body to any mobile number by providing the number and proper country code.


```dart
TwilioResponse response = await twilioFlutter.sendWhatsApp(toNumber : '',// replace with Mobile Number(With country code)
messageBody : 'hello world');
```

| parameter        | type                  | mandatory | remarks                                                                                     |
| ---------------- | --------------------- | --------- | ------------------------------------------------------------------------------------------- |
| toNumber         | String                | Yes       | The number to which the message has to sent to, should be a mobile number with country code |
| messageBody      | String                | No        | The body of the message (optional when using `contentSid` or `mediaUrl`)                    |
| fromNumber       | String                | No        | A custom fromNumber other than the one configured with TwilioFlutter object.                |
| mediaUrl         | String                | No        | URL of a media attachment (image, PDF, etc.)                                                |
| contentSid       | String                | No        | Twilio Content Template SID for approved WhatsApp templates                                 |
| contentVariables | Map<String, dynamic>  | No        | Template variables map for `contentSid`                                                     |

### Twilio Verification
The following are the Twilio verify related features in **TwilioFlutter**.

#### Create verification service

Verification service has to be created in order to access all the features. This can be done either through the Twilio console or by using the following by providing a service name:

```dart
TwilioResponse response = await twilioFlutter.createVerificationService(serviceName:'service name');
```
This method returns `TwilioResponse` and `metadata` from TwilioResponse will have the verification service ID in the key: "**sid**". This sid should be used for the verification.

#### Send verification code

This method is used to send the verification code to the desired channel.

```dart
TwilioResponse response = await twilioFlutter.sendVerificationCode(verificationServiceId:'sid',
recipient: '',
verificationChannel: VerificationChannel.SMS
);
```
Currently supported channels are:
- SMS
- WHATSAPP
- CALL
- EMAIL

Recipient: can be mobile number or email depending on channel. Optional `locale` and `customFriendlyName` parameters are also supported.

#### Verify code

To verify a code use the `verifyCode()` method by passing the code input.

```dart
TwilioResponse response = await twilioFlutter.verifyCode(verificationServiceId:'sid',
recipient: '',
code: ''
);
```
This method returns `TwilioResponse` with `responseState == ResponseState.SUCCESS` when
`metadata['status']` is "**approved**", and `ResponseState.FAILED` otherwise (e.g. wrong or expired code).

#### Cancel verification

To cancel a pending verification use `cancelVerification()`:

```dart
TwilioResponse response = await twilioFlutter.cancelVerification(
  verificationServiceId: 'VA...',
  verificationSid: 'VE...',
);
```


### Common
The following are the common services provided by TwilioFlutter.
#### View Messages List

The `twilioFlutter.getSmsList()` can be used to view all the SMS messages that was sent using the twilio account, an optional `pageSize` parameter can be passed which defaults to 20.

```dart
final TwilioResponse response = await twilioFlutter.getSmsList(pageSize: '20'); //pageSize defaults to 20
```

#### View Single Message

The `twilioFlutter.getSMS()` can be used to view the details of a single SMS message resource using the SID of the message. The SID can be found using the `twilioFlutter.getSmsList()`.

```dart

final TwilioResponse response = await twilioFlutter.getSMS(String messageSID); //Use message sid from the individual messages.
```

#### Redact or Delete a Message

```dart
await twilioFlutter.redactSMS('SM...'); // Sets message Body to ""
await twilioFlutter.deleteSMS('SM...'); // Deletes the message resource (204 No Content)
```

#### Change Twilio Number
The `twilioFlutter.changeDefaultTwilioNumber()` can be used to update the default Twilio number that was used to initialize the `TwilioFlutter` object.

```dart
twilioFlutter.changeDefaultTwilioNumber(''); // To change the twilio number(With country code)
```

---

## TwilioMessagingService features
Create a new **TwilioMessagingService** object and initialize with required values
```dart

final TwilioMessagingService twilioMessagingService = TwilioMessagingService(
    accountSid: '', // replace with Account SID
    authToken: '', // replace with Auth Token
    messagingServiceSid: '' // replace with messaging service sid from twilio console
);
```

### SMS
The following are the SMS related features in **TwilioMessagingService**.

#### Send SMS using Messaging service

`twilioMessagingService.sendSMS()` can be used to send SMS with required message body to any mobile number by providing the number and proper country code. There are two ways to use the function:

- Use sendSMS with the recipient number and message body using the default `twilioNumber`.

```dart
TwilioResponse response = await twilioMessagingService.sendSMS(
toNumber : '',// replace with Mobile Number(With country code)
messageBody : 'hello world');
```

- Use sendSMS with the recipient number and message body using custom `fromNumber`.

```dart
TwilioResponse response = await twilioMessagingService.sendSMS(
toNumber : '',// replace with Mobile Number(With country code)
messageBody : 'hello world',
fromNumber:''// replace with Mobile Number(With country code)
);
```

#### Send Scheduled SMS Message

Scheduled messages can be sent using `twilioMessagingService.sendScheduledSms()` if the `sendAt` is at least 15 minutes after the current time.

```dart
TwilioResponse response = await twilioMessagingService.sendScheduledSms(
toNumber : '',
messageBody : 'hello world',
sendAt:'2024-02-18T16:18:55Z'
// Datetime has to be in the same format
);
```

### Cancel Scheduled SMS

Scheduled SMS can be cancelled using the messageSid with `twilioMessagingService.cancelScheduledSms()`.

```dart
TwilioResponse response = await twilioMessagingService.cancelScheduledSms(messageSid: ''); // replace with message SID
```


### WhatsApp
The following are the WhatsApp related features in **TwilioMessagingService**.

#### Send WhatsApp Message
`twilioMessagingService.sendWhatsAppMessage()` can be used to send WhatsApp message with required message body to any mobile number by providing the number and proper country code.
```dart
TwilioResponse response = await twilioMessagingService.sendWhatsAppMessage(toNumber : '',// replace with Mobile Number(With country code)
messageBody : 'hello world');
```


#### Send Scheduled WhatsApp Message

Scheduled messages can be sent using `twilioMessagingService.sendScheduledWhatsAppMessage()` if the `sendAt` is at least 15 minutes after the current time.

```dart
TwilioResponse response = await twilioMessagingService.sendScheduledWhatsAppMessage(
toNumber : '',
messageBody : 'hello world',
sendAt:'2024-02-18T16:18:55Z'
// Datetime has to be in the same format
);
```

#### Cancel Scheduled WhatsApp Message

Scheduled whatsapp messages can be cancelled using the messageSid with `twilioMessagingService.cancelScheduledWhatsAppMessage()`.

```dart
TwilioResponse response = await twilioMessagingService.cancelScheduledWhatsAppMessage(messageSid: ''); // replace with message SID
```
----

## TwilioMessenger features (Experimental)
Create a new **TwilioMessenger** object and initialize with required values
```dart

final TwilioMessenger twilioMessenger = TwilioMessenger(
    accountSid: '', // replace with Account SID
    authToken: '', // replace with Auth Token
    messengerId: '' // replace with FB page ID
);
```

### Send Messenger text

Send Messenger text message using the `sendMessenger()` method.

```dart
TwilioResponse response = await twilioMessenger.sendMessenger(recipient:'',
messageBody: ''
);
```


----

## TwilioEmail features (SendGrid)

Create a new **TwilioEmail** object and initialize with your SendGrid API Key:
```dart
final TwilioEmail twilioEmail = TwilioEmail(
    apiKey: '', // replace with SendGrid API Key
);
```

### Send Email

Send a plain-text, HTML, or SendGrid Dynamic Template email using `sendEmail()` (at least one of `templateId`, `textBody`, or `htmlBody` is required; supports `cc`, `bcc`, `replyTo`, `attachments`, and `dynamicTemplateData`):

```dart
TwilioResponse response = await twilioEmail.sendEmail(
    fromEmail: 'sender@example.com',
    fromName: 'Sender Name', // optional
    toEmail: 'recipient@example.com',
    toName: 'Recipient Name', // optional
    subject: 'Hello from Twilio Flutter',
    textBody: 'Plain text content',
    htmlBody: '<strong>HTML content</strong>',
);
```

----

## TwilioLookup features

```dart
final TwilioLookup twilioLookup = TwilioLookup(
    accountSid: '',
    authToken: '',
);

TwilioResponse response = await twilioLookup.lookupPhoneNumber(
    phoneNumber: '+15551234567',
    fields: ['line_type_intelligence'], // optional
);
```

----

## TwilioVoice features

```dart
final TwilioVoice twilioVoice = TwilioVoice(
    accountSid: '',
    authToken: '',
    twilioNumber: '+15550000000',
);

TwilioResponse call = await twilioVoice.makeCall(
    toNumber: '+15559998888',
    twiml: '<Response><Say>Hello from Twilio Flutter</Say></Response>',
);
```

Also supports `listRecordings`, `getRecording`, `deleteRecording`, `listTranscriptions`, `getTranscription`, `deleteTranscription`, `listConferences`, `getConference`, `updateConference`, `listConferenceParticipants`, `updateConferenceParticipant`, and `kickConferenceParticipant`.

----

## TwilioContent, TwilioConversations, TwilioAccount, TwilioStudio & TwilioSync

```dart
// Content API Templates
final content = TwilioContent(accountSid: '', authToken: '');
await content.createContent(
  friendlyName: 'Welcome',
  language: 'en',
  types: {'twilio/text': {'body': 'Hello {{1}}'}},
);

// Conversations API
final conversations = TwilioConversations(accountSid: '', authToken: '');
final conv = await conversations.createConversation(friendlyName: 'Support');

// Subaccounts, Phone Numbers & Usage
final account = TwilioAccount(accountSid: '', authToken: '');
await account.searchAvailableNumbers(countryCode: 'US', areaCode: '415');
await account.getUsageRecords(category: 'sms');

// Studio Flows
final studio = TwilioStudio(accountSid: '', authToken: '');
await studio.triggerExecution(flowSid: 'FW...', to: '+15559998888', from: '+15550000000');

// Sync Documents, Lists & Maps
final sync = TwilioSync(accountSid: '', authToken: '', serviceSid: 'IS...');
await sync.createDocument(uniqueName: 'prefs', data: {'theme': 'dark'});
```


----

## TwilioResponse

All the function calls from all the services will return a `TwilioResponse` Object.

`TwilioResponse` wraps the response of all the APIs. The fields in TwilioResponse:
- `responseCode`: give the response code of the requests. Possible values: 200,400 etc.
- `responseState`: shows if the request fails or completes properly. Possible values: __ResponseState.SUCCESS__ or __ResponseState.FAILED__
- `isSuccess` / `isFailed`: convenience boolean getters for `responseState`
- `sid` / `status` / `errorMessage`: convenience getters for common metadata/error fields
- `errorData` : Holds the `ErrorData` object in case of any failures/exceptions.
- `metadata` : Holds all the info from the response of the API as json.

**ErrorData** object has the details about the errors. The fields are:
- code
- status
- message
- moreInfo


----

## Future Features

- ✅ Cancel Scheduled Messages
- ✅ Send message through Facebook Messenger
- ✅ Twilio verification
- ✅ Email Sending Support
- ✅ Alphanumeric Sender IDs in Messaging Services
- ✅ Update a Message resource
- ✅ Delete a Message resource
- ✅ More Support for Messaging Service


## Supported Platforms

* Android
* iOS
* Web
* MacOs
* Windows
* Linux

## Useful articles

- [https://www.dhiwise.com/post/twilio-flutter-sdk-for-beginners-enhance-flutter-development](https://www.dhiwise.com/post/twilio-flutter-sdk-for-beginners-enhance-flutter-development)
- [https://medium.com/@hpatilabhi10/simple-starter-guide-to-sms-using-twilio-in-flutter-f2efeffa6c17](https://medium.com/@hpatilabhi10/simple-starter-guide-to-sms-using-twilio-in-flutter-f2efeffa6c17)
- [https://cswithiyush.hashnode.dev/how-to-integrate-twilio-sms-with-flutter-beginners-guide-to-twilio-and-flutter](https://cswithiyush.hashnode.dev/how-to-integrate-twilio-sms-with-flutter-beginners-guide-to-twilio-and-flutter)
- [https://levelup.gitconnected.com/twilio-text-messages-with-flutter-fe63f41eebe9](https://levelup.gitconnected.com/twilio-text-messages-with-flutter-fe63f41eebe9)

## Issues

Please file any issues, bugs or feature requests as an issue on
our [GitHub](https://github.com/adarshbalu/twilio_flutter/issues) page.

## Want to contribute

If you would like to contribute to the plugin (e.g. by improving the documentation, solving a bug or adding a cool new
feature), please read our [Contributing Guide](CONTRIBUTING.md), open an [issue](https://github.com/adarshbalu/twilio_flutter/issues), or send a [pull request](https://github.com/adarshbalu/twilio_flutter/pulls) targeting the **`master`** branch (only repository admins open PRs to `prod` for deployment).


## Author

This Twilio Flutter plugin for Flutter is developed by [Adarsh Balachandran](https://github.com/adarshbalu).
