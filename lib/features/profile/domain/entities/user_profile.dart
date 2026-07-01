class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    this.image,
  });

  final int id;
  final String username;
  final String email;
  final String? image;
}
