import '../../../../core/errors/api_exception.dart';
import '../../../auth/data/datasources/auth_local_data_source.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';
import '../models/update_profile_request_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remoteDataSource, this._authLocalDataSource);

  final ProfileRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _authLocalDataSource;

  @override
  Future<UserProfile> getProfile() async {
    final String? token = await _authLocalDataSource.getToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(message: 'Authentication token not found.');
    }
    return _remoteDataSource.getProfile(token);
  }

  @override
  Future<UserProfile> updateProfile({
    required String username,
    required String email,
    required String password,
    String? imagePath,
    String? newPassword,
    String? newPasswordConfirmation,
  }) async {
    final String? token = await _authLocalDataSource.getToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(message: 'Authentication token not found.');
    }

    final UpdateProfileRequestModel request = UpdateProfileRequestModel(
      username: username,
      email: email,
      password: password,
      imagePath: imagePath,
      newPassword: newPassword,
      newPasswordConfirmation: newPasswordConfirmation,
    );

    return _remoteDataSource.updateProfile(request, token);
  }
}
