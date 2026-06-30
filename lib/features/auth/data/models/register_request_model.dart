import 'dart:io';

import 'package:dio/dio.dart';

class RegisterRequestModel {
  const RegisterRequestModel({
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

  Future<FormData> toFormData() async {
    final Map<String, dynamic> data = {
      'email': email,
      'username': username,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };

    if (imagePath != null && imagePath!.isNotEmpty) {
      data['image'] = await MultipartFile.fromFile(
        imagePath!,
        filename: File(imagePath!).uri.pathSegments.last,
      );
    }

    return FormData.fromMap(data);
  }
}
