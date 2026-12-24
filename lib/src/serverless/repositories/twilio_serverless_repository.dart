import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/network_repository.dart';

abstract class TwilioServerlessRepository extends NetworkRepository {
  Future<TwilioResponse> createService({
    required Map<String, String> headers,
    required String uniqueName,
    required String friendlyName,
    bool? includeCredentials,
  });

  Future<TwilioResponse> listServices({
    required Map<String, String> headers,
    String? pageSize,
  });

  Future<TwilioResponse> getService({
    required Map<String, String> headers,
    required String serviceSid,
  });

  Future<TwilioResponse> deleteService({
    required Map<String, String> headers,
    required String serviceSid,
  });

  Future<TwilioResponse> createEnvironment({
    required Map<String, String> headers,
    required String serviceSid,
    required String uniqueName,
    String? domainSuffix,
  });

  Future<TwilioResponse> listEnvironments({
    required Map<String, String> headers,
    required String serviceSid,
    String? pageSize,
  });

  Future<TwilioResponse> deleteEnvironment({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
  });

  Future<TwilioResponse> listFunctions({
    required Map<String, String> headers,
    required String serviceSid,
    String? pageSize,
  });

  Future<TwilioResponse> getFunction({
    required Map<String, String> headers,
    required String serviceSid,
    required String functionSid,
  });

  Future<TwilioResponse> deleteFunction({
    required Map<String, String> headers,
    required String serviceSid,
    required String functionSid,
  });

  Future<TwilioResponse> createVariable({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    required String key,
    required String value,
  });

  Future<TwilioResponse> listVariables({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    String? pageSize,
  });

  Future<TwilioResponse> updateVariable({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    required String variableSid,
    String? key,
    String? value,
  });

  Future<TwilioResponse> deleteVariable({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    required String variableSid,
  });

  Future<TwilioResponse> createBuild({
    required Map<String, String> headers,
    required String serviceSid,
    List<String>? functionVersions,
    List<String>? assetVersions,
    String? dependencies,
  });

  Future<TwilioResponse> getBuild({
    required Map<String, String> headers,
    required String serviceSid,
    required String buildSid,
  });

  Future<TwilioResponse> createDeployment({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    required String buildSid,
  });

  Future<TwilioResponse> listDeployments({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    String? pageSize,
  });
}
