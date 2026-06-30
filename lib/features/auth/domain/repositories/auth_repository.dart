import '../entities/auth_session.dart';
import '../entities/otp_verification.dart';
import '../entities/registration_result.dart';

abstract class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
    required bool rememberMe,
    String? otp,
  });

  Future<RegistrationResult> register({
    required String email,
    required String username,
    required String password,
    required String passwordConfirmation,
    String? imagePath,
  });

  Future<void> verifyOtp(OtpVerification verification);

  Future<void> logout();

  Future<String?> getSavedToken();
}
