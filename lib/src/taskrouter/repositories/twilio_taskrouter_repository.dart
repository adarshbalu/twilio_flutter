import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioTaskRouterRepository extends NetworkRepository {
  Future<TwilioResponse> createWorkspace({
    required Map<String, String> headers,
    required String friendlyName,
    String? eventCallbackUrl,
  });

  Future<TwilioResponse> listWorkspaces({
    required Map<String, String> headers,
    String? pageSize,
  });

  Future<TwilioResponse> getWorkspace({
    required Map<String, String> headers,
    required String workspaceSid,
  });

  Future<TwilioResponse> deleteWorkspace({
    required Map<String, String> headers,
    required String workspaceSid,
  });

  Future<TwilioResponse> createTask({
    required Map<String, String> headers,
    required String workspaceSid,
    Map<String, dynamic>? attributes,
    String? workflowSid,
    String? taskChannel,
    int? timeout,
    int? priority,
  });

  Future<TwilioResponse> listTasks({
    required Map<String, String> headers,
    required String workspaceSid,
    String? assignmentStatus,
    String? pageSize,
  });

  Future<TwilioResponse> getTask({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
  });

  Future<TwilioResponse> updateTask({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
    String? assignmentStatus,
    String? reason,
    int? priority,
    Map<String, dynamic>? attributes,
  });

  Future<TwilioResponse> deleteTask({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
  });

  Future<TwilioResponse> createWorker({
    required Map<String, String> headers,
    required String workspaceSid,
    required String friendlyName,
    Map<String, dynamic>? attributes,
    String? activitySid,
  });

  Future<TwilioResponse> listWorkers({
    required Map<String, String> headers,
    required String workspaceSid,
    String? available,
    String? activityName,
    String? pageSize,
  });

  Future<TwilioResponse> getWorker({
    required Map<String, String> headers,
    required String workspaceSid,
    required String workerSid,
  });

  Future<TwilioResponse> updateWorker({
    required Map<String, String> headers,
    required String workspaceSid,
    required String workerSid,
    String? activitySid,
    Map<String, dynamic>? attributes,
    String? friendlyName,
  });

  Future<TwilioResponse> deleteWorker({
    required Map<String, String> headers,
    required String workspaceSid,
    required String workerSid,
  });

  Future<TwilioResponse> listTaskQueues({
    required Map<String, String> headers,
    required String workspaceSid,
    String? pageSize,
  });

  Future<TwilioResponse> listActivities({
    required Map<String, String> headers,
    required String workspaceSid,
    String? pageSize,
  });

  Future<TwilioResponse> listReservations({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
    String? reservationStatus,
    String? pageSize,
  });

  Future<TwilioResponse> updateReservation({
    required Map<String, String> headers,
    required String workspaceSid,
    required String taskSid,
    required String reservationSid,
    required String reservationStatus,
    String? instruction,
  });
}
