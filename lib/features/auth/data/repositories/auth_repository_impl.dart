import '../../domain/entities/auth_session.dart';
import '../../domain/entities/otp_verification.dart';
import '../../domain/entities/registration_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/login_request_model.dart';
import '../models/otp_verification_request_model.dart';
import '../models/register_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  @override
  Future<String?> getSavedToken() {
    return _localDataSource.getToken();
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
    required bool rememberMe,
    String? otp,
  }) async {
    final AuthSession session = await _remoteDataSource.login(
      LoginRequestModel(email: email, password: password, otp: otp),
    );

    if (rememberMe) {
      await _localDataSource.saveToken(session.token);
    } else {
      await _localDataSource.clearToken();
    }

    return session;
  }

  @override
  Future<void> logout() async {
    final String? token = await _localDataSource.getToken();

    if (token == null || token.isEmpty) {
      await _localDataSource.clearToken();
      return;
    }

    try {
      await _remoteDataSource.logout(token);
    } catch (_) {
    } finally {
      await _localDataSource.clearToken();
    }
  }

  @override
  Future<RegistrationResult> register({
    required String email,
    required String username,
    required String password,
    required String passwordConfirmation,
    String? imagePath,
  }) {
    return _remoteDataSource.register(
      RegisterRequestModel(
        email: email,
        username: username,
        password: password,
        passwordConfirmation: passwordConfirmation,
        imagePath: imagePath,
      ),
    );
  }

  @override
  Future<void> verifyOtp(OtpVerification verification) {
    return _remoteDataSource.verifyOtp(
      OtpVerificationRequestModel(
        email: verification.email,
        otp: verification.otp,
      ),
    );
  }
}
