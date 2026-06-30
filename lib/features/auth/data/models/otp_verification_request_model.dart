import '../../domain/entities/otp_verification.dart';

class OtpVerificationRequestModel extends OtpVerification {
  const OtpVerificationRequestModel({
    required super.email,
    required super.otp,
  });

  Map<String, dynamic> toQueryParameters() {
    return {
      'email': email,
      'otp': otp,
    };
  }
}
