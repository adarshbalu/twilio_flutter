import 'package:flutter/material.dart';

import 'screens/email_content_lookup_screen.dart';
import 'screens/messaging_screen.dart';
import 'screens/platform_screen.dart';
import 'screens/verify_security_screen.dart';
import 'screens/voice_video_conv_screen.dart';
import 'state/twilio_app_state.dart';
import 'widgets/shared_widgets.dart';

void main() {
  runApp(TwilioExampleApp());
}

/// Root Material 3 application showcasing all features of `twilio_flutter`.
class TwilioExampleApp extends StatelessWidget {
  final TwilioAppState? appState;

  TwilioExampleApp({super.key, this.appState});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Twilio Flutter Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF22F46),
        ),
      ),
      home: TwilioHomeShell(appState: appState ?? TwilioAppState()),
    );
  }
}

class TwilioHomeShell extends StatefulWidget {
  final TwilioAppState appState;

  const TwilioHomeShell({super.key, required this.appState});

  @override
  State<TwilioHomeShell> createState() => _TwilioHomeShellState();
}

class _TwilioHomeShellState extends State<TwilioHomeShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    (
      label: 'Messaging',
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
    ),
    (
      label: 'Verify',
      icon: Icons.verified_user_outlined,
      selectedIcon: Icons.verified_user,
    ),
    (
      label: 'Voice/Video',
      icon: Icons.call_outlined,
      selectedIcon: Icons.call,
    ),
    (
      label: 'Email/Lookup',
      icon: Icons.email_outlined,
      selectedIcon: Icons.email,
    ),
    (
      label: 'Platform',
      icon: Icons.hub_outlined,
      selectedIcon: Icons.hub,
    ),
  ];

  void _openCredentialsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => _CredentialsDialog(appState: widget.appState),
    );
  }

  void _openLogsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.9,
        builder: (_, scrollController) => ListenableBuilder(
          listenable: widget.appState,
          builder: (_, __) {
            final logs = widget.appState.logs;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.terminal, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'LogHelper Output (${logs.length})',
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: widget.appState.clearLogs,
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: logs.isEmpty
                      ? const Center(
                          child: Text('No log records captured yet.'),
                        )
                      : ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.all(12),
                          itemCount: logs.length,
                          itemBuilder: (_, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: SelectableText(
                              logs[i],
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return MessagingScreen(appState: widget.appState);
      case 1:
        return VerifySecurityScreen(appState: widget.appState);
      case 2:
        return VoiceVideoConvScreen(appState: widget.appState);
      case 3:
        return EmailContentLookupScreen(appState: widget.appState);
      case 4:
      default:
        return PlatformScreen(appState: widget.appState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final content = SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CredentialsBanner(
                    appState: widget.appState,
                    onConfigure: _openCredentialsDialog,
                  ),
                  const SizedBox(height: 12),
                  ResponseInspector(appState: widget.appState),
                  _buildCurrentPage(),
                ],
              ),
            ),
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Twilio Flutter Explorer'),
            actions: [
              IconButton(
                tooltip: 'Live Logs',
                icon: const Icon(Icons.terminal),
                onPressed: _openLogsSheet,
              ),
              IconButton(
                tooltip: 'Credentials',
                icon: const Icon(Icons.key),
                onPressed: _openCredentialsDialog,
              ),
            ],
          ),
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (i) =>
                          setState(() => _selectedIndex = i),
                      labelType: NavigationRailLabelType.all,
                      destinations: _destinations
                          .map(
                            (d) => NavigationRailDestination(
                              icon: Icon(d.icon),
                              selectedIcon: Icon(d.selectedIcon),
                              label: Text(d.label),
                            ),
                          )
                          .toList(),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: content),
                  ],
                )
              : content,
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  destinations: _destinations
                      .map(
                        (d) => NavigationDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: d.label,
                        ),
                      )
                      .toList(),
                ),
        );
      },
    );
  }
}

class _CredentialsDialog extends StatefulWidget {
  final TwilioAppState appState;

  const _CredentialsDialog({required this.appState});

  @override
  State<_CredentialsDialog> createState() => _CredentialsDialogState();
}

class _CredentialsDialogState extends State<_CredentialsDialog> {
  late final TextEditingController _accountSidCtrl;
  late final TextEditingController _authTokenCtrl;
  late final TextEditingController _twilioNumCtrl;
  late final TextEditingController _subaccountCtrl;
  late final TextEditingController _msSidCtrl;
  late final TextEditingController _messengerIdCtrl;
  late final TextEditingController _sendGridCtrl;
  late final TextEditingController _syncSidCtrl;
  late final TextEditingController _segmentKeyCtrl;
  late final TextEditingController _apiKeySidCtrl;
  late final TextEditingController _apiKeySecretCtrl;
  late bool _segmentEu;
  late bool _loggingEnabled;

  @override
  void initState() {
    super.initState();
    final s = widget.appState;
    _accountSidCtrl = TextEditingController(text: s.accountSid);
    _authTokenCtrl = TextEditingController(text: s.authToken);
    _twilioNumCtrl = TextEditingController(text: s.twilioNumber);
    _subaccountCtrl = TextEditingController(text: s.subaccountSid);
    _msSidCtrl = TextEditingController(text: s.messagingServiceSid);
    _messengerIdCtrl = TextEditingController(text: s.messengerId);
    _sendGridCtrl = TextEditingController(text: s.sendGridApiKey);
    _syncSidCtrl = TextEditingController(text: s.syncServiceSid);
    _segmentKeyCtrl = TextEditingController(text: s.segmentWriteKey);
    _apiKeySidCtrl = TextEditingController(text: s.apiKeySid);
    _apiKeySecretCtrl = TextEditingController(text: s.apiKeySecret);
    _segmentEu = s.segmentEuRegion;
    _loggingEnabled = s.loggingEnabled;
  }

  @override
  void dispose() {
    _accountSidCtrl.dispose();
    _authTokenCtrl.dispose();
    _twilioNumCtrl.dispose();
    _subaccountCtrl.dispose();
    _msSidCtrl.dispose();
    _messengerIdCtrl.dispose();
    _sendGridCtrl.dispose();
    _syncSidCtrl.dispose();
    _segmentKeyCtrl.dispose();
    _apiKeySidCtrl.dispose();
    _apiKeySecretCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Twilio & Partner Credentials'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _accountSidCtrl,
                label: 'Account SID (AC...)',
              ),
              AppTextField(
                controller: _authTokenCtrl,
                label: 'Auth Token',
                obscureText: true,
              ),
              AppTextField(
                controller: _twilioNumCtrl,
                label: 'Twilio Number (E.164)',
              ),
              AppTextField(
                controller: _subaccountCtrl,
                label: 'Subaccount SID (optional)',
              ),
              AppTextField(
                controller: _msSidCtrl,
                label: 'Messaging Service SID (MG...)',
              ),
              AppTextField(
                controller: _messengerIdCtrl,
                label: 'Messenger Page ID',
              ),
              AppTextField(
                controller: _sendGridCtrl,
                label: 'SendGrid API Key (SG...)',
                obscureText: true,
              ),
              AppTextField(
                controller: _syncSidCtrl,
                label: 'Sync Service SID (IS...)',
              ),
              AppTextField(
                controller: _segmentKeyCtrl,
                label: 'Segment Write Key',
                obscureText: true,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Segment EU Region'),
                value: _segmentEu,
                onChanged: (v) => setState(() => _segmentEu = v),
              ),
              AppTextField(
                controller: _apiKeySidCtrl,
                label: 'API Key SID (SK... for JWT)',
              ),
              AppTextField(
                controller: _apiKeySecretCtrl,
                label: 'API Key Secret (for JWT)',
                obscureText: true,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable LogHelper (FINE)'),
                value: _loggingEnabled,
                onChanged: (v) => setState(() => _loggingEnabled = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            widget.appState.updateCredentials(
              accountSid: _accountSidCtrl.text,
              authToken: _authTokenCtrl.text,
              twilioNumber: _twilioNumCtrl.text,
              subaccountSid: _subaccountCtrl.text,
              messagingServiceSid: _msSidCtrl.text,
              messengerId: _messengerIdCtrl.text,
              sendGridApiKey: _sendGridCtrl.text,
              syncServiceSid: _syncSidCtrl.text,
              segmentWriteKey: _segmentKeyCtrl.text,
              segmentEuRegion: _segmentEu,
              apiKeySid: _apiKeySidCtrl.text,
              apiKeySecret: _apiKeySecretCtrl.text,
              loggingEnabled: _loggingEnabled,
            );
            Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
