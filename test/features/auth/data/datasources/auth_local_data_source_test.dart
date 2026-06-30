import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tharad_tech/core/constants/app_constants.dart';
import 'package:tharad_tech/features/auth/data/datasources/auth_local_data_source.dart';

class _MockBox extends Mock implements Box<dynamic> {}

void main() {
  late Box<dynamic> box;
  late AuthLocalDataSource localDataSource;

  setUp(() {
    box = _MockBox();
    localDataSource = AuthLocalDataSourceImpl(box);
  });

  group('AuthLocalDataSourceImpl', () {
    test('saveToken stores token using auth token key', () async {
      when(() => box.put(any(), any())).thenAnswer((_) async {});

      await localDataSource.saveToken('secure-token');

      verify(
        () => box.put(AppConstants.authTokenKey, 'secure-token'),
      ).called(1);
    });

    test('getToken returns cached token', () async {
      when(
        () => box.get(any()),
      ).thenReturn('secure-token');

      final String? result = await localDataSource.getToken();

      expect(result, 'secure-token');
      verify(() => box.get(AppConstants.authTokenKey)).called(1);
    });

    test('clearToken removes cached token', () async {
      when(() => box.delete(any())).thenAnswer((_) async {});

      await localDataSource.clearToken();

      verify(() => box.delete(AppConstants.authTokenKey)).called(1);
    });
  });
}
