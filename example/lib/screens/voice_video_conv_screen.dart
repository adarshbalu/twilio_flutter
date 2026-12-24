import 'package:flutter/material.dart';

import '../state/twilio_app_state.dart';
import '../widgets/shared_widgets.dart';

/// Covers Programmable Voice, Programmable Video, and Twilio Conversations.
class VoiceVideoConvScreen extends StatefulWidget {
  final TwilioAppState appState;

  const VoiceVideoConvScreen({super.key, required this.appState});

  @override
  State<VoiceVideoConvScreen> createState() => _VoiceVideoConvScreenState();
}

class _VoiceVideoConvScreenState extends State<VoiceVideoConvScreen> {
  // Voice
  final _voiceToCtrl = TextEditingController(text: '+15559998888');
  final _voiceTwimlCtrl = TextEditingController(
    text: '<Response><Say>Hello from Twilio Flutter!</Say></Response>',
  );
  final _callSidCtrl = TextEditingController();
  final _confSidCtrl = TextEditingController();

  // Video
  final _roomNameCtrl = TextEditingController(text: 'daily-standup');
  final _participantIdCtrl = TextEditingController(text: 'alice');

  // Conversations
  final _convNameCtrl = TextEditingController(text: 'Support #42');
  final _convSidCtrl = TextEditingController();
  final _convAuthorCtrl = TextEditingController(text: 'alice');
  final _convMsgCtrl = TextEditingController(text: 'Need help with my order');

  @override
  void dispose() {
    _voiceToCtrl.dispose();
    _voiceTwimlCtrl.dispose();
    _callSidCtrl.dispose();
    _confSidCtrl.dispose();
    _roomNameCtrl.dispose();
    _participantIdCtrl.dispose();
    _convNameCtrl.dispose();
    _convSidCtrl.dispose();
    _convAuthorCtrl.dispose();
    _convMsgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          icon: Icons.call_outlined,
          title: 'Voice, Video & Conversations',
          subtitle: 'Calls, Recordings, Conferences, Video Rooms & Chat',
        ),
        FeatureCard(
          title: 'Programmable Voice',
          subtitle:
              'Make calls with TwiML, manage calls, recordings & conferences',
          children: [
            AppTextField(
              controller: _voiceToCtrl,
              label: 'To Number',
              keyboardType: TextInputType.phone,
            ),
            AppTextField(
              controller: _voiceTwimlCtrl,
              label: 'TwiML',
              maxLines: 2,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.phone_forwarded),
                  label: const Text('Make Call'),
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Make Call',
                      (c) => c.voice.makeCall(
                        toNumber: _voiceToCtrl.text.trim(),
                        twiml: _voiceTwimlCtrl.text,
                      ),
                    );
                    if (res?.sid != null) {
                      _callSidCtrl.text = res!.sid!;
                    }
                  },
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Calls',
                    (c) => c.voice.getCallList(),
                  ),
                  child: const Text('List Calls'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Recordings',
                    (c) => c.voice.listRecordings(),
                  ),
                  child: const Text('Recordings'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Transcriptions',
                    (c) => c.voice.listTranscriptions(),
                  ),
                  child: const Text('Transcriptions'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Conferences',
                    (c) => c.voice.listConferences(),
                  ),
                  child: const Text('Conferences'),
                ),
              ],
            ),
            const Divider(height: 24),
            AppTextField(
              controller: _callSidCtrl,
              label: 'Call SID (CA...)',
            ),
            AppTextField(
              controller: _confSidCtrl,
              label: 'Conference SID (CF... - optional)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Get Call',
                    (c) => c.voice.getCall(_callSidCtrl.text.trim()),
                  ),
                  child: const Text('Get Call'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Complete Call',
                    (c) => c.voice.updateCall(
                      callSid: _callSidCtrl.text.trim(),
                      status: 'completed',
                    ),
                  ),
                  child: const Text('Hang Up'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Mute Conference Participant',
                    (c) => c.voice.updateConferenceParticipant(
                      conferenceSid: _confSidCtrl.text.trim(),
                      callSid: _callSidCtrl.text.trim(),
                      muted: true,
                    ),
                  ),
                  child: const Text('Mute in Conf'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Programmable Video',
          subtitle:
              'Create & manage video rooms, participants, recordings & compositions',
          children: [
            AppTextField(
              controller: _roomNameCtrl,
              label: 'Room SID or Unique Name',
            ),
            AppTextField(
              controller: _participantIdCtrl,
              label: 'Participant SID or Identity',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () => widget.appState.runAction(
                    'Create Video Room',
                    (c) => c.video.createRoom(
                      uniqueName: _roomNameCtrl.text.trim(),
                      type: 'group',
                      maxParticipants: 10,
                    ),
                  ),
                  child: const Text('Create Room'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Video Rooms',
                    (c) => c.video.listRooms(),
                  ),
                  child: const Text('List Rooms'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Participants',
                    (c) => c.video.listParticipants(_roomNameCtrl.text.trim()),
                  ),
                  child: const Text('Participants'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Disconnect Participant',
                    (c) => c.video.disconnectParticipant(
                      roomSidOrName: _roomNameCtrl.text.trim(),
                      participantSidOrIdentity: _participantIdCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Disconnect'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Create MP4 Composition',
                    (c) => c.video.createComposition(
                      roomSid: _roomNameCtrl.text.trim(),
                      audioSources: const ['*'],
                      format: 'mp4',
                    ),
                  ),
                  child: const Text('Compose MP4'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Complete Room',
                    (c) => c.video.completeRoom(_roomNameCtrl.text.trim()),
                  ),
                  child: const Text('Complete Room'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Twilio Conversations',
          subtitle:
              'Create conversations, add participants & exchange messages',
          children: [
            AppTextField(
              controller: _convNameCtrl,
              label: 'New Conversation Friendly Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Create Conversation',
                      (c) => c.conversations.createConversation(
                        friendlyName: _convNameCtrl.text.trim(),
                      ),
                    );
                    if (res?.sid != null) {
                      _convSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Create Conversation'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Conversations',
                    (c) => c.conversations.listConversations(),
                  ),
                  child: const Text('List Conversations'),
                ),
              ],
            ),
            const Divider(height: 24),
            AppTextField(
              controller: _convSidCtrl,
              label: 'Conversation SID (CH...)',
            ),
            AppTextField(
              controller: _convAuthorCtrl,
              label: 'Participant Identity / Author',
            ),
            AppTextField(
              controller: _convMsgCtrl,
              label: 'Message Body',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Add Participant',
                    (c) => c.conversations.addParticipant(
                      conversationSid: _convSidCtrl.text.trim(),
                      identity: _convAuthorCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Add Participant'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Participants',
                    (c) => c.conversations
                        .listParticipants(_convSidCtrl.text.trim()),
                  ),
                  child: const Text('Participants'),
                ),
                FilledButton(
                  onPressed: () => widget.appState.runAction(
                    'Send Conversation Message',
                    (c) => c.conversations.sendMessage(
                      conversationSid: _convSidCtrl.text.trim(),
                      author: _convAuthorCtrl.text.trim(),
                      body: _convMsgCtrl.text,
                    ),
                  ),
                  child: const Text('Send Message'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Messages',
                    (c) =>
                        c.conversations.listMessages(_convSidCtrl.text.trim()),
                  ),
                  child: const Text('List Messages'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Delete Conversation',
                    (c) => c.conversations
                        .deleteConversation(_convSidCtrl.text.trim()),
                  ),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
