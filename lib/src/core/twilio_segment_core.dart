import 'package:twilio_flutter/src/segment/repositories/twilio_segment_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/http_call_guard.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

/// Client for Twilio Segment HTTP Tracking API v1
/// (`https://api.segment.io/v1` / `https://events.eu1.segmentapis.com/v1`).
class TwilioSegment {
  late final Map<String, String> _headers;
  late final TwilioSegmentRepository _repo;
  final bool euRegion;

  /// Creates a [TwilioSegment] client with a Segment Source [writeKey].
  TwilioSegment({required String writeKey, this.euRegion = false}) {
    registerServices();
    _headers = RequestUtils.generateBasicJsonHeaders('$writeKey:');
    _repo = locator.get<TwilioSegmentRepository>(
        instanceName: "TwilioSegmentRepositoryImpl");
  }

  Map<String, dynamic> _buildPayload({
    String? userId,
    String? anonymousId,
    Map<String, dynamic>? context,
    String? timestamp,
    Map<String, dynamic>? extra,
  }) {
    final hasUser = userId != null && userId.isNotEmpty;
    final hasAnon = anonymousId != null && anonymousId.isNotEmpty;
    if (!hasUser && !hasAnon) {
      throw ArgumentError('Either userId or anonymousId must be provided');
    }
    final payload = <String, dynamic>{...?extra};
    if (hasUser) payload['userId'] = userId;
    if (hasAnon) payload['anonymousId'] = anonymousId;
    if (context != null && context.isNotEmpty) payload['context'] = context;
    if (timestamp != null && timestamp.isNotEmpty) {
      payload['timestamp'] = timestamp;
    }
    return payload;
  }

  /// Associates [traits] with a user (`POST /v1/identify`).
  Future<TwilioResponse> identify({
    String? userId,
    String? anonymousId,
    Map<String, dynamic>? traits,
    Map<String, dynamic>? context,
    String? timestamp,
  }) =>
      guardHttpCall(
        () => _repo.sendEvent(
          headers: _headers,
          method: 'identify',
          euRegion: euRegion,
          payload: _buildPayload(
            userId: userId,
            anonymousId: anonymousId,
            context: context,
            timestamp: timestamp,
            extra: traits != null ? {'traits': traits} : null,
          ),
        ),
        'Failed to send Segment identify event',
      );

  /// Records a user action (`POST /v1/track`).
  Future<TwilioResponse> track({
    required String event,
    String? userId,
    String? anonymousId,
    Map<String, dynamic>? properties,
    Map<String, dynamic>? context,
    String? timestamp,
  }) =>
      guardHttpCall(
        () => _repo.sendEvent(
          headers: _headers,
          method: 'track',
          euRegion: euRegion,
          payload: _buildPayload(
            userId: userId,
            anonymousId: anonymousId,
            context: context,
            timestamp: timestamp,
            extra: {
              'event': event,
              if (properties != null) 'properties': properties,
            },
          ),
        ),
        'Failed to send Segment track event',
      );

  /// Records a mobile screen view (`POST /v1/screen`).
  Future<TwilioResponse> screen({
    required String name,
    String? userId,
    String? anonymousId,
    Map<String, dynamic>? properties,
    Map<String, dynamic>? context,
    String? timestamp,
  }) =>
      guardHttpCall(
        () => _repo.sendEvent(
          headers: _headers,
          method: 'screen',
          euRegion: euRegion,
          payload: _buildPayload(
            userId: userId,
            anonymousId: anonymousId,
            context: context,
            timestamp: timestamp,
            extra: {
              'name': name,
              if (properties != null) 'properties': properties,
            },
          ),
        ),
        'Failed to send Segment screen event',
      );

  /// Records a web page view (`POST /v1/page`).
  Future<TwilioResponse> page({
    String? name,
    String? category,
    String? userId,
    String? anonymousId,
    Map<String, dynamic>? properties,
    Map<String, dynamic>? context,
    String? timestamp,
  }) =>
      guardHttpCall(
        () => _repo.sendEvent(
          headers: _headers,
          method: 'page',
          euRegion: euRegion,
          payload: _buildPayload(
            userId: userId,
            anonymousId: anonymousId,
            context: context,
            timestamp: timestamp,
            extra: {
              if (name != null && name.isNotEmpty) 'name': name,
              if (category != null && category.isNotEmpty) 'category': category,
              if (properties != null) 'properties': properties,
            },
          ),
        ),
        'Failed to send Segment page event',
      );

  /// Associates a user with a group/organization (`POST /v1/group`).
  Future<TwilioResponse> group({
    required String groupId,
    String? userId,
    String? anonymousId,
    Map<String, dynamic>? traits,
    Map<String, dynamic>? context,
    String? timestamp,
  }) =>
      guardHttpCall(
        () => _repo.sendEvent(
          headers: _headers,
          method: 'group',
          euRegion: euRegion,
          payload: _buildPayload(
            userId: userId,
            anonymousId: anonymousId,
            context: context,
            timestamp: timestamp,
            extra: {
              'groupId': groupId,
              if (traits != null) 'traits': traits,
            },
          ),
        ),
        'Failed to send Segment group event',
      );

  /// Merges [previousId] with [userId] (`POST /v1/alias`).
  Future<TwilioResponse> alias({
    required String previousId,
    required String userId,
    Map<String, dynamic>? context,
    String? timestamp,
  }) =>
      guardHttpCall(
        () => _repo.sendEvent(
          headers: _headers,
          method: 'alias',
          euRegion: euRegion,
          payload: _buildPayload(
            userId: userId,
            context: context,
            timestamp: timestamp,
            extra: {'previousId': previousId},
          ),
        ),
        'Failed to send Segment alias event',
      );

  /// Sends a batch of events (`POST /v1/batch`).
  Future<TwilioResponse> batch(List<Map<String, dynamic>> events) =>
      guardHttpCall(
        () => _repo.sendEvent(
          headers: _headers,
          method: 'batch',
          euRegion: euRegion,
          payload: {'batch': events},
        ),
        'Failed to send Segment batch',
      );
}
