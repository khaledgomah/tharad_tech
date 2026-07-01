import 'dart:io';

import 'package:dio/dio.dart';

class UpdateProfileRequestModel {
  const UpdateProfileRequestModel({
    required this.username,
    required this.email,
    required this.password,
    this.imagePath,
    this.newPassword,
    this.newPasswordConfirmation,
  });

  final String username;
  final String email;
  final String password;
  final String? imagePath;
  final String? newPassword;
  final String? newPasswordConfirmation;

  Future<FormData> toFormData() async {
    final Map<String, dynamic> data = <String, dynamic>{
      'username': username,
      'email': email,
      'password': password,
      '_method': 'PUT',
    };

    if (imagePath != null && imagePath!.isNotEmpty) {
      data['image'] = await MultipartFile.fromFile(
        imagePath!,
        filename: File(imagePath!).uri.pathSegments.last,
      );
    }

    if (newPassword != null && newPassword!.isNotEmpty) {
      data['new_password'] = newPassword;
    }

    if (newPasswordConfirmation != null && newPasswordConfirmation!.isNotEmpty) {
      data['new_password_confirmation'] = newPasswordConfirmation;
    }

    return FormData.fromMap(data);
  }
}
