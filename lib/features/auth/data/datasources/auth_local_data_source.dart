import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/constants/app_constants.dart';

abstract class AuthLocalDataSource {
  Future<void> saveToken(String token);

  Future<String?> getToken();

  Future<void> clearToken();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._box);

  final Box<dynamic> _box;

  @override
  Future<void> clearToken() async {
    await _box.delete(AppConstants.authTokenKey);
  }

  @override
  Future<String?> getToken() async {
    return _box.get(AppConstants.authTokenKey) as String?;
  }

  @override
  Future<void> saveToken(String token) async {
    await _box.put(AppConstants.authTokenKey, token);
  }
}
