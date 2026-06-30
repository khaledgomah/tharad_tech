class LoginRequestModel {
  const LoginRequestModel({
    required this.email,
    required this.password,
    this.otp,
  });

  final String email;
  final String password;
  final String? otp;

  Map<String, dynamic> toFormDataMap() {
    return {
      'email': email,
      'password': password,
      'otp': otp,
    };
  }
}
