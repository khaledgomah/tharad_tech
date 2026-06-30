import '../entities/registration_result.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<RegistrationResult> call(RegisterParams params) {
    return _repository.register(
      email: params.email,
      username: params.username,
      password: params.password,
      passwordConfirmation: params.passwordConfirmation,
      imagePath: params.imagePath,
    );
  }
}

class RegisterParams {
  const RegisterParams({
    required this.email,
    required this.username,
    required this.password,
    required this.passwordConfirmation,
    this.imagePath,
  });

  final String email;
  final String username;
  final String password;
  final String passwordConfirmation;
  final String? imagePath;
}
