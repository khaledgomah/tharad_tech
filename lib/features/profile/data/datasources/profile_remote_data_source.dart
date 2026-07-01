import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/update_profile_request_model.dart';
import '../models/user_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserProfileModel> getProfile(String token);

  Future<UserProfileModel> updateProfile(
    UpdateProfileRequestModel request,
    String token,
  );
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UserProfileModel> getProfile(String token) async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.get(
        ApiEndpoints.getProfile,
        token: token,
      );

      final Map<String, dynamic> body = _validateResponse(response.data);
      return UserProfileModel.fromJson(body['data'] as Map<String, dynamic>);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<UserProfileModel> updateProfile(
    UpdateProfileRequestModel request,
    String token,
  ) async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.post(
        ApiEndpoints.updateProfile,
        data: await request.toFormData(),
        token: token,
      );

      final Map<String, dynamic> body = _validateResponse(response.data);
      return UserProfileModel.fromJson(body['data'] as Map<String, dynamic>);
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
