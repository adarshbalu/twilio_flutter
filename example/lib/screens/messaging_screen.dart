import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

import '../state/twilio_app_state.dart';
import '../widgets/shared_widgets.dart';

/// Covers SMS/MMS, WhatsApp, Facebook Messenger, and Messaging Services.
class MessagingScreen extends StatefulWidget {
  final TwilioAppState appState;

  const MessagingScreen({super.key, required this.appState});

  @override
  State<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreen> {
  // SMS / MMS
  final _smsToCtrl = TextEditingController(text: '+15559998888');
  final _smsBodyCtrl =
      TextEditingController(text: 'Hello from Twilio Flutter!');
  final _smsMediaUrlCtrl = TextEditingController();
  final _smsSidCtrl = TextEditingController();

  // WhatsApp
  final _waToCtrl = TextEditingController(text: '+15559998888');
  final _waBodyCtrl =
      TextEditingController(text: 'Hello on WhatsApp from Twilio Flutter!');
  final _waContentSidCtrl = TextEditingController();
  final _waVarsCtrl = TextEditingController(text: '{"1": "Order #1024"}');

  // Messenger
  final _messengerPageCtrl = TextEditingController();
  final _messengerPsidCtrl = TextEditingController();
  final _messengerBodyCtrl =
      TextEditingController(text: 'Hello from Messenger!');

  // Messaging Service
  final _msFriendlyNameCtrl = TextEditingController(text: 'Alerts Service');
  final _msSidCtrl = TextEditingController();
  final _msToCtrl = TextEditingController(text: '+15559998888');
  final _msBodyCtrl =
      TextEditingController(text: 'Scheduled message from Messaging Service');
  final _msSendAtCtrl = TextEditingController(
    text: DateTime.now()
        .toUtc()
        .add(const Duration(minutes: 20))
        .toIso8601String(),
  );
  final _msScheduledSidCtrl = TextEditingController();
  final _msPhoneSidCtrl = TextEditingController();
  final _msAlphaSenderCtrl = TextEditingController(text: 'MYAPP');

  @override
  void dispose() {
    _smsToCtrl.dispose();
    _smsBodyCtrl.dispose();
    _smsMediaUrlCtrl.dispose();
    _smsSidCtrl.dispose();
    _waToCtrl.dispose();
    _waBodyCtrl.dispose();
    _waContentSidCtrl.dispose();
    _waVarsCtrl.dispose();
    _messengerPageCtrl.dispose();
    _messengerPsidCtrl.dispose();
    _messengerBodyCtrl.dispose();
    _msFriendlyNameCtrl.dispose();
    _msSidCtrl.dispose();
    _msToCtrl.dispose();
    _msBodyCtrl.dispose();
    _msSendAtCtrl.dispose();
    _msScheduledSidCtrl.dispose();
    _msPhoneSidCtrl.dispose();
    _msAlphaSenderCtrl.dispose();
    super.dispose();
  }

  Map<String, dynamic>? _tryDecodeMap(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final decoded = jsonDecode(trimmed);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          icon: Icons.chat_bubble_outline,
          title: 'Messaging',
          subtitle:
              'SMS, MMS, WhatsApp, Facebook Messenger & Messaging Services',
        ),
        FeatureCard(
          title: 'SMS & MMS',
          subtitle:
              'Send SMS/MMS, list messages, fetch, redact, delete & feedback',
          children: [
            AppTextField(
              controller: _smsToCtrl,
              label: 'To Number (E.164)',
              hint: '+15559998888',
              keyboardType: TextInputType.phone,
            ),
            AppTextField(
              controller: _smsBodyCtrl,
              label: 'Message Body',
              maxLines: 2,
            ),
            AppTextField(
              controller: _smsMediaUrlCtrl,
              label: 'Media URL (optional MMS)',
              hint: 'https://example.com/image.png',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.send),
                  label: const Text('Send SMS / MMS'),
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Send SMS / MMS',
                      (c) => c.sms.sendSMS(
                        toNumber: _smsToCtrl.text.trim(),
                        messageBody: _smsBodyCtrl.text,
                        mediaUrl: _smsMediaUrlCtrl.text.trim().isEmpty
                            ? null
                            : _smsMediaUrlCtrl.text.trim(),
                      ),
                    );
                    if (res?.sid != null) {
                      _smsSidCtrl.text = res!.sid!;
                    }
                  },
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List SMS',
                    (c) => c.sms.getSmsList(pageSize: '20'),
                  ),
                  child: const Text('List SMS'),
                ),
              ],
            ),
            const Divider(height: 24),
            AppTextField(
              controller: _smsSidCtrl,
              label: 'Message SID (SM...)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Get SMS',
                    (c) => c.sms.getSMS(_smsSidCtrl.text.trim()),
                  ),
                  child: const Text('Fetch'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Media',
                    (c) => c.sms.listMessageMedia(_smsSidCtrl.text.trim()),
                  ),
                  child: const Text('Media'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Submit Feedback',
                    (c) => c.sms.submitMessageFeedback(
                      _smsSidCtrl.text.trim(),
                      outcome: 'confirmed',
                    ),
                  ),
                  child: const Text('Confirm Feedback'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Redact SMS',
                    (c) => c.sms.redactSMS(_smsSidCtrl.text.trim()),
                  ),
                  child: const Text('Redact'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Delete SMS',
                    (c) => c.sms.deleteSMS(_smsSidCtrl.text.trim()),
                  ),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'WhatsApp',
          subtitle:
              'Send freeform/media messages or approved Content Templates',
          children: [
            AppTextField(
              controller: _waToCtrl,
              label: 'To WhatsApp Number',
              hint: '+15559998888',
              keyboardType: TextInputType.phone,
            ),
            AppTextField(
              controller: _waBodyCtrl,
              label: 'Message Body',
              maxLines: 2,
            ),
            AppTextField(
              controller: _waContentSidCtrl,
              label: 'Content Template SID (optional HX...)',
            ),
            AppTextField(
              controller: _waVarsCtrl,
              label: 'Content Variables JSON (optional)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.message),
                  label: const Text('Send Freeform'),
                  onPressed: () => widget.appState.runAction(
                    'Send WhatsApp',
                    (c) => c.sms.sendWhatsApp(
                      toNumber: _waToCtrl.text.trim(),
                      messageBody: _waBodyCtrl.text,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Send WhatsApp Template',
                    (c) => c.sms.sendWhatsApp(
                      toNumber: _waToCtrl.text.trim(),
                      contentSid: _waContentSidCtrl.text.trim(),
                      contentVariables: _tryDecodeMap(_waVarsCtrl.text),
                    ),
                  ),
                  child: const Text('Send Template'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Facebook Messenger',
          subtitle:
              'Send messages via Twilio Messenger Page ID & Recipient PSID',
          children: [
            AppTextField(
              controller: _messengerPageCtrl,
              label: 'Page ID (overrides settings if set)',
            ),
            AppTextField(
              controller: _messengerPsidCtrl,
              label: 'Recipient PSID',
            ),
            AppTextField(
              controller: _messengerBodyCtrl,
              label: 'Message Body',
            ),
            FilledButton.icon(
              icon: const Icon(Icons.send),
              label: const Text('Send Messenger'),
              onPressed: () => widget.appState.runAction(
                'Send Messenger',
                (c) => c
                    .messenger(
                      _messengerPageCtrl.text.trim().isEmpty
                          ? null
                          : _messengerPageCtrl.text.trim(),
                    )
                    .sendMessenger(
                      recipient: _messengerPsidCtrl.text.trim(),
                      messageBody: _messengerBodyCtrl.text,
                    ),
              ),
            ),
          ],
        ),
        FeatureCard(
          title: 'Messaging Services & Scheduled Messages',
          subtitle:
              'Create services, schedule SMS/WhatsApp, manage sender pools',
          children: [
            AppTextField(
              controller: _msFriendlyNameCtrl,
              label: 'New Service Friendly Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Create Messaging Service',
                      (c) => TwilioMessagingService.createService(
                        accountSid: c.accountSid,
                        authToken: c.authToken,
                        friendlyName: _msFriendlyNameCtrl.text.trim(),
                      ),
                    );
                    if (res?.sid != null) {
                      _msSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Create Service'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Messaging Services',
                    (c) => TwilioMessagingService.listServices(
                      accountSid: c.accountSid,
                      authToken: c.authToken,
                    ),
                  ),
                  child: const Text('List Services'),
                ),
              ],
            ),
            const Divider(height: 24),
            AppTextField(
              controller: _msSidCtrl,
              label: 'Messaging Service SID (MG... - optional if set globally)',
            ),
            AppTextField(
              controller: _msToCtrl,
              label: 'To Number',
            ),
            AppTextField(
              controller: _msBodyCtrl,
              label: 'Message Body',
            ),
            AppTextField(
              controller: _msSendAtCtrl,
              label: 'Schedule SendAt (ISO-8601 UTC, >= 15m ahead)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () => widget.appState.runAction(
                    'Send via Messaging Service',
                    (c) => c
                        .messagingService(
                          _msSidCtrl.text.trim().isEmpty
                              ? null
                              : _msSidCtrl.text.trim(),
                        )
                        .sendSms(
                          toNumber: _msToCtrl.text.trim(),
                          messageBody: _msBodyCtrl.text,
                        ),
                  ),
                  child: const Text('Send SMS'),
                ),
                FilledButton.tonal(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Schedule SMS',
                      (c) => c
                          .messagingService(
                            _msSidCtrl.text.trim().isEmpty
                                ? null
                                : _msSidCtrl.text.trim(),
                          )
                          .sendScheduledSms(
                            toNumber: _msToCtrl.text.trim(),
                            messageBody: _msBodyCtrl.text,
                            sendAt: _msSendAtCtrl.text.trim(),
                          ),
                    );
                    if (res?.sid != null) {
                      _msScheduledSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Schedule SMS'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Schedule WhatsApp',
                      (c) => c
                          .messagingService(
                            _msSidCtrl.text.trim().isEmpty
                                ? null
                                : _msSidCtrl.text.trim(),
                          )
                          .sendScheduledWhatsAppMessage(
                            toNumber: _msToCtrl.text.trim(),
                            messageBody: _msBodyCtrl.text,
                            sendAt: _msSendAtCtrl.text.trim(),
                          ),
                    );
                    if (res?.sid != null) {
                      _msScheduledSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Schedule WhatsApp'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _msScheduledSidCtrl,
              label: 'Scheduled Message SID (SM...)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Cancel Scheduled SMS',
                    (c) => c
                        .messagingService(
                          _msSidCtrl.text.trim().isEmpty
                              ? null
                              : _msSidCtrl.text.trim(),
                        )
                        .cancelScheduledSms(
                          messageSid: _msScheduledSidCtrl.text.trim(),
                        ),
                  ),
                  child: const Text('Cancel Scheduled SMS'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Cancel Scheduled WhatsApp',
                    (c) => c
                        .messagingService(
                          _msSidCtrl.text.trim().isEmpty
                              ? null
                              : _msSidCtrl.text.trim(),
                        )
                        .cancelScheduledWhatsAppMessage(
                          messageSid: _msScheduledSidCtrl.text.trim(),
                        ),
                  ),
                  child: const Text('Cancel Scheduled WA'),
                ),
              ],
            ),
            const Divider(height: 24),
            AppTextField(
              controller: _msPhoneSidCtrl,
              label: 'Phone Number SID (PN...)',
            ),
            AppTextField(
              controller: _msAlphaSenderCtrl,
              label: 'Alpha Sender ID',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Add Phone Number to Pool',
                    (c) => c
                        .messagingService(
                          _msSidCtrl.text.trim().isEmpty
                              ? null
                              : _msSidCtrl.text.trim(),
                        )
                        .addPhoneNumber(_msPhoneSidCtrl.text.trim()),
                  ),
                  child: const Text('Add Phone'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Pool Phones',
                    (c) => c
                        .messagingService(
                          _msSidCtrl.text.trim().isEmpty
                              ? null
                              : _msSidCtrl.text.trim(),
                        )
                        .listPhoneNumbers(),
                  ),
                  child: const Text('List Phones'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Add Alpha Sender',
                    (c) => c
                        .messagingService(
                          _msSidCtrl.text.trim().isEmpty
                              ? null
                              : _msSidCtrl.text.trim(),
                        )
                        .addAlphaSender(_msAlphaSenderCtrl.text.trim()),
                  ),
                  child: const Text('Add Alpha'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Alpha Senders',
                    (c) => c
                        .messagingService(
                          _msSidCtrl.text.trim().isEmpty
                              ? null
                              : _msSidCtrl.text.trim(),
                        )
                        .listAlphaSenders(),
                  ),
                  child: const Text('List Alphas'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
