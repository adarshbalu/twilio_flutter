import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/http_call_guard.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';
import 'package:twilio_flutter/src/taskrouter/repositories/twilio_taskrouter_repository.dart';

/// Client for Twilio TaskRouter v1 (`https://taskrouter.twilio.com/v1`).
class TwilioTaskRouter {
  late final Map<String, String> _headers;
  late final TwilioTaskRouterRepository _repo;

  /// Creates a [TwilioTaskRouter] client with [accountSid] and [authToken].
  TwilioTaskRouter({required String accountSid, required String authToken}) {
    registerServices();
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _repo = locator.get<TwilioTaskRouterRepository>(
        instanceName: "TwilioTaskRouterRepositoryImpl");
  }

  /// Creates a TaskRouter Workspace.
  Future<TwilioResponse> createWorkspace({
    required String friendlyName,
    String? eventCallbackUrl,
  }) =>
      guardHttpCall(
        () => _repo.createWorkspace(
          headers: _headers,
          friendlyName: friendlyName,
          eventCallbackUrl: eventCallbackUrl,
        ),
        'Failed to create TaskRouter workspace',
      );

  /// Lists TaskRouter Workspaces.
  Future<TwilioResponse> listWorkspaces({String? pageSize}) => guardHttpCall(
        () => _repo.listWorkspaces(headers: _headers, pageSize: pageSize),
        'Failed to list TaskRouter workspaces',
      );

  /// Fetches a TaskRouter Workspace by [workspaceSid].
  Future<TwilioResponse> getWorkspace(String workspaceSid) => guardHttpCall(
        () => _repo.getWorkspace(headers: _headers, workspaceSid: workspaceSid),
        'Failed to fetch TaskRouter workspace',
      );

  /// Deletes a TaskRouter Workspace by [workspaceSid].
  Future<TwilioResponse> deleteWorkspace(String workspaceSid) => guardHttpCall(
        () => _repo.deleteWorkspace(
            headers: _headers, workspaceSid: workspaceSid),
        'Failed to delete TaskRouter workspace',
      );

  /// Creates a Task in [workspaceSid].
  Future<TwilioResponse> createTask({
    required String workspaceSid,
    Map<String, dynamic>? attributes,
    String? workflowSid,
    String? taskChannel,
    int? timeout,
    int? priority,
  }) =>
      guardHttpCall(
        () => _repo.createTask(
          headers: _headers,
          workspaceSid: workspaceSid,
          attributes: attributes,
          workflowSid: workflowSid,
          taskChannel: taskChannel,
          timeout: timeout,
          priority: priority,
        ),
        'Failed to create TaskRouter task',
      );

  /// Lists Tasks in [workspaceSid].
  Future<TwilioResponse> listTasks(
    String workspaceSid, {
    String? assignmentStatus,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listTasks(
          headers: _headers,
          workspaceSid: workspaceSid,
          assignmentStatus: assignmentStatus,
          pageSize: pageSize,
        ),
        'Failed to list TaskRouter tasks',
      );

  /// Fetches a Task by [taskSid].
  Future<TwilioResponse> getTask({
    required String workspaceSid,
    required String taskSid,
  }) =>
      guardHttpCall(
        () => _repo.getTask(
            headers: _headers, workspaceSid: workspaceSid, taskSid: taskSid),
        'Failed to fetch TaskRouter task',
      );

  /// Updates a Task by [taskSid].
  Future<TwilioResponse> updateTask({
    required String workspaceSid,
    required String taskSid,
    String? assignmentStatus,
    String? reason,
    int? priority,
    Map<String, dynamic>? attributes,
  }) =>
      guardHttpCall(
        () => _repo.updateTask(
          headers: _headers,
          workspaceSid: workspaceSid,
          taskSid: taskSid,
          assignmentStatus: assignmentStatus,
          reason: reason,
          priority: priority,
          attributes: attributes,
        ),
        'Failed to update TaskRouter task',
      );

  /// Deletes a Task by [taskSid].
  Future<TwilioResponse> deleteTask({
    required String workspaceSid,
    required String taskSid,
  }) =>
      guardHttpCall(
        () => _repo.deleteTask(
            headers: _headers, workspaceSid: workspaceSid, taskSid: taskSid),
        'Failed to delete TaskRouter task',
      );

  /// Creates a Worker in [workspaceSid].
  Future<TwilioResponse> createWorker({
    required String workspaceSid,
    required String friendlyName,
    Map<String, dynamic>? attributes,
    String? activitySid,
  }) =>
      guardHttpCall(
        () => _repo.createWorker(
          headers: _headers,
          workspaceSid: workspaceSid,
          friendlyName: friendlyName,
          attributes: attributes,
          activitySid: activitySid,
        ),
        'Failed to create TaskRouter worker',
      );

  /// Lists Workers in [workspaceSid].
  Future<TwilioResponse> listWorkers(
    String workspaceSid, {
    String? available,
    String? activityName,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listWorkers(
          headers: _headers,
          workspaceSid: workspaceSid,
          available: available,
          activityName: activityName,
          pageSize: pageSize,
        ),
        'Failed to list TaskRouter workers',
      );

  /// Fetches a Worker by [workerSid].
  Future<TwilioResponse> getWorker({
    required String workspaceSid,
    required String workerSid,
  }) =>
      guardHttpCall(
        () => _repo.getWorker(
            headers: _headers,
            workspaceSid: workspaceSid,
            workerSid: workerSid),
        'Failed to fetch TaskRouter worker',
      );

  /// Updates a Worker by [workerSid].
  Future<TwilioResponse> updateWorker({
    required String workspaceSid,
    required String workerSid,
    String? activitySid,
    Map<String, dynamic>? attributes,
    String? friendlyName,
  }) =>
      guardHttpCall(
        () => _repo.updateWorker(
          headers: _headers,
          workspaceSid: workspaceSid,
          workerSid: workerSid,
          activitySid: activitySid,
          attributes: attributes,
          friendlyName: friendlyName,
        ),
        'Failed to update TaskRouter worker',
      );

  /// Deletes a Worker by [workerSid].
  Future<TwilioResponse> deleteWorker({
    required String workspaceSid,
    required String workerSid,
  }) =>
      guardHttpCall(
        () => _repo.deleteWorker(
            headers: _headers,
            workspaceSid: workspaceSid,
            workerSid: workerSid),
        'Failed to delete TaskRouter worker',
      );

  /// Lists TaskQueues in [workspaceSid].
  Future<TwilioResponse> listTaskQueues(String workspaceSid,
          {String? pageSize}) =>
      guardHttpCall(
        () => _repo.listTaskQueues(
            headers: _headers, workspaceSid: workspaceSid, pageSize: pageSize),
        'Failed to list TaskRouter task queues',
      );

  /// Lists Activities in [workspaceSid].
  Future<TwilioResponse> listActivities(String workspaceSid,
          {String? pageSize}) =>
      guardHttpCall(
        () => _repo.listActivities(
            headers: _headers, workspaceSid: workspaceSid, pageSize: pageSize),
        'Failed to list TaskRouter activities',
      );

  /// Lists Reservations for [taskSid].
  Future<TwilioResponse> listReservations({
    required String workspaceSid,
    required String taskSid,
    String? reservationStatus,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listReservations(
          headers: _headers,
          workspaceSid: workspaceSid,
          taskSid: taskSid,
          reservationStatus: reservationStatus,
          pageSize: pageSize,
        ),
        'Failed to list TaskRouter reservations',
      );

  /// Updates a Reservation (e.g. accept, reject, dequeue).
  Future<TwilioResponse> updateReservation({
    required String workspaceSid,
    required String taskSid,
    required String reservationSid,
    required String reservationStatus,
    String? instruction,
  }) =>
      guardHttpCall(
        () => _repo.updateReservation(
          headers: _headers,
          workspaceSid: workspaceSid,
          taskSid: taskSid,
          reservationSid: reservationSid,
          reservationStatus: reservationStatus,
          instruction: instruction,
        ),
        'Failed to update TaskRouter reservation',
      );
}
