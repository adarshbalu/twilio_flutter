import 'dart:convert';

import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/taskrouter/repositories/twilio_taskrouter_repository.dart';

class TwilioTaskRouterRepositoryImpl extends TwilioTaskRouterRepository {
  @override
  Future<TwilioResponse> createWorkspace({
    required Map<String, String> headers,
    required String friendlyName,
    String? eventCallbackUrl,
  }) {
    final body = <String, String>{'FriendlyName': friendlyName};
    if (eventCallbackUrl != null && eventCallbackUrl.isNotEmpty) {
      body['EventCallbackUrl'] = eventCallbackUrl;
    }
    return sendRequest(
      url: RequestUtils.generateTaskRouterWorkspacesUrl(),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> listWorkspaces({
    required Map<String, String> headers,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateTaskRouterWorkspacesUrl(pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getWorkspace({
    required Map<String, String> headers,
    required String workspaceSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificTaskRouterWorkspaceUrl(workspaceSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> deleteWorkspace({
    required Map<String, String> headers,
    required String workspaceSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificTaskRouterWorkspaceUrl(workspaceSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> createTask({
    required Map<String, String> headers,
    required String workspaceSid,
    Map<String, dynamic>? attributes,
    String? workflowSid,
    String? taskChannel,
    int? timeout,
    int? priority,
  }) {
    final body = <String, String>{};
    if (attributes != null && attributes.isNotEmpty) {
      body['Attributes'] = jsonEncode(attributes);
    }
    if (workflowSid != null && workflowSid.isNotEmpty) {
      body['WorkflowSid'] = workflowSid;
    }
    if (taskChannel != null && taskChannel.isNotEmpty) {
      body['TaskChannel'] = taskChannel;
    }
    if (timeout != null) body['Timeout'] = timeout.toString();
    if (priority != null) body['Priority'] = priority.toString();
    return sendRequest(
      url: RequestUtils.generateTaskRouterTasksUrl(workspaceSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> listTasks({
    required Map<String, String> headers,
    required String workspaceSid,
    String? assignmentStatus,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateTaskRouterTasksUrl(
          workspaceSid,
          assignmentStatus: assignmentStatus,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getTask({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificTaskRouterTaskUrl(
            workspaceSid, taskSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> updateTask({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
    String? assignmentStatus,
    String? reason,
    int? priority,
    Map<String, dynamic>? attributes,
  }) {
    final body = <String, String>{};
    if (assignmentStatus != null && assignmentStatus.isNotEmpty) {
      body['AssignmentStatus'] = assignmentStatus;
    }
    if (reason != null && reason.isNotEmpty) body['Reason'] = reason;
    if (priority != null) body['Priority'] = priority.toString();
    if (attributes != null && attributes.isNotEmpty) {
      body['Attributes'] = jsonEncode(attributes);
    }
    return sendRequest(
      url:
          RequestUtils.generateSpecificTaskRouterTaskUrl(workspaceSid, taskSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> deleteTask({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificTaskRouterTaskUrl(
            workspaceSid, taskSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> createWorker({
    required Map<String, String> headers,
    required String workspaceSid,
    required String friendlyName,
    Map<String, dynamic>? attributes,
    String? activitySid,
  }) {
    final body = <String, String>{'FriendlyName': friendlyName};
    if (attributes != null && attributes.isNotEmpty) {
      body['Attributes'] = jsonEncode(attributes);
    }
    if (activitySid != null && activitySid.isNotEmpty) {
      body['ActivitySid'] = activitySid;
    }
    return sendRequest(
      url: RequestUtils.generateTaskRouterWorkersUrl(workspaceSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> listWorkers({
    required Map<String, String> headers,
    required String workspaceSid,
    String? available,
    String? activityName,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateTaskRouterWorkersUrl(
          workspaceSid,
          available: available,
          activityName: activityName,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getWorker({
    required Map<String, String> headers,
    required String workspaceSid,
    required String workerSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificTaskRouterWorkerUrl(
            workspaceSid, workerSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> updateWorker({
    required Map<String, String> headers,
    required String workspaceSid,
    required String workerSid,
    String? activitySid,
    Map<String, dynamic>? attributes,
    String? friendlyName,
  }) {
    final body = <String, String>{};
    if (activitySid != null && activitySid.isNotEmpty) {
      body['ActivitySid'] = activitySid;
    }
    if (attributes != null && attributes.isNotEmpty) {
      body['Attributes'] = jsonEncode(attributes);
    }
    if (friendlyName != null && friendlyName.isNotEmpty) {
      body['FriendlyName'] = friendlyName;
    }
    return sendRequest(
      url: RequestUtils.generateSpecificTaskRouterWorkerUrl(
          workspaceSid, workerSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> deleteWorker({
    required Map<String, String> headers,
    required String workspaceSid,
    required String workerSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificTaskRouterWorkerUrl(
            workspaceSid, workerSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> listTaskQueues({
    required Map<String, String> headers,
    required String workspaceSid,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateTaskRouterQueuesUrl(workspaceSid,
            pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> listActivities({
    required Map<String, String> headers,
    required String workspaceSid,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateTaskRouterActivitiesUrl(workspaceSid,
            pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> listReservations({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
    String? reservationStatus,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateTaskRouterReservationsUrl(
          workspaceSid,
          taskSid,
          reservationStatus: reservationStatus,
          pageSize: pageSize,
        ),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> updateReservation({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
    required String reservationSid,
    required String reservationStatus,
    String? instruction,
  }) {
    final body = <String, String>{'ReservationStatus': reservationStatus};
    if (instruction != null && instruction.isNotEmpty) {
      body['Instruction'] = instruction;
    }
    return sendRequest(
      url: RequestUtils.generateSpecificTaskRouterReservationUrl(
          workspaceSid, taskSid, reservationSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }
}
