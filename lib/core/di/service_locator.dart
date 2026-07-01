import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_saved_token_use_case.dart';
import '../../features/auth/domain/usecases/login_use_case.dart';
import '../../features/auth/domain/usecases/logout_use_case.dart';
import '../../features/auth/domain/usecases/register_use_case.dart';
import '../../features/auth/domain/usecases/verify_otp_use_case.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../constants/app_constants.dart';
import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';

final GetIt gitIt = GetIt.instance;

Future<void> initDependencies() async {
  gitIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  gitIt.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(secureStorage: gitIt<FlutterSecureStorage>()),
  );

  await gitIt<SecureStorageService>().init();

  gitIt.registerLazySingleton<ApiClient>(
    () => ApiClient(baseUrl: AppConstants.baseUrl),
  );

  gitIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(gitIt<SecureStorageService>().authBox),
  );
  gitIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(gitIt<ApiClient>()),
  );

  gitIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: gitIt<AuthRemoteDataSource>(),
      localDataSource: gitIt<AuthLocalDataSource>(),
    ),
  );

  gitIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(gitIt<ApiClient>()),
  );
  gitIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      gitIt<ProfileRemoteDataSource>(),
      gitIt<AuthLocalDataSource>(),
    ),
  );

  gitIt.registerLazySingleton<GetSavedTokenUseCase>(
    () => GetSavedTokenUseCase(gitIt<AuthRepository>()),
  );
  gitIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(gitIt<AuthRepository>()),
  );
  gitIt.registerLazySingleton<RegisterUseCase>(
    () => RegisterUseCase(gitIt<AuthRepository>()),
  );
  gitIt.registerLazySingleton<VerifyOtpUseCase>(
    () => VerifyOtpUseCase(gitIt<AuthRepository>()),
  );
  gitIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(gitIt<AuthRepository>()),
  );

  gitIt.registerFactory<AuthCubit>(
    () => AuthCubit(
      getSavedTokenUseCase: gitIt<GetSavedTokenUseCase>(),
      loginUseCase: gitIt<LoginUseCase>(),
      registerUseCase: gitIt<RegisterUseCase>(),
      verifyOtpUseCase: gitIt<VerifyOtpUseCase>(),
      logoutUseCase: gitIt<LogoutUseCase>(),
    ),
  );
}
