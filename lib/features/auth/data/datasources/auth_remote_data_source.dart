import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/auth_session_model.dart';
import '../models/login_request_model.dart';
import '../models/otp_verification_request_model.dart';
import '../models/register_request_model.dart';
import '../models/registration_result_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionModel> login(LoginRequestModel request);

  Future<RegistrationResultModel> register(RegisterRequestModel request);

  Future<void> verifyOtp(OtpVerificationRequestModel request);

  Future<void> logout(String token);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthSessionModel> login(LoginRequestModel request) async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.post(
        ApiEndpoints.login,
        data: FormData.fromMap(request.toFormDataMap()),
      );

      final Map<String, dynamic> body = _validateResponse(response.data);
      return AuthSessionModel.fromJson(body['data'] as Map<String, dynamic>);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<void> logout(String token) async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.delete(
        ApiEndpoints.logout,
        token: token,
      );

      _validateResponse(response.data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<RegistrationResultModel> register(RegisterRequestModel request) async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.post(
        ApiEndpoints.register,
        data: await request.toFormData(),
      );

      final Map<String, dynamic> body = _validateResponse(response.data);
      return RegistrationResultModel.fromJson(
        body['data'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<void> verifyOtp(OtpVerificationRequestModel request) async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.get(
        ApiEndpoints.verifyOtp,
        queryParameters: request.toQueryParameters(),
      );

      _validateResponse(response.data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  Map<String, dynamic> _validateResponse(Map<String, dynamic>? response) {
    if (response == null) {
      throw const ApiException(message: 'Empty response from server.');
    }

    final String status = response['status'] as String? ?? 'fail';
    if (status.toLowerCase() != 'success') {
      throw ApiException(
        message: response['message'] as String? ?? 'Request failed.',
      );
    }

    return response;
  }

  ApiException _mapDioException(DioException error) {
    final Map<String, dynamic>? responseBody =
        error.response?.data as Map<String, dynamic>?;

    return ApiException(
      message:
          responseBody?['message'] as String? ??
          error.message ??
          'Network request failed.',
      statusCode: error.response?.statusCode,
    );
  }
}
