import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tharad_tech/core/errors/api_exception.dart';
import 'package:tharad_tech/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:tharad_tech/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:tharad_tech/features/auth/data/models/auth_session_model.dart';
import 'package:tharad_tech/features/auth/data/models/login_request_model.dart';
import 'package:tharad_tech/features/auth/data/models/otp_verification_request_model.dart';
import 'package:tharad_tech/features/auth/data/models/register_request_model.dart';
import 'package:tharad_tech/features/auth/data/models/registration_result_model.dart';
import 'package:tharad_tech/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:tharad_tech/features/auth/domain/entities/otp_verification.dart';

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class _MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

void main() {
  late AuthRemoteDataSource remoteDataSource;
  late AuthLocalDataSource localDataSource;
  late AuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const LoginRequestModel(email: 'fallback@test.com', password: '123456'),
    );
    registerFallbackValue(
      const OtpVerificationRequestModel(
        email: 'fallback@test.com',
        otp: '1111',
      ),
    );
    registerFallbackValue(
      const RegisterRequestModel(
        email: 'fallback@test.com',
        username: 'fallback',
        password: '123456',
        passwordConfirmation: '123456',
      ),
    );
  });

  setUp(() {
    remoteDataSource = _MockAuthRemoteDataSource();
    localDataSource = _MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );
  });

  group('AuthRepositoryImpl', () {
    test('getSavedToken returns token from local data source', () async {
      when(() => localDataSource.getToken()).thenAnswer((_) async => 'cached');

      final String? result = await repository.getSavedToken();

      expect(result, 'cached');
      verify(() => localDataSource.getToken()).called(1);
    });

    test('login saves token locally after successful remote login', () async {
      const AuthSessionModel session = AuthSessionModel(
        token: 'secure-token',
        username: 'tharad',
        email: 'tharad@test.com',
      );

      when(
        () => remoteDataSource.login(any()),
      ).thenAnswer((_) async => session);
      when(() => localDataSource.saveToken(any())).thenAnswer((_) async {});

      final result = await repository.login(
        rememberMe: true,
        email: 'tharad@test.com',
        password: '123456',
        otp: '1111',
      );

      expect(result, session);
      verify(() => remoteDataSource.login(any())).called(1);
      verify(() => localDataSource.saveToken('secure-token')).called(1);
    });

    test('register forwards request to remote data source', () async {
      const RegistrationResultModel registrationResult =
          RegistrationResultModel(
            email: 'tharad@test.com',
            username: 'tharad',
            imageUrl: 'https://example.com/image.png',
            otp: 1111,
          );

      when(
        () => remoteDataSource.register(any()),
      ).thenAnswer((_) async => registrationResult);

      final result = await repository.register(
        email: 'tharad@test.com',
        username: 'tharad',
        password: '123456',
        passwordConfirmation: '123456',
        imagePath: 'profile.png',
      );

      expect(result, registrationResult);
      verify(() => remoteDataSource.register(any())).called(1);
    });

    test('verifyOtp forwards verification to remote data source', () async {
      when(() => remoteDataSource.verifyOtp(any())).thenAnswer((_) async {});

      await repository.verifyOtp(
        const OtpVerification(email: 'tharad@test.com', otp: '1111'),
      );

      verify(() => remoteDataSource.verifyOtp(any())).called(1);
    });

    test('logout clears token after successful remote logout', () async {
      when(() => localDataSource.getToken()).thenAnswer((_) async => 'token');
      when(() => remoteDataSource.logout(any())).thenAnswer((_) async {});
      when(() => localDataSource.clearToken()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => localDataSource.getToken()).called(1);
      verify(() => remoteDataSource.logout('token')).called(1);
      verify(() => localDataSource.clearToken()).called(1);
    });

    test('logout clears local token only when no token is cached', () async {
      when(() => localDataSource.getToken()).thenAnswer((_) async => '');
      when(() => localDataSource.clearToken()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => localDataSource.getToken()).called(1);
      verifyNever(() => remoteDataSource.logout(any()));
      verify(() => localDataSource.clearToken()).called(1);
    });

    test('logout clears local token even when remote logout fails', () async {
      when(() => localDataSource.getToken()).thenAnswer((_) async => 'token');
      when(
        () => remoteDataSource.logout(any()),
      ).thenThrow(const ApiException(message: 'Network request failed.'));
      when(() => localDataSource.clearToken()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => localDataSource.getToken()).called(1);
      verify(() => remoteDataSource.logout('token')).called(1);
      verify(() => localDataSource.clearToken()).called(1);
    });
  });
}
