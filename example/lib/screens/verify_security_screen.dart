import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

import '../state/twilio_app_state.dart';
import '../widgets/shared_widgets.dart';

/// Covers Verify v2 OTP, TOTP/Push Factors & Challenges, Access Token (JWT)
/// generation, and Webhook signature verification.
class VerifySecurityScreen extends StatefulWidget {
  final TwilioAppState appState;

  const VerifySecurityScreen({super.key, required this.appState});

  @override
  State<VerifySecurityScreen> createState() => _VerifySecurityScreenState();
}

class _VerifySecurityScreenState extends State<VerifySecurityScreen> {
  // Verify OTP
  final _serviceNameCtrl = TextEditingController(text: 'My Verify Service');
  final _serviceSidCtrl = TextEditingController();
  final _recipientCtrl = TextEditingController(text: '+15559998888');
  final _otpCodeCtrl = TextEditingController();
  VerificationChannel _channel = VerificationChannel.SMS;

  // Verify Factors & Challenges
  final _identityCtrl = TextEditingController(text: 'user_uuid_123');
  final _factorNameCtrl = TextEditingController(text: 'Authenticator App');
  final _factorSidCtrl = TextEditingController();
  final _authPayloadCtrl = TextEditingController();
  final _challengeMsgCtrl = TextEditingController(text: 'Approve sign-in');
  final _challengeSidCtrl = TextEditingController();

  // Access Token (local offline)
  final _tokenIdentityCtrl = TextEditingController(text: 'alice');
  final _tokenRoomCtrl = TextEditingController(text: 'daily-standup');
  bool _grantVideo = true;
  bool _grantVoice = true;
  bool _grantChat = false;
  bool _grantSync = false;
  bool _grantTaskRouter = false;
  String? _generatedJwt;

  // Webhook Verifier (local offline)
  final _webhookUrlCtrl =
      TextEditingController(text: 'https://example.com/twilio/webhook');
  final _webhookParamsCtrl = TextEditingController(
    text: '{"From": "+15550000000", "Body": "Hello"}',
  );
  final _webhookSigCtrl = TextEditingController();
  String? _webhookResult;

  @override
  void dispose() {
    _serviceNameCtrl.dispose();
    _serviceSidCtrl.dispose();
    _recipientCtrl.dispose();
    _otpCodeCtrl.dispose();
    _identityCtrl.dispose();
    _factorNameCtrl.dispose();
    _factorSidCtrl.dispose();
    _authPayloadCtrl.dispose();
    _challengeMsgCtrl.dispose();
    _challengeSidCtrl.dispose();
    _tokenIdentityCtrl.dispose();
    _tokenRoomCtrl.dispose();
    _webhookUrlCtrl.dispose();
    _webhookParamsCtrl.dispose();
    _webhookSigCtrl.dispose();
    super.dispose();
  }

  void _generateAccessToken() {
    final accountSid = widget.appState.accountSid.trim().isEmpty
        ? 'AC00000000000000000000000000000000'
        : widget.appState.accountSid.trim();
    final apiKeySid = widget.appState.apiKeySid.trim().isEmpty
        ? 'SK00000000000000000000000000000000'
        : widget.appState.apiKeySid.trim();
    final apiKeySecret = widget.appState.apiKeySecret.trim().isEmpty
        ? 'demo_secret_key_for_local_preview'
        : widget.appState.apiKeySecret.trim();

    final token = TwilioAccessToken(
      accountSid: accountSid,
      apiKeySid: apiKeySid,
      apiKeySecret: apiKeySecret,
      identity: _tokenIdentityCtrl.text.trim(),
      ttl: const Duration(hours: 1),
    );
    if (_grantVideo) {
      token.addGrant(VideoGrant(room: _tokenRoomCtrl.text.trim()));
    }
    if (_grantVoice) {
      token.addGrant(VoiceGrant(incomingAllow: true));
    }
    if (_grantChat) {
      token.addGrant(ChatGrant(serviceSid: 'IS_DEMO_CHAT'));
    }
    if (_grantSync) {
      token.addGrant(
        SyncGrant(
          serviceSid: widget.appState.syncServiceSid.trim().isEmpty
              ? 'IS_DEMO_SYNC'
              : widget.appState.syncServiceSid.trim(),
        ),
      );
    }
    if (_grantTaskRouter) {
      token.addGrant(TaskRouterGrant(workspaceSid: 'WS_DEMO'));
    }

    setState(() {
      _generatedJwt = token.toJwt();
    });
  }

  void _verifyWebhook() {
    try {
      final decoded = jsonDecode(_webhookParamsCtrl.text.trim());
      if (decoded is! Map) {
        setState(() => _webhookResult = 'Params must be a JSON object.');
        return;
      }
      final params = decoded.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
      final authToken = widget.appState.authToken.trim().isEmpty
          ? 'demo_auth_token'
          : widget.appState.authToken.trim();
      final verifier = TwilioWebhookVerifier(authToken: authToken);
      final isValid = verifier.validateRequest(
        url: _webhookUrlCtrl.text.trim(),
        params: params,
        expectedSignature: _webhookSigCtrl.text.trim(),
      );
      setState(() {
        _webhookResult = isValid
            ? 'VALID: Signature matches X-Twilio-Signature.'
            : 'INVALID: Signature does not match.';
      });
    } catch (e) {
      setState(() => _webhookResult = 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          icon: Icons.verified_user_outlined,
          title: 'Verify & Security',
          subtitle: 'OTP, TOTP/Push MFA, Access Tokens (JWT) & Webhooks',
        ),
        FeatureCard(
          title: 'Verify v2 OTP',
          subtitle: 'Create Verify service, send & check OTP across channels',
          children: [
            AppTextField(
              controller: _serviceNameCtrl,
              label: 'New Verify Service Name',
            ),
            FilledButton(
              onPressed: () async {
                final res = await widget.appState.runAction(
                  'Create Verification Service',
                  (c) => c.sms.createVerificationService(
                    serviceName: _serviceNameCtrl.text.trim(),
                  ),
                );
                if (res?.sid != null) {
                  _serviceSidCtrl.text = res!.sid!;
                }
              },
              child: const Text('Create Verify Service'),
            ),
            const Divider(height: 24),
            AppTextField(
              controller: _serviceSidCtrl,
              label: 'Verification Service SID (VA...)',
            ),
            AppTextField(
              controller: _recipientCtrl,
              label: 'Recipient (Phone or Email)',
            ),
            DropdownButtonFormField<VerificationChannel>(
              initialValue: _channel,
              decoration: const InputDecoration(
                labelText: 'Channel',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: VerificationChannel.values
                  .map(
                    (ch) => DropdownMenuItem(value: ch, child: Text(ch.name)),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _channel = val);
              },
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _otpCodeCtrl,
              label: 'OTP Code (for verification)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () => widget.appState.runAction(
                    'Send Verification Code',
                    (c) => c.sms.sendVerificationCode(
                      verificationServiceId: _serviceSidCtrl.text.trim(),
                      recipient: _recipientCtrl.text.trim(),
                      verificationChannel: _channel,
                    ),
                  ),
                  child: const Text('Send OTP'),
                ),
                FilledButton(
                  onPressed: () => widget.appState.runAction(
                    'Verify OTP Code',
                    (c) => c.sms.verifyCode(
                      verificationServiceId: _serviceSidCtrl.text.trim(),
                      recipient: _recipientCtrl.text.trim(),
                      code: _otpCodeCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Verify Code'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'TOTP & Push Factors / Challenges',
          subtitle: 'Enroll authenticator factors and issue MFA challenges',
          children: [
            AppTextField(
              controller: _identityCtrl,
              label: 'User Identity',
            ),
            AppTextField(
              controller: _factorNameCtrl,
              label: 'Factor Friendly Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Create TOTP Factor',
                      (c) => c.sms.createFactor(
                        verificationServiceId: _serviceSidCtrl.text.trim(),
                        identity: _identityCtrl.text.trim(),
                        friendlyName: _factorNameCtrl.text.trim(),
                        factorType: 'totp',
                      ),
                    );
                    if (res?.sid != null) {
                      _factorSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Create TOTP Factor'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Factors',
                    (c) => c.sms.listFactors(
                      verificationServiceId: _serviceSidCtrl.text.trim(),
                      identity: _identityCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('List Factors'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _factorSidCtrl,
              label: 'Factor SID (YF...)',
            ),
            AppTextField(
              controller: _authPayloadCtrl,
              label: 'Auth Payload (e.g. 6-digit TOTP)',
            ),
            AppTextField(
              controller: _challengeMsgCtrl,
              label: 'Challenge Message',
            ),
            AppTextField(
              controller: _challengeSidCtrl,
              label: 'Challenge SID (YC...)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Verify Factor',
                    (c) => c.sms.verifyFactor(
                      verificationServiceId: _serviceSidCtrl.text.trim(),
                      identity: _identityCtrl.text.trim(),
                      factorSid: _factorSidCtrl.text.trim(),
                      authPayload: _authPayloadCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Verify Factor'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Create Challenge',
                      (c) => c.sms.createChallenge(
                        verificationServiceId: _serviceSidCtrl.text.trim(),
                        identity: _identityCtrl.text.trim(),
                        factorSid: _factorSidCtrl.text.trim(),
                        message: _challengeMsgCtrl.text.trim(),
                      ),
                    );
                    if (res?.sid != null) {
                      _challengeSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Create Challenge'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Get Challenge',
                    (c) => c.sms.getChallenge(
                      verificationServiceId: _serviceSidCtrl.text.trim(),
                      identity: _identityCtrl.text.trim(),
                      challengeSid: _challengeSidCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Get Challenge'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Delete Factor',
                    (c) => c.sms.deleteFactor(
                      verificationServiceId: _serviceSidCtrl.text.trim(),
                      identity: _identityCtrl.text.trim(),
                      factorSid: _factorSidCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Delete Factor'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Access Token (JWT) Generator',
          subtitle:
              'Offline HS256 JWT generation with Video, Voice, Chat, Sync & TaskRouter grants',
          children: [
            AppTextField(
              controller: _tokenIdentityCtrl,
              label: 'Identity',
            ),
            AppTextField(
              controller: _tokenRoomCtrl,
              label: 'Video Room Name',
            ),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Video'),
                  selected: _grantVideo,
                  onSelected: (v) => setState(() => _grantVideo = v),
                ),
                FilterChip(
                  label: const Text('Voice'),
                  selected: _grantVoice,
                  onSelected: (v) => setState(() => _grantVoice = v),
                ),
                FilterChip(
                  label: const Text('Chat'),
                  selected: _grantChat,
                  onSelected: (v) => setState(() => _grantChat = v),
                ),
                FilterChip(
                  label: const Text('Sync'),
                  selected: _grantSync,
                  onSelected: (v) => setState(() => _grantSync = v),
                ),
                FilterChip(
                  label: const Text('TaskRouter'),
                  selected: _grantTaskRouter,
                  onSelected: (v) => setState(() => _grantTaskRouter = v),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              icon: const Icon(Icons.vpn_key),
              label: const Text('Generate HS256 JWT'),
              onPressed: _generateAccessToken,
            ),
            if (_generatedJwt != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SelectableText(
                      _generatedJwt!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copy JWT'),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _generatedJwt!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('JWT copied')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        FeatureCard(
          title: 'Webhook Signature Verifier',
          subtitle:
              'Offline X-Twilio-Signature validation for incoming webhooks',
          children: [
            AppTextField(
              controller: _webhookUrlCtrl,
              label: 'Webhook URL',
            ),
            AppTextField(
              controller: _webhookParamsCtrl,
              label: 'POST Parameters (JSON)',
              maxLines: 2,
            ),
            AppTextField(
              controller: _webhookSigCtrl,
              label: 'X-Twilio-Signature Header',
            ),
            FilledButton.tonal(
              onPressed: _verifyWebhook,
              child: const Text('Validate Signature'),
            ),
            if (_webhookResult != null) ...[
              const SizedBox(height: 8),
              Text(
                _webhookResult!,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _webhookResult!.startsWith('VALID')
                      ? Colors.green.shade700
                      : Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
