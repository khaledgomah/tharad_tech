import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call(LoginParams params) {
    return _repository.login(
      email: params.email,
      password: params.password,
      rememberMe: params.rememberMe,
      otp: params.otp,
    );
  }
}

class LoginParams {
  const LoginParams({
    required this.email,
    required this.password,
    required this.rememberMe,
    this.otp,
  });

  final String email;
  final String password;
  final bool rememberMe;
  final String? otp;
}
