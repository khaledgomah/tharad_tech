import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';

class SecureStorageService {
  SecureStorageService({required FlutterSecureStorage secureStorage})
    : _secureStorage = secureStorage;

  final FlutterSecureStorage _secureStorage;

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isBoxOpen(AppConstants.authBoxName)) {
      await Hive.openBox<dynamic>(
        AppConstants.authBoxName,
        encryptionCipher: HiveAesCipher(await _getOrCreateEncryptionKey()),
      );
    }
  }

  Box<dynamic> get authBox => Hive.box<dynamic>(AppConstants.authBoxName);

  Future<List<int>> _getOrCreateEncryptionKey() async {
    final String? savedKey = await _secureStorage.read(
      key: AppConstants.authBoxEncryptionKey,
    );

    if (savedKey != null && savedKey.isNotEmpty) {
      return List<int>.from(jsonDecode(savedKey) as List<dynamic>);
    }

    final List<int> newKey = List<int>.generate(
      32,
      (_) => Random.secure().nextInt(256),
    );

    await _secureStorage.write(
      key: AppConstants.authBoxEncryptionKey,
      value: jsonEncode(newKey),
    );

    return newKey;
  }
}
