import '../entities/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile> getProfile();

  Future<UserProfile> updateProfile({
    required String username,
    required String email,
    required String password,
    String? imagePath,
    String? newPassword,
    String? newPasswordConfirmation,
  });
}
