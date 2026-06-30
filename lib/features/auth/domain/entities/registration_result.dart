class RegistrationResult {
  const RegistrationResult({
    required this.email,
    required this.username,
    required this.imageUrl,
    required this.otp,
  });

  final String email;
  final String username;
  final String imageUrl;
  final int otp;
}
