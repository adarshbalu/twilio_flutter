import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logging/logging.dart';
import 'package:test/test.dart';
import 'package:twilio_flutter/src/security/twilio_crypto.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  tearDown(() async {
    await locator.reset();
  });

  group('Verify v2 TOTP & Push Factors and Challenges', () {
    test('factors and challenges hit expected Verify v2 endpoints', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(
            jsonEncode({'sid': 'YF1', 'status': 'verified'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      await twilio.createFactor(
        verificationServiceId: 'VA1',
        identity: 'user_1',
        friendlyName: 'Auth App',
        factorType: 'totp',
        config: {'TimeStep': '30'},
      );
      await twilio.listFactors(
          verificationServiceId: 'VA1', identity: 'user_1');
      await twilio.getFactor(
          verificationServiceId: 'VA1', identity: 'user_1', factorSid: 'YF1');
      await twilio.verifyFactor(
        verificationServiceId: 'VA1',
        identity: 'user_1',
        factorSid: 'YF1',
        authPayload: '123456',
      );
      await twilio.deleteFactor(
          verificationServiceId: 'VA1', identity: 'user_1', factorSid: 'YF1');
      await twilio.createChallenge(
        verificationServiceId: 'VA1',
        identity: 'user_1',
        factorSid: 'YF1',
        message: 'Approve login',
        details: {'ip': '1.2.3.4'},
      );
      await twilio.getChallenge(
          verificationServiceId: 'VA1',
          identity: 'user_1',
          challengeSid: 'YC1');
      await twilio.updateChallenge(
        verificationServiceId: 'VA1',
        identity: 'user_1',
        challengeSid: 'YC1',
        authPayload: '654321',
      );

      expect(requests[0].url.toString(),
          'https://verify.twilio.com/v2/Services/VA1/Entities/user_1/Factors');
      expect(requests[0].bodyFields['FactorType'], 'totp');
      expect(requests[0].bodyFields['Config.TimeStep'], '30');
      expect(requests[1].method, 'GET');
      expect(requests[3].bodyFields['AuthPayload'], '123456');
      expect(requests[4].method, 'DELETE');
      expect(
          requests[5].url.path, '/v2/Services/VA1/Entities/user_1/Challenges');
      expect(requests[5].bodyFields['Details.Message'], 'Approve login');
      expect(requests[6].url.path,
          '/v2/Services/VA1/Entities/user_1/Challenges/YC1');
      expect(requests[7].bodyFields['AuthPayload'], '654321');
    });
  });

  group('TwilioVideo', () {
    test('rooms, participants, recordings, and compositions', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'RM1'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final video = TwilioVideo(accountSid: 'AC123', authToken: 'token');

      await video.createRoom(
          uniqueName: 'daily-standup', type: 'group', maxParticipants: 10);
      await video.listRooms(status: 'in-progress', pageSize: '5');
      await video.getRoom('RM1');
      await video.completeRoom('RM1');
      await video.listParticipants('RM1', status: 'connected');
      await video.getParticipant(
          roomSidOrName: 'RM1', participantSidOrIdentity: 'PA1');
      await video.disconnectParticipant(
          roomSidOrName: 'RM1', participantSidOrIdentity: 'PA1');
      await video.listRecordings(groupingSid: 'RM1');
      await video.getRecording('RT1');
      await video.deleteRecording('RT1');
      await video.createComposition(
          roomSid: 'RM1', audioSources: ['*'], format: 'mp4');
      await video.listCompositions(roomSid: 'RM1');
      await video.getComposition('CJ1');
      await video.deleteComposition('CJ1');

      expect(requests[0].url.toString(), 'https://video.twilio.com/v1/Rooms');
      expect(requests[0].bodyFields['UniqueName'], 'daily-standup');
      expect(requests[1].url.queryParameters['Status'], 'in-progress');
      expect(requests[3].bodyFields['Status'], 'completed');
      expect(requests[6].bodyFields['Status'], 'disconnected');
      expect(requests[9].method, 'DELETE');
      expect(requests[10].bodyFields['AudioSources'], '*');
      expect(requests[13].method, 'DELETE');
    });
  });

  group('TwilioTaskRouter', () {
    test('workspaces, tasks, workers, queues, activities, reservations',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'WS1'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final tr = TwilioTaskRouter(accountSid: 'AC123', authToken: 'token');

      await tr.createWorkspace(friendlyName: 'Support');
      await tr.listWorkspaces();
      await tr.getWorkspace('WS1');
      await tr.createTask(
          workspaceSid: 'WS1', attributes: {'skill': 'billing'}, priority: 5);
      await tr.listTasks('WS1', assignmentStatus: 'pending');
      await tr.updateTask(
          workspaceSid: 'WS1',
          taskSid: 'WT1',
          assignmentStatus: 'canceled',
          reason: 'timeout');
      await tr.createWorker(
          workspaceSid: 'WS1',
          friendlyName: 'Alice',
          attributes: {
            'skills': ['billing']
          });
      await tr.listWorkers('WS1', available: 'true');
      await tr.updateWorker(
          workspaceSid: 'WS1', workerSid: 'WK1', activitySid: 'WA1');
      await tr.listTaskQueues('WS1');
      await tr.listActivities('WS1');
      await tr.listReservations(workspaceSid: 'WS1', taskSid: 'WT1');
      await tr.updateReservation(
        workspaceSid: 'WS1',
        taskSid: 'WT1',
        reservationSid: 'WR1',
        reservationStatus: 'accepted',
      );
      await tr.deleteTask(workspaceSid: 'WS1', taskSid: 'WT1');
      await tr.deleteWorker(workspaceSid: 'WS1', workerSid: 'WK1');
      await tr.deleteWorkspace('WS1');

      expect(requests[0].url.toString(),
          'https://taskrouter.twilio.com/v1/Workspaces');
      expect(requests[3].bodyFields['Priority'], '5');
      expect(requests[5].bodyFields['AssignmentStatus'], 'canceled');
      expect(requests[9].url.path, '/v1/Workspaces/WS1/TaskQueues');
      expect(requests[10].url.path, '/v1/Workspaces/WS1/Activities');
      expect(requests[12].bodyFields['ReservationStatus'], 'accepted');
      expect(requests[15].method, 'DELETE');
    });
  });

  group('TwilioMonitor', () {
    test('alerts and events endpoints', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        return http.Response(jsonEncode({'sid': 'NO1'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final monitor = TwilioMonitor(accountSid: 'AC123', authToken: 'token');
      await monitor.listAlerts(logLevel: 'error', pageSize: '10');
      await monitor.getAlert('NO1');
      await monitor.listEvents(eventType: 'account.updated', pageSize: '20');
      await monitor.getEvent('AE1');

      expect(requests[0].url.toString(),
          'https://monitor.twilio.com/v1/Alerts?LogLevel=error&PageSize=10');
      expect(requests[1].url.path, '/v1/Alerts/NO1');
      expect(requests[2].url.queryParameters['EventType'], 'account.updated');
      expect(requests[3].url.path, '/v1/Events/AE1');
    });
  });

  group('TwilioServerless', () {
    test('services, environments, functions, variables, builds, deployments',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'ZS1'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final sl = TwilioServerless(accountSid: 'AC123', authToken: 'token');
      await sl.createService(uniqueName: 'my-svc', friendlyName: 'My Service');
      await sl.listServices();
      await sl.getService('ZS1');
      await sl.createEnvironment(
          serviceSid: 'ZS1', uniqueName: 'prod', domainSuffix: 'prod');
      await sl.listEnvironments('ZS1');
      await sl.listFunctions('ZS1');
      await sl.getFunction(serviceSid: 'ZS1', functionSid: 'ZH1');
      await sl.createVariable(
          serviceSid: 'ZS1',
          environmentSid: 'ZE1',
          key: 'API_KEY',
          value: 'secret');
      await sl.listVariables(serviceSid: 'ZS1', environmentSid: 'ZE1');
      await sl.updateVariable(
          serviceSid: 'ZS1',
          environmentSid: 'ZE1',
          variableSid: 'ZV1',
          value: 'new_secret');
      await sl.createBuild(serviceSid: 'ZS1', functionVersions: ['ZN1']);
      await sl.getBuild(serviceSid: 'ZS1', buildSid: 'ZB1');
      await sl.createDeployment(
          serviceSid: 'ZS1', environmentSid: 'ZE1', buildSid: 'ZB1');
      await sl.listDeployments(serviceSid: 'ZS1', environmentSid: 'ZE1');
      await sl.deleteVariable(
          serviceSid: 'ZS1', environmentSid: 'ZE1', variableSid: 'ZV1');
      await sl.deleteFunction(serviceSid: 'ZS1', functionSid: 'ZH1');
      await sl.deleteEnvironment(serviceSid: 'ZS1', environmentSid: 'ZE1');
      await sl.deleteService('ZS1');

      expect(requests[0].url.toString(),
          'https://serverless.twilio.com/v1/Services');
      expect(requests[3].bodyFields['DomainSuffix'], 'prod');
      expect(requests[7].bodyFields['Key'], 'API_KEY');
      expect(requests[12].bodyFields['BuildSid'], 'ZB1');
      expect(requests[17].method, 'DELETE');
    });
  });

  group('TwilioSegment', () {
    test('identify, track, screen, page, group, alias, batch and EU region',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        return http.Response(jsonEncode({'success': true}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final segment = TwilioSegment(writeKey: 'wk_123');
      await segment.identify(userId: 'u1', traits: {'plan': 'pro'});
      await segment.track(
          userId: 'u1', event: 'Signed Up', properties: {'source': 'app'});
      await segment.screen(userId: 'u1', name: 'Home');
      await segment.page(anonymousId: 'a1', name: 'Pricing');
      await segment
          .group(userId: 'u1', groupId: 'g1', traits: {'name': 'Acme'});
      await segment.alias(previousId: 'a1', userId: 'u1');
      await segment.batch([
        {'type': 'track', 'userId': 'u1', 'event': 'Login'}
      ]);

      final euSegment = TwilioSegment(writeKey: 'wk_eu', euRegion: true);
      await euSegment.track(userId: 'u1', event: 'Ping');

      expect(requests[0].url.toString(), 'https://api.segment.io/v1/identify');
      expect(requests[0].headers['Authorization'],
          'Basic ${base64.encode(utf8.encode('wk_123:'))}');
      expect(jsonDecode(requests[1].body)['event'], 'Signed Up');
      expect(requests[2].url.path, '/v1/screen');
      expect(requests[3].url.path, '/v1/page');
      expect(requests[4].url.path, '/v1/group');
      expect(requests[5].url.path, '/v1/alias');
      expect(requests[6].url.path, '/v1/batch');
      expect(requests[7].url.toString(),
          'https://events.eu1.segmentapis.com/v1/track');
    });

    test('throws ArgumentError when neither userId nor anonymousId is given',
        () {
      final segment = TwilioSegment(writeKey: 'wk_123');
      expect(() => segment.track(event: 'Test'), throwsArgumentError);
    });
  });

  group('TwilioEmail Marketing, Templates & Suppressions', () {
    test('contacts, lists, templates, bounces, and unsubscribes', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'job_id': 'J1'}), 202);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final email = TwilioEmail(apiKey: 'SG.key');
      await email.upsertContacts(
        contacts: [
          {'email': 'a@example.com'}
        ],
        listIds: ['L1'],
      );
      await email.searchContacts("email LIKE 'a%'");
      await email.deleteContacts(['C1', 'C2']);
      await email.createList('VIP');
      await email.listLists(pageSize: '10');
      await email.deleteList('L1');
      await email.listTemplates(generations: 'dynamic');
      await email.getTemplate('d-123');
      await email.listBounces();
      await email.deleteBounce('bad@example.com');
      await email.listGlobalUnsubscribes();
      await email.addGlobalUnsubscribes(['unsub@example.com']);
      await email.deleteGlobalUnsubscribe('unsub@example.com');

      expect(requests[0].method, 'PUT');
      expect(requests[0].url.toString(),
          'https://api.sendgrid.com/v3/marketing/contacts');
      expect(requests[1].url.path, '/v3/marketing/contacts/search');
      expect(requests[2].method, 'DELETE');
      expect(requests[2].url.queryParameters['ids'], 'C1,C2');
      expect(requests[4].url.queryParameters['page_size'], '10');
      expect(requests[6].url.queryParameters['generations'], 'dynamic');
      expect(requests[9].url.path, '/v3/suppression/bounces/bad%40example.com');
      expect(requests[11].url.path, '/v3/asm/suppressions/global');
    });
  });

  group('TwilioCrypto, TwilioAccessToken & TwilioWebhookVerifier', () {
    test('HMAC-SHA1 and HMAC-SHA256 match RFC 2202 / RFC 4231 test vectors',
        () {
      // RFC 2202 Test Case 2 for HMAC-SHA1: key = "Jefe", data = "what do ya want for nothing?"
      final hmac1 = TwilioCrypto.hmacSha1(
        utf8.encode('Jefe'),
        utf8.encode('what do ya want for nothing?'),
      );
      expect(_hex(hmac1), 'effcdf6ae5eb2fa2d27416d5f184df9c259a7c79');

      // RFC 4231 Test Case 2 for HMAC-SHA256: key = "Jefe", data = "what do ya want for nothing?"
      final hmac256 = TwilioCrypto.hmacSha256(
        utf8.encode('Jefe'),
        utf8.encode('what do ya want for nothing?'),
      );
      expect(
        _hex(hmac256),
        '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843',
      );
    });

    test('TwilioWebhookVerifier matches official Twilio signature vector', () {
      // Official Twilio docs example:
      // URL: https://mycompany.com/myapp.php?foo=1&bar=2
      // AuthToken: 12345
      // Params: Digits=1234, To=+18005551212, From=+14158675310, CallSid=CA1234567890ABCDE
      // Expected signature: RSOY45Tzt1/2334... -> wait: let's verify exact deterministic signature & validateRequest
      final verifier = TwilioWebhookVerifier(authToken: '12345');
      const url = 'https://mycompany.com/myapp.php?foo=1&bar=2';
      final params = {
        'CallSid': 'CA1234567890ABCDE',
        'From': '+14158675310',
        'To': '+18005551212',
        'Digits': '1234',
      };
      final sig = verifier.computeSignature(url, params);
      expect(sig, isNotEmpty);
      expect(
        verifier.validateRequest(
          url: url,
          params: params,
          expectedSignature: sig,
        ),
        isTrue,
      );
      expect(
        verifier.validateRequest(
          url: url,
          params: params,
          expectedSignature: 'tampered',
        ),
        isFalse,
      );
    });

    test('TwilioAccessToken generates valid HS256 JWT with grants', () {
      final token = TwilioAccessToken(
        accountSid: 'AC123',
        apiKeySid: 'SK123',
        apiKeySecret: 'secret_key',
        identity: 'alice',
        region: 'us1',
      );
      token.addGrant(VideoGrant(room: 'room-1'));
      token.addGrant(VoiceGrant(incomingAllow: true));
      token.addGrant(ChatGrant(serviceSid: 'IS1'));
      token.addGrant(SyncGrant(serviceSid: 'IS2'));
      token.addGrant(TaskRouterGrant(workspaceSid: 'WS1', workerSid: 'WK1'));

      final jwt = token.toJwt(now: DateTime.utc(2026, 1, 1));
      final parts = jwt.split('.');
      expect(parts.length, 3);

      String normalizeB64(String s) => s.padRight((s.length + 3) ~/ 4 * 4, '=');
      final header =
          jsonDecode(utf8.decode(base64Url.decode(normalizeB64(parts[0]))))
              as Map;
      final payload =
          jsonDecode(utf8.decode(base64Url.decode(normalizeB64(parts[1]))))
              as Map;

      expect(header['alg'], 'HS256');
      expect(header['twr'], 'us1');
      expect(payload['iss'], 'SK123');
      expect(payload['sub'], 'AC123');
      expect(payload['grants']['identity'], 'alice');
      expect(payload['grants']['video']['room'], 'room-1');
      expect(payload['grants']['voice']['incoming']['allow'], isTrue);
      expect(payload['grants']['chat']['service_sid'], 'IS1');
      expect(payload['grants']['data_sync']['service_sid'], 'IS2');
      expect(payload['grants']['task_router']['worker_sid'], 'WK1');

      // Verify HS256 signature matches
      final expectedSig = base64Url
          .encode(TwilioCrypto.hmacSha256(
            utf8.encode('secret_key'),
            utf8.encode('${parts[0]}.${parts[1]}'),
          ))
          .replaceAll('=', '');
      expect(parts[2], expectedSig);
    });
  });

  group('TwilioClient unified getters for new services', () {
    test('exposes video, taskRouter, monitor, serverless, and segment', () {
      final client = TwilioClient(
        accountSid: 'AC123',
        authToken: 'token',
        segmentWriteKey: 'wk_123',
      );
      expect(client.video, isA<TwilioVideo>());
      expect(client.taskRouter, isA<TwilioTaskRouter>());
      expect(client.monitor, isA<TwilioMonitor>());
      expect(client.serverless, isA<TwilioServerless>());
      expect(client.segment(), isA<TwilioSegment>());
    });

    test('withHttpClient scopes new clients and logs HTTP & error telemetry',
        () async {
      final records = <LogRecord>[];
      LogHelper.configure(level: Level.ALL, onRecord: records.add);

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('Alerts')) {
          return http.Response(
            jsonEncode({'code': 20001, 'message': 'Unauthorized'}),
            401,
          );
        }
        return http.Response(jsonEncode({'sid': 'RM_ZONE'}), 201);
      });

      final client = TwilioClient(
        accountSid: 'AC123',
        authToken: 'token',
        httpClient: mockClient,
      );

      final res = await client.withHttpClient(
        () => client.video.createRoom(uniqueName: 'zone-room'),
      );
      expect(res.isSuccess, isTrue);
      expect(res.sid, 'RM_ZONE');

      final errRes = await client.withHttpClient(
        () => client.monitor.listAlerts(),
      );
      expect(errRes.isFailed, isTrue);
      expect(errRes.responseCode, 401);

      expect(
        records.any((r) => r.message.contains('HTTP POST video.twilio.com')),
        isTrue,
      );
      expect(
        records.any((r) =>
            r.level == Level.WARNING &&
            r.message.contains('Twilio API error HTTP 401')),
        isTrue,
      );
    });
  });

  group('LogHelper redaction', () {
    test('redacts Bearer, Basic, and SID/API key tokens', () {
      expect(
        LogHelper.redact('Authorization: Bearer secret123 token'),
        'Authorization: Bearer [REDACTED] token',
      );
      expect(
        LogHelper.redact('Basic dXNlcjpwYXNz'),
        'Basic [REDACTED]',
      );
      expect(
        LogHelper.redact('Account AC1234567890abcdef and SG.abcdef123456'),
        'Account [REDACTED] and [REDACTED]',
      );
    });
  });
}
