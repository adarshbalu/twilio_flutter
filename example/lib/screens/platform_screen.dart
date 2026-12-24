import 'package:flutter/material.dart';

import '../state/twilio_app_state.dart';
import '../widgets/shared_widgets.dart';

/// Covers Account & Numbers, Studio Flows, Sync, TaskRouter, Monitor,
/// Serverless, and Segment HTTP Tracking.
class PlatformScreen extends StatefulWidget {
  final TwilioAppState appState;

  const PlatformScreen({super.key, required this.appState});

  @override
  State<PlatformScreen> createState() => _PlatformScreenState();
}

class _PlatformScreenState extends State<PlatformScreen> {
  // Account & Numbers
  final _subaccountNameCtrl = TextEditingController(text: 'Tenant A');
  final _countryCodeCtrl = TextEditingController(text: 'US');
  final _areaCodeCtrl = TextEditingController(text: '415');
  final _buyNumberCtrl = TextEditingController();

  // Studio
  final _flowSidCtrl = TextEditingController();
  final _flowToCtrl = TextEditingController(text: '+15559998888');
  final _execSidCtrl = TextEditingController();

  // Sync
  final _syncNameCtrl = TextEditingController(text: 'user_prefs');

  // TaskRouter
  final _wsNameCtrl = TextEditingController(text: 'Support Queue');
  final _wsSidCtrl = TextEditingController();
  final _workerNameCtrl = TextEditingController(text: 'Agent Alice');

  // Serverless
  final _slUniqueCtrl = TextEditingController(text: 'token-service');
  final _slFriendlyCtrl = TextEditingController(text: 'Token Service');
  final _slSidCtrl = TextEditingController();

  // Segment
  final _segUserIdCtrl = TextEditingController(text: 'user_1');
  final _segEventCtrl = TextEditingController(text: 'Order Completed');

  @override
  void dispose() {
    _subaccountNameCtrl.dispose();
    _countryCodeCtrl.dispose();
    _areaCodeCtrl.dispose();
    _buyNumberCtrl.dispose();
    _flowSidCtrl.dispose();
    _flowToCtrl.dispose();
    _execSidCtrl.dispose();
    _syncNameCtrl.dispose();
    _wsNameCtrl.dispose();
    _wsSidCtrl.dispose();
    _workerNameCtrl.dispose();
    _slUniqueCtrl.dispose();
    _slFriendlyCtrl.dispose();
    _slSidCtrl.dispose();
    _segUserIdCtrl.dispose();
    _segEventCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          icon: Icons.hub_outlined,
          title: 'Platform & Analytics',
          subtitle:
              'Account, Studio, Sync, TaskRouter, Monitor, Serverless & Segment',
        ),
        FeatureCard(
          title: 'Account, Phone Numbers & Usage',
          subtitle: 'Manage subaccounts, search/buy numbers & inspect usage',
          children: [
            AppTextField(
              controller: _subaccountNameCtrl,
              label: 'Subaccount Friendly Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () => widget.appState.runAction(
                    'Create Subaccount',
                    (c) => c.account.createSubaccount(
                      friendlyName: _subaccountNameCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Create Subaccount'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Subaccounts',
                    (c) => c.account.listSubaccounts(),
                  ),
                  child: const Text('List Subaccounts'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Incoming Numbers',
                    (c) => c.account.listIncomingNumbers(),
                  ),
                  child: const Text('My Numbers'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'SMS Usage Records',
                    (c) => c.account.getUsageRecords(category: 'sms'),
                  ),
                  child: const Text('Usage (SMS)'),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _countryCodeCtrl,
                    label: 'Country',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppTextField(
                    controller: _areaCodeCtrl,
                    label: 'Area Code',
                  ),
                ),
              ],
            ),
            AppTextField(
              controller: _buyNumberCtrl,
              label: 'Phone Number to Buy (optional E.164)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Search Available Numbers',
                    (c) => c.account.searchAvailableNumbers(
                      countryCode: _countryCodeCtrl.text.trim(),
                      areaCode: _areaCodeCtrl.text.trim().isEmpty
                          ? null
                          : _areaCodeCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Search Numbers'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Buy Phone Number',
                    (c) => c.account.buyPhoneNumber(
                      phoneNumber: _buyNumberCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Buy Number'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Twilio Studio Flows',
          subtitle: 'Trigger, list, inspect & stop Studio v2 flow executions',
          children: [
            AppTextField(
              controller: _flowSidCtrl,
              label: 'Flow SID (FW...)',
            ),
            AppTextField(
              controller: _flowToCtrl,
              label: 'To Number',
            ),
            AppTextField(
              controller: _execSidCtrl,
              label: 'Execution SID (FN...)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Trigger Studio Flow',
                      (c) => c.studio.triggerExecution(
                        flowSid: _flowSidCtrl.text.trim(),
                        to: _flowToCtrl.text.trim(),
                        from: c.twilioNumber,
                        parameters: const {'source': 'twilio_flutter_example'},
                      ),
                    );
                    if (res?.sid != null) {
                      _execSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Trigger Flow'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Studio Executions',
                    (c) => c.studio.listExecutions(_flowSidCtrl.text.trim()),
                  ),
                  child: const Text('List Executions'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Get Execution',
                    (c) => c.studio.getExecution(
                      flowSid: _flowSidCtrl.text.trim(),
                      executionSid: _execSidCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Get'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Stop Execution',
                    (c) => c.studio.stopExecution(
                      flowSid: _flowSidCtrl.text.trim(),
                      executionSid: _execSidCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Stop'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Twilio Sync',
          subtitle:
              'Create & inspect Documents, Lists, and Maps (uses Sync Service SID)',
          children: [
            AppTextField(
              controller: _syncNameCtrl,
              label: 'Unique Resource Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Create Sync Document',
                    (c) => c.sync().createDocument(
                      uniqueName: _syncNameCtrl.text.trim(),
                      data: const {'theme': 'dark', 'notifications': true},
                    ),
                  ),
                  child: const Text('Create Document'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Get Sync Document',
                    (c) => c.sync().getDocument(_syncNameCtrl.text.trim()),
                  ),
                  child: const Text('Get Document'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Create Sync List',
                    (c) => c.sync().createList(
                          uniqueName: '${_syncNameCtrl.text.trim()}_list',
                        ),
                  ),
                  child: const Text('Create List'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Create Sync Map',
                    (c) => c.sync().createMap(
                          uniqueName: '${_syncNameCtrl.text.trim()}_map',
                        ),
                  ),
                  child: const Text('Create Map'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'TaskRouter',
          subtitle: 'Workspaces, Tasks, Workers, Queues & Activities',
          children: [
            AppTextField(
              controller: _wsNameCtrl,
              label: 'Workspace Friendly Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Create TaskRouter Workspace',
                      (c) => c.taskRouter.createWorkspace(
                        friendlyName: _wsNameCtrl.text.trim(),
                      ),
                    );
                    if (res?.sid != null) {
                      _wsSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Create Workspace'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Workspaces',
                    (c) => c.taskRouter.listWorkspaces(),
                  ),
                  child: const Text('List Workspaces'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _wsSidCtrl,
              label: 'Workspace SID (WS...)',
            ),
            AppTextField(
              controller: _workerNameCtrl,
              label: 'Worker Friendly Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Create Task',
                    (c) => c.taskRouter.createTask(
                      workspaceSid: _wsSidCtrl.text.trim(),
                      attributes: const {'skill': 'billing'},
                      priority: 5,
                    ),
                  ),
                  child: const Text('Create Task'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Tasks',
                    (c) => c.taskRouter.listTasks(_wsSidCtrl.text.trim()),
                  ),
                  child: const Text('List Tasks'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Create Worker',
                    (c) => c.taskRouter.createWorker(
                      workspaceSid: _wsSidCtrl.text.trim(),
                      friendlyName: _workerNameCtrl.text.trim(),
                    ),
                  ),
                  child: const Text('Create Worker'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Workers',
                    (c) => c.taskRouter.listWorkers(_wsSidCtrl.text.trim()),
                  ),
                  child: const Text('List Workers'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Queues',
                    (c) => c.taskRouter.listTaskQueues(_wsSidCtrl.text.trim()),
                  ),
                  child: const Text('Queues'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Activities',
                    (c) => c.taskRouter.listActivities(_wsSidCtrl.text.trim()),
                  ),
                  child: const Text('Activities'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Monitor & Serverless',
          subtitle:
              'Inspect Monitor alerts/events & manage Serverless services',
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Monitor Alerts',
                    (c) => c.monitor.listAlerts(pageSize: '20'),
                  ),
                  child: const Text('Monitor Alerts'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Monitor Events',
                    (c) => c.monitor.listEvents(pageSize: '20'),
                  ),
                  child: const Text('Monitor Events'),
                ),
              ],
            ),
            const Divider(height: 24),
            AppTextField(
              controller: _slUniqueCtrl,
              label: 'Serverless Unique Name',
            ),
            AppTextField(
              controller: _slFriendlyCtrl,
              label: 'Serverless Friendly Name',
            ),
            AppTextField(
              controller: _slSidCtrl,
              label: 'Serverless Service SID (ZS...)',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    final res = await widget.appState.runAction(
                      'Create Serverless Service',
                      (c) => c.serverless.createService(
                        uniqueName: _slUniqueCtrl.text.trim(),
                        friendlyName: _slFriendlyCtrl.text.trim(),
                      ),
                    );
                    if (res?.sid != null) {
                      _slSidCtrl.text = res!.sid!;
                    }
                  },
                  child: const Text('Create Service'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Serverless Services',
                    (c) => c.serverless.listServices(),
                  ),
                  child: const Text('List Services'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Create Prod Environment',
                    (c) => c.serverless.createEnvironment(
                      serviceSid: _slSidCtrl.text.trim(),
                      uniqueName: 'prod',
                    ),
                  ),
                  child: const Text('Create Env'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'List Serverless Functions',
                    (c) => c.serverless.listFunctions(_slSidCtrl.text.trim()),
                  ),
                  child: const Text('List Functions'),
                ),
              ],
            ),
          ],
        ),
        FeatureCard(
          title: 'Twilio Segment Tracking',
          subtitle:
              'Identify, track, screen, page, group, alias & batch events',
          children: [
            AppTextField(
              controller: _segUserIdCtrl,
              label: 'User ID',
            ),
            AppTextField(
              controller: _segEventCtrl,
              label: 'Event Name',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () => widget.appState.runAction(
                    'Segment Identify',
                    (c) => c.segment().identify(
                      userId: _segUserIdCtrl.text.trim(),
                      traits: const {'plan': 'pro'},
                    ),
                  ),
                  child: const Text('Identify'),
                ),
                FilledButton(
                  onPressed: () => widget.appState.runAction(
                    'Segment Track',
                    (c) => c.segment().track(
                      userId: _segUserIdCtrl.text.trim(),
                      event: _segEventCtrl.text.trim(),
                      properties: const {'revenue': 49.0, 'currency': 'USD'},
                    ),
                  ),
                  child: const Text('Track'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Segment Screen',
                    (c) => c.segment().screen(
                          userId: _segUserIdCtrl.text.trim(),
                          name: 'PlatformScreen',
                        ),
                  ),
                  child: const Text('Screen'),
                ),
                OutlinedButton(
                  onPressed: () => widget.appState.runAction(
                    'Segment Batch',
                    (c) => c.segment().batch([
                      {
                        'type': 'track',
                        'userId': _segUserIdCtrl.text.trim(),
                        'event': 'App Opened',
                      },
                    ]),
                  ),
                  child: const Text('Batch'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
