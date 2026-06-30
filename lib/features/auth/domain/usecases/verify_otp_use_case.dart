import '../entities/otp_verification.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUseCase {
  const VerifyOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call(OtpVerification verification) {
    return _repository.verifyOtp(verification);
  }
}
