import 'package:flutter/material.dart';

import '../state/twilio_app_state.dart';
import '../widgets/shared_widgets.dart';

/// Covers SendGrid Email (mail, contacts, lists, templates, suppressions),
/// Content API templates, and Lookup v2.
class EmailContentLookupScreen extends StatefulWidget {
  final TwilioAppState appState;

  const EmailContentLookupScreen({super.key, required this.appState});

  @override
  State<EmailContentLookupScreen> createState() =>
      _EmailContentLookupScreenState();
}

class _EmailContentLookupScreenState extends State<EmailContentLookupScreen> {
  // SendGrid Email
  final _fromEmailCtrl = TextEditingController(text: 'noreply@example.com');
  final _toEmailCtrl = TextEditingController(text: 'user@example.com');
  final _subjectCtrl = TextEditingController(text: 'Welcome to Twilio Flutter');
  final _htmlBodyCtrl =
      TextEditingController(text: '<h1>Hello!</h1><p>Sent via SendGrid.</p>');
  final _listNameCtrl = TextEditingController(text: 'Newsletter');

  // Content Templates
  final _contentNameCtrl = TextEditingController(text: 'order_update');
  final _contentBodyCtrl = TextEditingController(
    text: 'Hi {{1}}, your order {{2}} shipped!',
  );
  final _contentSidCtrl = TextEditingController();

  // Lookup v2
  final _lookupNumberCtrl = TextEditingController(text: '+15559998888');
  final Set<String> _lookupFields = {'line_type_intelligence'};

  @override
  void dispose() {
    _fromEmailCtrl.dispose();
    _toEmailCtrl.dispose();
    _subjectCtrl.dispose();
    _htmlBodyCtrl.dispose();
    _listNameCtrl.dispose();
    _contentNameCtrl.dispose();
    _contentBodyCtrl.dispose();
    _contentSidCtrl.dispose();
    _lookupNumberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          icon: Icons.email_outlined,
          title: 'Email, Content & Lookup',
          subtitle: 'SendGrid Email & Contacts, Content Templates & Lookup v2',
        ),
        FeatureCard(
          title: 'SendGrid Email & Marketing',
          subtitle:
              'Transactional emails, contacts, lists, templates & suppressions',
          children: [
            AppTextField(
              controller: _fromEmailCtrl,
              label: 'From Email',
              keyboardType: TextInputType.emailAddress,
            ),
            AppTextField(
              controller: _toEmailCtrl,
              label: 'To Email',
              keyboardType: TextInputType.emailAddress,
            ),
            AppTextField(
              controller: _subjectCtrl,
              label: 'Subject',
            ),
            AppTextField(
              controller: _htmlBodyCtrl,
              label: 'HTML Body',
              maxLines: 2,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.send),
                  label: const Text('Send Email'),
                  onPressed: () => widget.appState.runAction(
                    'SendGrid Send Email',
                    (c) => c.email().sendEmail(
                          fromEmail: _fromEmailCtrl.text.trim(),
                          toEmail: _toEmailCtrl.text.trim(),
                          subject: _subjectCtrl.text,
                          htmlBody: _htmlBodyCtrl.text,
                        ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Upsert Contact',
                    (c) => c.email().upsertContacts(
                      contacts: [
                        {'email': _toEmailCtrl.text.trim()}
                      ],
                    ),
                  ),
                  child: const Text('Upsert Contact'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Search Contacts',
                    (c) => c.email().searchContacts(
                          "email LIKE '${_toEmailCtrl.text.trim().split('@').first}%'",
                        ),
                  ),
                  child: const Text('Search Contacts'),
                ),
              ],
            ),
            const Divider(height: 24),
            AppTextField(
              controller: _listNameCtrl,
              label: 'Contact List Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Create Contact List',
                    (c) => c.email().createList(_listNameCtrl.text.trim()),
                  ),
                  child: const Text('Create List'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Contact Lists',
                    (c) => c.email().listLists(),
                  ),
                  child: const Text('List Lists'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Dynamic Templates',
                    (c) => c.email().listTemplates(generations: 'dynamic'),
                  ),
                  child: const Text('Templates'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Bounces',
                    (c) => c.email().listBounces(),
                  ),
                  child: const Text('Bounces'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Global Unsubscribes',
                    (c) => c.email().listGlobalUnsubscribes(),
                  ),
                  child: const Text('Unsubscribes'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Twilio Content Templates',
          subtitle:
              'Create, list, fetch, and delete reusable Content API templates',
          children: [
            AppTextField(
              controller: _contentNameCtrl,
              label: 'Template Friendly Name',
            ),
            AppTextField(
              controller: _contentBodyCtrl,
              label: 'Text Template Body',
              maxLines: 2,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Create Content Template',
                      (c) => c.content.createContent(
                        friendlyName: _contentNameCtrl.text.trim(),
                        language: 'en',
                        types: {
                          'twilio/text': {'body': _contentBodyCtrl.text},
                        },
                      ),
                    );
                    if (res?.sid != null) {
                      _contentSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Create Content'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Content Templates',
                    (c) => c.content.listContent(pageSize: '20'),
                  ),
                  child: const Text('List Content'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _contentSidCtrl,
              label: 'Content SID (HX...)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Get Content Template',
                    (c) => c.content.getContent(_contentSidCtrl.text.trim()),
                  ),
                  child: const Text('Fetch'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Delete Content Template',
                    (c) => c.content.deleteContent(_contentSidCtrl.text.trim()),
                  ),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Lookup v2',
          subtitle:
              'Inspect phone number carrier, line type, caller name & risk',
          children: [
            AppTextField(
              controller: _lookupNumberCtrl,
              label: 'Phone Number (E.164)',
              keyboardType: TextInputType.phone,
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final field in const [
                  'line_type_intelligence',
                  'caller_name',
                  'sim_swap',
                  'sms_pumping_risk',
                ])
                  FilterChip(
                    label: Text(field),
                    selected: _lookupFields.contains(field),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _lookupFields.add(field);
                        } else {
                          _lookupFields.remove(field);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('Lookup Phone Number'),
              onPressed: () => widget.appState.runAction(
                'Lookup Phone Number',
                (c) => c.lookup.lookupPhoneNumber(
                  phoneNumber: _lookupNumberCtrl.text.trim(),
                  fields: _lookupFields.isEmpty ? null : _lookupFields.toList(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
