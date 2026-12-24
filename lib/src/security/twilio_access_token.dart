import 'dart:convert';

import 'package:twilio_flutter/src/security/twilio_crypto.dart';

/// Base class for Twilio Access Token grants.
abstract class TwilioGrant {
  String get key;
  Map<String, dynamic> toPayload();
}

/// Grant for Twilio Programmable Video rooms.
class VideoGrant extends TwilioGrant {
  final String? room;
  VideoGrant({this.room});

  @override
  String get key => 'video';

  @override
  Map<String, dynamic> toPayload() => {
        if (room != null && room!.isNotEmpty) 'room': room,
      };
}

/// Grant for Twilio Programmable Voice SDK.
class VoiceGrant extends TwilioGrant {
  final String? outgoingApplicationSid;
  final Map<String, dynamic>? outgoingApplicationParams;
  final String? pushCredentialSid;
  final bool? incomingAllow;

  VoiceGrant({
    this.outgoingApplicationSid,
    this.outgoingApplicationParams,
    this.pushCredentialSid,
    this.incomingAllow,
  });

  @override
  String get key => 'voice';

  @override
  Map<String, dynamic> toPayload() => {
        if (outgoingApplicationSid != null &&
            outgoingApplicationSid!.isNotEmpty)
          'outgoing': {
            'application_sid': outgoingApplicationSid,
            if (outgoingApplicationParams != null)
              'params': outgoingApplicationParams,
          },
        if (pushCredentialSid != null && pushCredentialSid!.isNotEmpty)
          'push_credential_sid': pushCredentialSid,
        if (incomingAllow != null) 'incoming': {'allow': incomingAllow},
      };
}

/// Grant for Twilio Conversations / Chat.
class ChatGrant extends TwilioGrant {
  final String? serviceSid;
  final String? pushCredentialSid;

  ChatGrant({this.serviceSid, this.pushCredentialSid});

  @override
  String get key => 'chat';

  @override
  Map<String, dynamic> toPayload() => {
        if (serviceSid != null && serviceSid!.isNotEmpty)
          'service_sid': serviceSid,
        if (pushCredentialSid != null && pushCredentialSid!.isNotEmpty)
          'push_credential_sid': pushCredentialSid,
      };
}

/// Grant for Twilio Sync.
class SyncGrant extends TwilioGrant {
  final String? serviceSid;
  SyncGrant({this.serviceSid});

  @override
  String get key => 'data_sync';

  @override
  Map<String, dynamic> toPayload() => {
        if (serviceSid != null && serviceSid!.isNotEmpty)
          'service_sid': serviceSid,
      };
}

/// Grant for Twilio TaskRouter Workers.
class TaskRouterGrant extends TwilioGrant {
  final String? workspaceSid;
  final String? workerSid;
  final String? role;

  TaskRouterGrant({this.workspaceSid, this.workerSid, this.role});

  @override
  String get key => 'task_router';

  @override
  Map<String, dynamic> toPayload() => {
        if (workspaceSid != null && workspaceSid!.isNotEmpty)
          'workspace_sid': workspaceSid,
        if (workerSid != null && workerSid!.isNotEmpty) 'worker_sid': workerSid,
        if (role != null && role!.isNotEmpty) 'role': role,
      };
}

/// Generates HS256 JWT Access Tokens for Twilio client SDKs (Video, Voice,
/// Conversations, Sync, TaskRouter) using an API Key SID and Secret.
class TwilioAccessToken {
  final String accountSid;
  final String apiKeySid;
  final String apiKeySecret;
  final String? identity;
  final Duration ttl;
  final String? region;
  final List<TwilioGrant> _grants = [];

  TwilioAccessToken({
    required this.accountSid,
    required this.apiKeySid,
    required this.apiKeySecret,
    this.identity,
    this.ttl = const Duration(hours: 1),
    this.region,
  });

  /// Attaches a [TwilioGrant] to this token.
  void addGrant(TwilioGrant grant) {
    _grants.add(grant);
  }

  static String _base64UrlEncode(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  /// Serializes this Access Token into a signed HS256 JWT string.
  String toJwt({DateTime? now}) {
    final issuedAt =
        (now ?? DateTime.now().toUtc()).millisecondsSinceEpoch ~/ 1000;
    final exp = issuedAt + ttl.inSeconds;

    final header = <String, dynamic>{
      'typ': 'JWT',
      'alg': 'HS256',
      'cty': 'twilio-fpa;v=1',
      if (region != null && region!.isNotEmpty) 'twr': region,
    };

    final grantsMap = <String, dynamic>{
      if (identity != null && identity!.isNotEmpty) 'identity': identity,
    };
    for (final grant in _grants) {
      grantsMap[grant.key] = grant.toPayload();
    }

    final payload = <String, dynamic>{
      'jti': '$apiKeySid-$issuedAt',
      'iss': apiKeySid,
      'sub': accountSid,
      'iat': issuedAt,
      'nbf': issuedAt,
      'exp': exp,
      'grants': grantsMap,
    };

    final encodedHeader = _base64UrlEncode(utf8.encode(jsonEncode(header)));
    final encodedPayload = _base64UrlEncode(utf8.encode(jsonEncode(payload)));
    final signingInput = '$encodedHeader.$encodedPayload';
    final signature = TwilioCrypto.hmacSha256(
      utf8.encode(apiKeySecret),
      utf8.encode(signingInput),
    );
    return '$signingInput.${_base64UrlEncode(signature)}';
  }
}
