import 'package:twilio_flutter/src/serverless/repositories/twilio_serverless_repository.dart';
import 'package:twilio_flutter/src/shared/dto/twilio_response.dart';
import 'package:twilio_flutter/src/shared/enums/request_type.dart';
import 'package:twilio_flutter/src/shared/utils/request_utils.dart';

class TwilioServerlessRepositoryImpl extends TwilioServerlessRepository {
  @override
  Future<TwilioResponse> createService({
    required Map<String, String> headers,
    required String uniqueName,
    required String friendlyName,
    bool? includeCredentials,
  }) {
    final body = <String, String>{
      'UniqueName': uniqueName,
      'FriendlyName': friendlyName,
    };
    if (includeCredentials != null) {
      body['IncludeCredentials'] = includeCredentials.toString();
    }
    return sendRequest(
      url: RequestUtils.generateServerlessServicesUrl(),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> listServices({
    required Map<String, String> headers,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateServerlessServicesUrl(pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getService({
    required Map<String, String> headers,
    required String serviceSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificServerlessServiceUrl(serviceSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> deleteService({
    required Map<String, String> headers,
    required String serviceSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificServerlessServiceUrl(serviceSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> createEnvironment({
    required Map<String, String> headers,
    required String serviceSid,
    required String uniqueName,
    String? domainSuffix,
  }) {
    final body = <String, String>{'UniqueName': uniqueName};
    if (domainSuffix != null && domainSuffix.isNotEmpty) {
      body['DomainSuffix'] = domainSuffix;
    }
    return sendRequest(
      url: RequestUtils.generateServerlessEnvironmentsUrl(serviceSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> listEnvironments({
    required Map<String, String> headers,
    required String serviceSid,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateServerlessEnvironmentsUrl(serviceSid,
            pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> deleteEnvironment({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificServerlessEnvironmentUrl(
            serviceSid, environmentSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> listFunctions({
    required Map<String, String> headers,
    required String serviceSid,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateServerlessFunctionsUrl(serviceSid,
            pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> getFunction({
    required Map<String, String> headers,
    required String serviceSid,
    required String functionSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificServerlessFunctionUrl(
            serviceSid, functionSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> deleteFunction({
    required Map<String, String> headers,
    required String serviceSid,
    required String functionSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificServerlessFunctionUrl(
            serviceSid, functionSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> createVariable({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    required String key,
    required String value,
  }) =>
      sendRequest(
        url: RequestUtils.generateServerlessVariablesUrl(
            serviceSid, environmentSid),
        headers: headers,
        body: {'Key': key, 'Value': value},
        requestType: RequestType.POST,
      );

  @override
  Future<TwilioResponse> listVariables({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateServerlessVariablesUrl(
            serviceSid, environmentSid,
            pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> updateVariable({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    required String variableSid,
    String? key,
    String? value,
  }) {
    final body = <String, String>{};
    if (key != null && key.isNotEmpty) body['Key'] = key;
    if (value != null && value.isNotEmpty) body['Value'] = value;
    return sendRequest(
      url: RequestUtils.generateSpecificServerlessVariableUrl(
          serviceSid, environmentSid, variableSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> deleteVariable({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    required String variableSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificServerlessVariableUrl(
            serviceSid, environmentSid, variableSid),
        headers: headers,
        requestType: RequestType.DELETE,
      );

  @override
  Future<TwilioResponse> createBuild({
    required Map<String, String> headers,
    required String serviceSid,
    List<String>? functionVersions,
    List<String>? assetVersions,
    String? dependencies,
  }) {
    final body = <String, String>{};
    if (functionVersions != null && functionVersions.isNotEmpty) {
      body['FunctionVersions'] = functionVersions.join(',');
    }
    if (assetVersions != null && assetVersions.isNotEmpty) {
      body['AssetVersions'] = assetVersions.join(',');
    }
    if (dependencies != null && dependencies.isNotEmpty) {
      body['Dependencies'] = dependencies;
    }
    return sendRequest(
      url: RequestUtils.generateServerlessBuildsUrl(serviceSid),
      headers: headers,
      body: body,
      requestType: RequestType.POST,
    );
  }

  @override
  Future<TwilioResponse> getBuild({
    required Map<String, String> headers,
    required String serviceSid,
    required String buildSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateSpecificServerlessBuildUrl(
            serviceSid, buildSid),
        headers: headers,
        requestType: RequestType.GET,
      );

  @override
  Future<TwilioResponse> createDeployment({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    required String buildSid,
  }) =>
      sendRequest(
        url: RequestUtils.generateServerlessDeploymentsUrl(
            serviceSid, environmentSid),
        headers: headers,
        body: {'BuildSid': buildSid},
        requestType: RequestType.POST,
      );

  @override
  Future<TwilioResponse> listDeployments({
    required Map<String, String> headers,
    required String serviceSid,
    required String environmentSid,
    String? pageSize,
  }) =>
      sendRequest(
        url: RequestUtils.generateServerlessDeploymentsUrl(
            serviceSid, environmentSid,
            pageSize: pageSize),
        headers: headers,
        requestType: RequestType.GET,
      );
}
