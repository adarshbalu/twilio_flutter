# Account, Studio, Sync, TaskRouter, Monitor & Serverless

## Account, Numbers & Usage (`TwilioAccount`)

```dart
final account = twilio.account;

await account.createSubaccount('Tenant A');
await account.searchAvailableNumbers(countryCode: 'US', areaCode: '415');
await account.buyPhoneNumber(phoneNumber: '+14155551234');
await account.getUsageRecords(category: 'sms');
```

## Studio Flows (`TwilioStudio`)

```dart
final exec = await twilio.studio.triggerExecution(
  flowSid: 'FW...',
  to: '+15559998888',
  from: '+15550000000',
  parameters: {'name': 'Alice'},
);
await twilio.studio.getExecution(flowSid: 'FW...', executionSid: exec.sid!);
await twilio.studio.stopExecution(flowSid: 'FW...', executionSid: exec.sid!);
```

## Sync (`TwilioSync`)

```dart
final sync = twilio.sync('IS...');
await sync.createDocument(uniqueName: 'prefs', data: {'theme': 'dark'});
await sync.createList(uniqueName: 'events');
await sync.createMap(uniqueName: 'session');
```

## TaskRouter (`TwilioTaskRouter`)

```dart
final tr = twilio.taskRouter;
final ws = await tr.createWorkspace(friendlyName: 'Support Queue');
await tr.createTask(
  workspaceSid: ws.sid!,
  attributes: {'skill': 'billing'},
  priority: 5,
);
await tr.listWorkers(ws.sid!, available: 'true');
```

## Monitor (`TwilioMonitor`)

```dart
await twilio.monitor.listAlerts(logLevel: 'error', pageSize: '20');
await twilio.monitor.listEvents(eventType: 'account.updated');
```

## Serverless (`TwilioServerless`)

```dart
final sl = twilio.serverless;
final svc = await sl.createService(
  uniqueName: 'token-service',
  friendlyName: 'Token Service',
);
await sl.createEnvironment(serviceSid: svc.sid!, uniqueName: 'prod');
await sl.listFunctions(svc.sid!);
```
