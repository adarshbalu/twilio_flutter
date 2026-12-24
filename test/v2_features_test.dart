import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

void main() {
  tearDown(() async {
    await locator.reset();
  });

  group('Message Media & Feedback', () {
    test('list, get, delete media and submitMessageFeedback', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'ME1'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final twilio = TwilioFlutter(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      await twilio.listMessageMedia('SM1', pageSize: '5');
      await twilio.getMessageMedia('SM1', 'ME1');
      await twilio.deleteMessageMedia('SM1', 'ME1');
      await twilio.submitMessageFeedback('SM1', outcome: 'confirmed');

      expect(requests[0].url.path,
          '/2010-04-01/Accounts/AC123/Messages/SM1/Media.json');
      expect(requests[0].url.queryParameters['PageSize'], '5');
      expect(requests[1].url.path,
          '/2010-04-01/Accounts/AC123/Messages/SM1/Media/ME1.json');
      expect(requests[2].method, 'DELETE');
      expect(requests[3].url.path,
          '/2010-04-01/Accounts/AC123/Messages/SM1/Feedback.json');
      expect(requests[3].bodyFields['Outcome'], 'confirmed');
    });
  });

  group('TwilioVoice Recordings, Transcriptions & Conferences', () {
    test('recordings, transcriptions, and conference operations work',
        () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'RE1'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final voice = TwilioVoice(
        accountSid: 'AC123',
        authToken: 'token',
        twilioNumber: '+15550000000',
      );

      await voice.listRecordings(callSid: 'CA1');
      await voice.getRecording('RE1');
      await voice.deleteRecording('RE1');
      await voice.listTranscriptions();
      await voice.getTranscription('TR1');
      await voice.deleteTranscription('TR1');
      await voice.listConferences(status: 'in-progress');
      await voice.getConference('CF1');
      await voice.updateConference(conferenceSid: 'CF1', status: 'completed');
      await voice.listConferenceParticipants('CF1', muted: true);
      await voice.updateConferenceParticipant(
          conferenceSid: 'CF1', callSid: 'CA1', muted: true, hold: false);
      await voice.kickConferenceParticipant(
          conferenceSid: 'CF1', callSid: 'CA1');

      expect(requests[0].url.queryParameters['CallSid'], 'CA1');
      expect(requests[2].method, 'DELETE');
      expect(requests[3].url.path,
          '/2010-04-01/Accounts/AC123/Transcriptions.json');
      expect(requests[5].method, 'DELETE');
      expect(requests[6].url.queryParameters['Status'], 'in-progress');
      expect(requests[8].bodyFields['Status'], 'completed');
      expect(requests[9].url.queryParameters['Muted'], 'true');
      expect(requests[10].bodyFields['Muted'], 'true');
      expect(requests[10].bodyFields['Hold'], 'false');
      expect(requests[11].method, 'DELETE');
    });
  });

  group('TwilioContent', () {
    test('create, list, get, delete content templates', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'HX1'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final content = TwilioContent(accountSid: 'AC123', authToken: 'token');
      await content.createContent(
        friendlyName: 'Welcome',
        language: 'en',
        types: {
          'twilio/text': {'body': 'Hello {{1}}'}
        },
        variables: {'1': 'Customer'},
      );
      await content.listContent(pageSize: '10');
      await content.getContent('HX1');
      await content.deleteContent('HX1');

      expect(
          requests[0].url.toString(), 'https://content.twilio.com/v1/Content');
      expect(requests[0].headers['Content-Type'], contains('application/json'));
      final createdBody = jsonDecode(requests[0].body) as Map<String, dynamic>;
      expect(createdBody['friendly_name'], 'Welcome');
      expect(requests[1].url.queryParameters['PageSize'], '10');
      expect(requests[2].url.path, '/v1/Content/HX1');
      expect(requests[3].method, 'DELETE');
    });
  });

  group('TwilioConversations', () {
    test('conversation, participant, and message CRUD', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'CH1'}), 201);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final conv = TwilioConversations(accountSid: 'AC123', authToken: 'token');
      await conv.createConversation(friendlyName: 'Support');
      await conv.listConversations(pageSize: '10');
      await conv.getConversation('CH1');
      await conv.updateConversation(
          conversationSid: 'CH1', friendlyName: 'Support 2');
      await conv.addParticipant(
          conversationSid: 'CH1', messagingBindingAddress: '+15559998888');
      await conv.listParticipants('CH1');
      await conv.sendMessage(
          conversationSid: 'CH1', author: 'agent', body: 'Hello');
      await conv.listMessages('CH1');
      await conv.deleteMessage(conversationSid: 'CH1', messageSid: 'IM1');
      await conv.removeParticipant(
          conversationSid: 'CH1', participantSid: 'MB1');
      await conv.deleteConversation('CH1');

      expect(requests[0].url.host, 'conversations.twilio.com');
      expect(requests[3].bodyFields['FriendlyName'], 'Support 2');
      expect(
          requests[4].bodyFields['MessagingBinding.Address'], '+15559998888');
      expect(requests[6].bodyFields['Body'], 'Hello');
      expect(requests[8].method, 'DELETE');
      expect(requests[9].method, 'DELETE');
      expect(requests[10].method, 'DELETE');
    });
  });

  group('TwilioAccount', () {
    test('subaccounts, phone numbers, and usage records', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'AC_SUB'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final account = TwilioAccount(accountSid: 'AC123', authToken: 'token');
      await account.createSubaccount(friendlyName: 'Tenant A');
      await account.listSubaccounts(status: 'active');
      await account.getSubaccount('AC_SUB');
      await account.updateSubaccount(sid: 'AC_SUB', status: 'suspended');
      await account.searchAvailableNumbers(
          countryCode: 'US', areaCode: '415', smsEnabled: true);
      await account.buyPhoneNumber(phoneNumber: '+14155550100');
      await account.listIncomingNumbers(pageSize: '20');
      await account.getIncomingNumber('PN1');
      await account.updateIncomingNumber(
          phoneNumberSid: 'PN1', friendlyName: 'Main');
      await account.releasePhoneNumber('PN1');
      await account.getUsageRecords(
          category: 'sms', startDate: '2026-12-01', endDate: '2026-12-25');

      expect(requests[0].bodyFields['FriendlyName'], 'Tenant A');
      expect(requests[1].url.queryParameters['Status'], 'active');
      expect(requests[3].bodyFields['Status'], 'suspended');
      expect(requests[4].url.path,
          '/2010-04-01/Accounts/AC123/AvailablePhoneNumbers/US/Local.json');
      expect(requests[5].bodyFields['PhoneNumber'], '+14155550100');
      expect(requests[9].method, 'DELETE');
      expect(requests[10].url.path,
          '/2010-04-01/Accounts/AC123/Usage/Records.json');
      expect(requests[10].url.queryParameters['Category'], 'sms');
    });
  });

  group('TwilioStudio & TwilioSync', () {
    test('Studio executions and Sync documents/lists/maps', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        return http.Response(jsonEncode({'sid': 'FN1'}), 200);
      });
      locator.registerSingleton<http.Client>(mockClient,
          instanceName: 'http.client');

      final studio = TwilioStudio(accountSid: 'AC123', authToken: 'token');
      await studio.triggerExecution(
        flowSid: 'FW1',
        to: '+15559998888',
        from: '+15550000000',
        parameters: {'step': 1},
      );
      await studio.listExecutions('FW1');
      await studio.getExecution(flowSid: 'FW1', executionSid: 'FN1');
      await studio.stopExecution(flowSid: 'FW1', executionSid: 'FN1');

      final sync = TwilioSync(
        accountSid: 'AC123',
        authToken: 'token',
        serviceSid: 'IS1',
      );
      await sync.createDocument(uniqueName: 'prefs', data: {'theme': 'dark'});
      await sync.getDocument('prefs');
      await sync
          .updateDocument(documentSidOrName: 'prefs', data: {'theme': 'light'});
      await sync.deleteDocument('prefs');
      await sync.createList(uniqueName: 'tasks');
      await sync.addListItem(listSidOrName: 'tasks', data: {'title': 'hi'});
      await sync.getListItems('tasks');
      await sync.deleteList('tasks');
      await sync.createMap(uniqueName: 'cache');
      await sync.setMapItem(mapSidOrName: 'cache', key: 'k1', data: {'v': 42});
      await sync.getMapItem(mapSidOrName: 'cache', key: 'k1');
      await sync.deleteMap('cache');

      expect(requests[0].url.host, 'studio.twilio.com');
      expect(requests[0].bodyFields['Parameters'], '{"step":1}');
      expect(requests[3].bodyFields['Status'], 'ended');

      expect(requests[4].url.host, 'sync.twilio.com');
      expect(requests[4].bodyFields['Data'], '{"theme":"dark"}');
      expect(requests[7].method, 'DELETE');
      expect(requests[11].method, 'DELETE');
      expect(requests[13].bodyFields['Key'], 'k1');
      expect(requests[15].method, 'DELETE');
    });
  });
}
