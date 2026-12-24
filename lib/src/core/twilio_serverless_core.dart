import 'package:twilio_flutter/src/serverless/repositories/twilio_serverless_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/services/service_locator.dart';
import 'package:twilio_flutter/src/shared/utils/http_call_guard.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

/// Client for Twilio Serverless v1 (`https://serverless.twilio.com/v1`).
class TwilioServerless {
  late final Map<String, String> _headers;
  late final TwilioServerlessRepository _repo;

  /// Creates a [TwilioServerless] client with [accountSid] and [authToken].
  TwilioServerless({required String accountSid, required String authToken}) {
    registerServices();
    _headers = RequestUtils.generateHeaderWithBase64(
        RequestUtils.generateAuthString(accountSid, authToken));
    _repo = locator.get<TwilioServerlessRepository>(
        instanceName: "TwilioServerlessRepositoryImpl");
  }

  /// Creates a Serverless Service.
  Future<TwilioResponse> createService({
    required String uniqueName,
    required String friendlyName,
    bool? includeCredentials,
  }) =>
      guardHttpCall(
        () => _repo.createService(
          headers: _headers,
          uniqueName: uniqueName,
          friendlyName: friendlyName,
          includeCredentials: includeCredentials,
        ),
        'Failed to create Serverless service',
      );

  /// Lists Serverless Services.
  Future<TwilioResponse> listServices({String? pageSize}) => guardHttpCall(
        () => _repo.listServices(headers: _headers, pageSize: pageSize),
        'Failed to list Serverless services',
      );

  /// Fetches a Serverless Service by [serviceSid].
  Future<TwilioResponse> getService(String serviceSid) => guardHttpCall(
        () => _repo.getService(headers: _headers, serviceSid: serviceSid),
        'Failed to fetch Serverless service',
      );

  /// Deletes a Serverless Service by [serviceSid].
  Future<TwilioResponse> deleteService(String serviceSid) => guardHttpCall(
        () => _repo.deleteService(headers: _headers, serviceSid: serviceSid),
        'Failed to delete Serverless service',
      );

  /// Creates an Environment inside [serviceSid].
  Future<TwilioResponse> createEnvironment({
    required String serviceSid,
    required String uniqueName,
    String? domainSuffix,
  }) =>
      guardHttpCall(
        () => _repo.createEnvironment(
          headers: _headers,
          serviceSid: serviceSid,
          uniqueName: uniqueName,
          domainSuffix: domainSuffix,
        ),
        'Failed to create Serverless environment',
      );

  /// Lists Environments inside [serviceSid].
  Future<TwilioResponse> listEnvironments(String serviceSid,
          {String? pageSize}) =>
      guardHttpCall(
        () => _repo.listEnvironments(
            headers: _headers, serviceSid: serviceSid, pageSize: pageSize),
        'Failed to list Serverless environments',
      );

  /// Deletes an Environment by [environmentSid].
  Future<TwilioResponse> deleteEnvironment({
    required String serviceSid,
    required String environmentSid,
  }) =>
      guardHttpCall(
        () => _repo.deleteEnvironment(
          headers: _headers,
          serviceSid: serviceSid,
          environmentSid: environmentSid,
        ),
        'Failed to delete Serverless environment',
      );

  /// Lists Functions inside [serviceSid].
  Future<TwilioResponse> listFunctions(String serviceSid, {String? pageSize}) =>
      guardHttpCall(
        () => _repo.listFunctions(
            headers: _headers, serviceSid: serviceSid, pageSize: pageSize),
        'Failed to list Serverless functions',
      );

  /// Fetches a Function by [functionSid].
  Future<TwilioResponse> getFunction({
    required String serviceSid,
    required String functionSid,
  }) =>
      guardHttpCall(
        () => _repo.getFunction(
            headers: _headers,
            serviceSid: serviceSid,
            functionSid: functionSid),
        'Failed to fetch Serverless function',
      );

  /// Deletes a Function by [functionSid].
  Future<TwilioResponse> deleteFunction({
    required String serviceSid,
    required String functionSid,
  }) =>
      guardHttpCall(
        () => _repo.deleteFunction(
            headers: _headers,
            serviceSid: serviceSid,
            functionSid: functionSid),
        'Failed to delete Serverless function',
      );

  /// Creates an environment Variable.
  Future<TwilioResponse> createVariable({
    required String serviceSid,
    required String environmentSid,
    required String key,
    required String value,
  }) =>
      guardHttpCall(
        () => _repo.createVariable(
          headers: _headers,
          serviceSid: serviceSid,
          environmentSid: environmentSid,
          key: key,
          value: value,
        ),
        'Failed to create Serverless variable',
      );

  /// Lists environment Variables.
  Future<TwilioResponse> listVariables({
    required String serviceSid,
    required String environmentSid,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listVariables(
          headers: _headers,
          serviceSid: serviceSid,
          environmentSid: environmentSid,
          pageSize: pageSize,
        ),
        'Failed to list Serverless variables',
      );

  /// Updates an environment Variable.
  Future<TwilioResponse> updateVariable({
    required String serviceSid,
    required String environmentSid,
    required String variableSid,
    String? key,
    String? value,
  }) =>
      guardHttpCall(
        () => _repo.updateVariable(
          headers: _headers,
          serviceSid: serviceSid,
          environmentSid: environmentSid,
          variableSid: variableSid,
          key: key,
          value: value,
        ),
        'Failed to update Serverless variable',
      );

  /// Deletes an environment Variable.
  Future<TwilioResponse> deleteVariable({
    required String serviceSid,
    required String environmentSid,
    required String variableSid,
  }) =>
      guardHttpCall(
        () => _repo.deleteVariable(
          headers: _headers,
          serviceSid: serviceSid,
          environmentSid: environmentSid,
          variableSid: variableSid,
        ),
        'Failed to delete Serverless variable',
      );

  /// Creates a Build for [serviceSid].
  Future<TwilioResponse> createBuild({
    required String serviceSid,
    List<String>? functionVersions,
    List<String>? assetVersions,
    String? dependencies,
  }) =>
      guardHttpCall(
        () => _repo.createBuild(
          headers: _headers,
          serviceSid: serviceSid,
          functionVersions: functionVersions,
          assetVersions: assetVersions,
          dependencies: dependencies,
        ),
        'Failed to create Serverless build',
      );

  /// Fetches a Build by [buildSid].
  Future<TwilioResponse> getBuild({
    required String serviceSid,
    required String buildSid,
  }) =>
      guardHttpCall(
        () => _repo.getBuild(
            headers: _headers, serviceSid: serviceSid, buildSid: buildSid),
        'Failed to fetch Serverless build',
      );

  /// Deploys [buildSid] to [environmentSid].
  Future<TwilioResponse> createDeployment({
    required String serviceSid,
    required String environmentSid,
    required String buildSid,
  }) =>
      guardHttpCall(
        () => _repo.createDeployment(
          headers: _headers,
          serviceSid: serviceSid,
          environmentSid: environmentSid,
          buildSid: buildSid,
        ),
        'Failed to create Serverless deployment',
      );

  /// Lists Deployments for [environmentSid].
  Future<TwilioResponse> listDeployments({
    required String serviceSid,
    required String environmentSid,
    String? pageSize,
  }) =>
      guardHttpCall(
        () => _repo.listDeployments(
          headers: _headers,
          serviceSid: serviceSid,
          environmentSid: environmentSid,
          pageSize: pageSize,
        ),
        'Failed to list Serverless deployments',
      );
}
