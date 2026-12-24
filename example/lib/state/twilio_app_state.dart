import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

/// Holds credentials, lazily builds [TwilioClient], and records API responses
/// and structured [LogHelper] events for display in the example app.
class TwilioAppState extends ChangeNotifier {
  String accountSid;
  String authToken;
  String twilioNumber;
  String subaccountSid;
  String messagingServiceSid;
  String messengerId;
  String sendGridApiKey;
  String syncServiceSid;
  String segmentWriteKey;
  bool segmentEuRegion;
  String apiKeySid;
  String apiKeySecret;
  bool loggingEnabled;

  final http.Client? httpClient;

  TwilioResponse? _lastResponse;
  String? _lastActionTitle;
  String? _lastException;
  bool _isLoading = false;
  final List<String> _logs = <String>[];

  TwilioAppState({
    this.accountSid = '',
    this.authToken = '',
    this.twilioNumber = '',
    this.subaccountSid = '',
    this.messagingServiceSid = '',
    this.messengerId = '',
    this.sendGridApiKey = '',
    this.syncServiceSid = '',
    this.segmentWriteKey = '',
    this.segmentEuRegion = false,
    this.apiKeySid = '',
    this.apiKeySecret = '',
    this.loggingEnabled = true,
    this.httpClient,
  }) {
    _configureLogging();
  }

  TwilioResponse? get lastResponse => _lastResponse;
  String? get lastActionTitle => _lastActionTitle;
  String? get lastException => _lastException;
  bool get isLoading => _isLoading;
  List<String> get logs => List.unmodifiable(_logs);

  bool get hasBasicCreds =>
      accountSid.trim().isNotEmpty && authToken.trim().isNotEmpty;

  TwilioClient get client => TwilioClient(
        accountSid: accountSid.trim(),
        authToken: authToken.trim(),
        twilioNumber: twilioNumber.trim(),
        subaccountSid:
            subaccountSid.trim().isEmpty ? null : subaccountSid.trim(),
        messagingServiceSid: messagingServiceSid.trim().isEmpty
            ? null
            : messagingServiceSid.trim(),
        messengerId: messengerId.trim().isEmpty ? null : messengerId.trim(),
        sendGridApiKey:
            sendGridApiKey.trim().isEmpty ? null : sendGridApiKey.trim(),
        syncServiceSid:
            syncServiceSid.trim().isEmpty ? null : syncServiceSid.trim(),
        segmentWriteKey:
            segmentWriteKey.trim().isEmpty ? null : segmentWriteKey.trim(),
        segmentEuRegion: segmentEuRegion,
        httpClient: httpClient,
      );

  void _configureLogging() {
    LogHelper.configure(
      level: loggingEnabled ? Level.FINE : Level.OFF,
      onRecord: (LogRecord record) {
        final timestamp = record.time.toIso8601String().substring(11, 19);
        final entry =
            '[$timestamp] ${record.level.name} ${record.loggerName}: ${record.message}';
        _logs.insert(0, entry);
        if (_logs.length > 100) {
          _logs.removeLast();
        }
        notifyListeners();
      },
    );
  }

  void updateCredentials({
    required String accountSid,
    required String authToken,
    required String twilioNumber,
    required String subaccountSid,
    required String messagingServiceSid,
    required String messengerId,
    required String sendGridApiKey,
    required String syncServiceSid,
    required String segmentWriteKey,
    required bool segmentEuRegion,
    required String apiKeySid,
    required String apiKeySecret,
    required bool loggingEnabled,
  }) {
    this.accountSid = accountSid;
    this.authToken = authToken;
    this.twilioNumber = twilioNumber;
    this.subaccountSid = subaccountSid;
    this.messagingServiceSid = messagingServiceSid;
    this.messengerId = messengerId;
    this.sendGridApiKey = sendGridApiKey;
    this.syncServiceSid = syncServiceSid;
    this.segmentWriteKey = segmentWriteKey;
    this.segmentEuRegion = segmentEuRegion;
    this.apiKeySid = apiKeySid;
    this.apiKeySecret = apiKeySecret;
    this.loggingEnabled = loggingEnabled;
    _configureLogging();
    notifyListeners();
  }

  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }

  void clearResponse() {
    _lastResponse = null;
    _lastActionTitle = null;
    _lastException = null;
    notifyListeners();
  }

  /// Executes an async [TwilioResponse] action inside [TwilioClient.withHttpClient]
  /// and captures its result or any thrown exception for the UI.
  Future<TwilioResponse?> runAction(
    String title,
    Future<TwilioResponse> Function(TwilioClient client) action,
  ) async {
    _isLoading = true;
    _lastActionTitle = title;
    _lastException = null;
    notifyListeners();

    try {
      final c = client;
      final res = await c.withHttpClient(() => action(c));
      _lastResponse = res;
      return res;
    } catch (e) {
      _lastResponse = null;
      _lastException = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
