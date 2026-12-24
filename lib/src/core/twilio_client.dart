import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/core/twilio_account_core.dart';
import 'package:twilio_flutter/src/core/twilio_content_core.dart';
import 'package:twilio_flutter/src/core/twilio_conversations_core.dart';
import 'package:twilio_flutter/src/core/twilio_email_core.dart';
import 'package:twilio_flutter/src/core/twilio_flutter_core.dart';
import 'package:twilio_flutter/src/core/twilio_lookup_core.dart';
import 'package:twilio_flutter/src/core/twilio_messaging_core.dart';
import 'package:twilio_flutter/src/core/twilio_messenger_core.dart';
import 'package:twilio_flutter/src/core/twilio_monitor_core.dart';
import 'package:twilio_flutter/src/core/twilio_segment_core.dart';
import 'package:twilio_flutter/src/core/twilio_serverless_core.dart';
import 'package:twilio_flutter/src/core/twilio_studio_core.dart';
import 'package:twilio_flutter/src/core/twilio_sync_core.dart';
import 'package:twilio_flutter/src/core/twilio_taskrouter_core.dart';
import 'package:twilio_flutter/src/core/twilio_video_core.dart';
import 'package:twilio_flutter/src/core/twilio_voice_core.dart';

/// Unified entry point for all Twilio and SendGrid clients.
///
/// Shares [accountSid], [authToken], [twilioNumber], and [subaccountSid] across
/// lazily-initialized sub-clients while keeping all standalone classes
/// (`TwilioFlutter`, `TwilioVoice`, etc.) 100% compatible.
class TwilioClient {
  final String accountSid;
  final String authToken;
  final String twilioNumber;
  final String? subaccountSid;
  final String? messagingServiceSid;
  final String? messengerId;
  final String? sendGridApiKey;
  final String? syncServiceSid;
  final String? segmentWriteKey;
  final bool segmentEuRegion;
  final http.Client? httpClient;

  TwilioFlutter? _sms;
  TwilioVoice? _voice;
  TwilioLookup? _lookup;
  TwilioAccount? _account;
  TwilioContent? _content;
  TwilioConversations? _conversations;
  TwilioStudio? _studio;
  TwilioVideo? _video;
  TwilioTaskRouter? _taskRouter;
  TwilioMonitor? _monitor;
  TwilioServerless? _serverless;

  /// Creates a unified [TwilioClient].
  TwilioClient({
    required this.accountSid,
    required this.authToken,
    this.twilioNumber = '',
    this.subaccountSid,
    this.messagingServiceSid,
    this.messengerId,
    this.sendGridApiKey,
    this.syncServiceSid,
    this.segmentWriteKey,
    this.segmentEuRegion = false,
    this.httpClient,
  });

  /// Runs [action] using [httpClient] (if provided) scoped to this async zone,
  /// without mutating global `GetIt` state.
  Future<T> withHttpClient<T>(Future<T> Function() action) {
    if (httpClient == null) return action();
    return runZoned(action, zoneValues: {#twilioHttpClient: httpClient});
  }

  /// SMS, WhatsApp, and Verify client ([TwilioFlutter]).
  TwilioFlutter get sms => _sms ??= TwilioFlutter(
        accountSid: accountSid,
        authToken: authToken,
        twilioNumber: twilioNumber,
        subaccountSid: subaccountSid,
      );

  /// Alias for [sms].
  TwilioFlutter get flutter => sms;

  /// Programmable Voice, Recordings, Transcriptions, and Conferences client.
  TwilioVoice get voice => _voice ??= TwilioVoice(
        accountSid: accountSid,
        authToken: authToken,
        twilioNumber: twilioNumber,
        subaccountSid: subaccountSid,
      );

  /// Twilio Lookup v2 client.
  TwilioLookup get lookup => _lookup ??= TwilioLookup(
        accountSid: accountSid,
        authToken: authToken,
      );

  /// Subaccounts, Phone Numbers, and Usage Records client.
  TwilioAccount get account => _account ??= TwilioAccount(
        accountSid: accountSid,
        authToken: authToken,
        subaccountSid: subaccountSid,
      );

  /// Twilio Content API client.
  TwilioContent get content => _content ??= TwilioContent(
        accountSid: accountSid,
        authToken: authToken,
      );

  /// Twilio Conversations API client.
  TwilioConversations get conversations =>
      _conversations ??= TwilioConversations(
        accountSid: accountSid,
        authToken: authToken,
      );

  /// Twilio Studio v2 client.
  TwilioStudio get studio => _studio ??= TwilioStudio(
        accountSid: accountSid,
        authToken: authToken,
      );

  /// Twilio Programmable Video REST client.
  TwilioVideo get video => _video ??= TwilioVideo(
        accountSid: accountSid,
        authToken: authToken,
      );

  /// Twilio TaskRouter v1 client.
  TwilioTaskRouter get taskRouter => _taskRouter ??= TwilioTaskRouter(
        accountSid: accountSid,
        authToken: authToken,
      );

  /// Twilio Monitor v1 client.
  TwilioMonitor get monitor => _monitor ??= TwilioMonitor(
        accountSid: accountSid,
        authToken: authToken,
      );

  /// Twilio Serverless v1 client.
  TwilioServerless get serverless => _serverless ??= TwilioServerless(
        accountSid: accountSid,
        authToken: authToken,
      );

  /// Returns a [TwilioMessagingService] for [sid] (or [messagingServiceSid]).
  TwilioMessagingService messagingService([String? sid]) {
    final resolvedSid = sid ?? messagingServiceSid;
    if (resolvedSid == null || resolvedSid.isEmpty) {
      throw ArgumentError(
          'messagingServiceSid must be provided either in TwilioClient or messagingService(sid)');
    }
    return TwilioMessagingService(
      accountSid: accountSid,
      authToken: authToken,
      messagingServiceSid: resolvedSid,
      subaccountSid: subaccountSid,
    );
  }

  /// Returns a [TwilioMessenger] for [pageId] (or [messengerId]).
  TwilioMessenger messenger([String? pageId]) {
    final resolvedId = pageId ?? messengerId;
    if (resolvedId == null || resolvedId.isEmpty) {
      throw ArgumentError(
          'messengerId must be provided either in TwilioClient or messenger(pageId)');
    }
    return TwilioMessenger(
      accountSid: accountSid,
      authToken: authToken,
      messengerId: resolvedId,
      subaccountSid: subaccountSid,
    );
  }

  /// Returns a [TwilioEmail] client for [apiKey] (or [sendGridApiKey]).
  TwilioEmail email([String? apiKey]) {
    final resolvedKey = apiKey ?? sendGridApiKey;
    if (resolvedKey == null || resolvedKey.isEmpty) {
      throw ArgumentError(
          'sendGridApiKey must be provided either in TwilioClient or email(apiKey)');
    }
    return TwilioEmail(apiKey: resolvedKey);
  }

  /// Returns a [TwilioSync] client for [serviceSid] (or [syncServiceSid]).
  TwilioSync sync([String? serviceSid]) {
    final resolvedSid = serviceSid ?? syncServiceSid;
    if (resolvedSid == null || resolvedSid.isEmpty) {
      throw ArgumentError(
          'syncServiceSid must be provided either in TwilioClient or sync(serviceSid)');
    }
    return TwilioSync(
      accountSid: accountSid,
      authToken: authToken,
      serviceSid: resolvedSid,
    );
  }

  /// Returns a [TwilioSegment] client for [writeKey] (or [segmentWriteKey]).
  TwilioSegment segment([String? writeKey, bool? euRegion]) {
    final resolvedKey = writeKey ?? segmentWriteKey;
    if (resolvedKey == null || resolvedKey.isEmpty) {
      throw ArgumentError(
          'segmentWriteKey must be provided either in TwilioClient or segment(writeKey)');
    }
    return TwilioSegment(
      writeKey: resolvedKey,
      euRegion: euRegion ?? segmentEuRegion,
    );
  }
}
