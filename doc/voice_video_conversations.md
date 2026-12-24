# Voice, Video & Conversations

## Programmable Voice (`TwilioVoice`)

```dart
final voice = twilio.voice;

final call = await voice.makeCall(
  toNumber: '+15559998888',
  twiml: '<Response><Say>Hello from Twilio!</Say></Response>',
);
await voice.getCall(call.sid!);
await voice.getCallList(status: 'completed');
await voice.updateCall(callSid: call.sid!, status: 'completed');

// Recordings, transcriptions & conferences
await voice.listRecordings(callSid: call.sid!);
await voice.listTranscriptions();
await voice.listConferences(status: 'in-progress');
await voice.updateConferenceParticipant(
  conferenceSid: 'CF...',
  callSid: call.sid!,
  muted: true,
);
```

## Programmable Video REST API (`TwilioVideo`)

```dart
final video = twilio.video;

final room = await video.createRoom(
  uniqueName: 'daily-standup',
  type: 'group',
  maxParticipants: 10,
);
await video.listRooms(status: 'in-progress');
await video.listParticipants('daily-standup', status: 'connected');
await video.disconnectParticipant(
  roomSidOrName: 'daily-standup',
  participantSidOrIdentity: 'alice',
);

// Recordings & compositions
await video.listRecordings(groupingSid: room.sid!);
await video.createComposition(
  roomSid: room.sid!,
  audioSources: ['*'],
  format: 'mp4',
);
await video.completeRoom(room.sid!);
```

## Conversations (`TwilioConversations`)

```dart
final conv = twilio.conversations;

final c = await conv.createConversation(friendlyName: 'Support #42');
await conv.addParticipant(
  conversationSid: c.sid!,
  identity: 'alice',
);
await conv.sendMessage(
  conversationSid: c.sid!,
  author: 'alice',
  body: 'Need help with my order',
);
await conv.listMessages(c.sid!);
```
