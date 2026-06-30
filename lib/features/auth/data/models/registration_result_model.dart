import '../../domain/entities/registration_result.dart';

class RegistrationResultModel extends RegistrationResult {
  const RegistrationResultModel({
    required super.email,
    required super.username,
    required super.imageUrl,
    required super.otp,
  });

  factory RegistrationResultModel.fromJson(Map<String, dynamic> json) {
    return RegistrationResultModel(
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      imageUrl: json['image'] as String? ?? '',
      otp: (json['otp'] as num?)?.toInt() ?? 0,
    );
  }
}
