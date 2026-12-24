import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

import '../state/twilio_app_state.dart';

/// Displays a section header with icon, title, and subtitle.
class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const SectionHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
            child: Icon(icon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable Material 3 card for grouping an API feature form and its actions.
class FeatureCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const FeatureCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Compact text field helper with consistent spacing and decoration.
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscureText;
  final int maxLines;
  final TextInputType? keyboardType;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscureText = false,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}

/// Banner indicating credential configuration status with quick-edit button.
class CredentialsBanner extends StatelessWidget {
  final TwilioAppState appState;
  final VoidCallback onConfigure;

  const CredentialsBanner({
    super.key,
    required this.appState,
    required this.onConfigure,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final configured = appState.hasBasicCreds;
    return Material(
      color: configured
          ? theme.colorScheme.secondaryContainer
          : theme.colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
              configured ? Icons.verified_user : Icons.warning_amber_rounded,
              color: configured
                  ? theme.colorScheme.onSecondaryContainer
                  : theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                configured
                    ? 'TwilioClient configured (${appState.accountSid})'
                    : 'Set your Twilio credentials to run live API requests. '
                        'Local tools (JWT & Webhook Verifier) work offline.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: configured
                      ? theme.colorScheme.onSecondaryContainer
                      : theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: onConfigure,
              child: const Text('Credentials'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays the most recent [TwilioResponse] or exception from [TwilioAppState].
class ResponseInspector extends StatelessWidget {
  final TwilioAppState appState;

  const ResponseInspector({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    if (appState.isLoading) {
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text('Running ${appState.lastActionTitle ?? "request"}...'),
            ],
          ),
        ),
      );
    }

    final res = appState.lastResponse;
    final err = appState.lastException;
    if (res == null && err == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isSuccess = res?.isSuccess ?? false;
    final formattedBody = _formatPayload(res, err);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: isSuccess
          ? theme.colorScheme.surfaceContainerHighest
          : theme.colorScheme.errorContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSuccess ? Icons.check_circle : Icons.error_outline,
                  color: isSuccess
                      ? Colors.green.shade700
                      : theme.colorScheme.error,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    appState.lastActionTitle ?? 'Result',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (res != null)
                  Chip(
                    label: Text(
                      '${res.responseState.name} (${res.responseCode})',
                      style: theme.textTheme.labelSmall,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                IconButton(
                  tooltip: 'Copy output',
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: formattedBody));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Response copied')),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: appState.clearResponse,
                ),
              ],
            ),
            if (res?.sid != null || res?.status != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (res?.sid != null)
                    Chip(
                      label: Text('SID: ${res!.sid}'),
                      visualDensity: VisualDensity.compact,
                    ),
                  if (res?.status != null)
                    Chip(
                      label: Text('Status: ${res!.status}'),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            if (res?.errorMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                res!.errorMessage!,
                style: TextStyle(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                formattedBody,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPayload(TwilioResponse? res, String? err) {
    if (err != null) return err;
    if (res == null) return '';
    const encoder = JsonEncoder.withIndent('  ');
    if (res.metadata != null) {
      return encoder.convert(res.metadata);
    }
    if (res.errorData != null) {
      return res.errorData.toString();
    }
    return 'HTTP ${res.responseCode}';
  }
}
