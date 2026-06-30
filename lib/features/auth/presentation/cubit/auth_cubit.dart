import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/api_exception.dart';
import '../../domain/entities/otp_verification.dart';
import '../../domain/usecases/get_saved_token_use_case.dart';
import '../../domain/usecases/login_use_case.dart';
import '../../domain/usecases/logout_use_case.dart';
import '../../domain/usecases/register_use_case.dart';
import '../../domain/usecases/verify_otp_use_case.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required GetSavedTokenUseCase getSavedTokenUseCase,
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required VerifyOtpUseCase verifyOtpUseCase,
    required LogoutUseCase logoutUseCase,
  }) : _getSavedTokenUseCase = getSavedTokenUseCase,
       _loginUseCase = loginUseCase,
       _registerUseCase = registerUseCase,
       _verifyOtpUseCase = verifyOtpUseCase,
       _logoutUseCase = logoutUseCase,
       super(const AuthInitial());

  final GetSavedTokenUseCase _getSavedTokenUseCase;
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final VerifyOtpUseCase _verifyOtpUseCase;
  final LogoutUseCase _logoutUseCase;
  RegisterParams? _pendingRegisterParams;

  Future<void> restoreSession() async {
    emit(_loadingState('restoreSession'));

    try {
      final String? token = await _getSavedTokenUseCase();

      if (token == null || token.isEmpty) {
        emit(const AuthUnauthenticated());
        return;
      }

      emit(
        AuthSessionRestored(
          cachedToken: token,
          message: 'Cached session restored.',
        ),
      );
    } catch (error) {
      emit(_failureState(error));
    }
  }

  Future<void> login({
    required String email,
    required String password,
    required bool rememberMe,
    String? otp,
  }) async {
    emit(_loadingState('login'));

    try {
      final session = await _loginUseCase(
        LoginParams(
          email: email,
          password: password,
          rememberMe: rememberMe,
          otp: otp,
        ),
      );
      final String? token = await _getSavedTokenUseCase();

      emit(
        AuthAuthenticated(
          session: session,
          cachedToken: token ?? '',
          registrationResult: state.registrationResult,
          message: 'Login successful.',
        ),
      );
    } catch (error) {
      emit(_failureState(error));
    }
  }

  Future<void> register({
    required String email,
    required String username,
    required String password,
    required String passwordConfirmation,
    String? imagePath,
  }) async {
    emit(_loadingState('register'));

    try {
      final RegisterParams params = RegisterParams(
        email: email,
        username: username,
        password: password,
        passwordConfirmation: passwordConfirmation,
        imagePath: imagePath,
      );
      final result = await _registerUseCase(params);
      _pendingRegisterParams = params;

      emit(
        AuthRegistered(
          registrationResult: result,
          session: state.session,
          cachedToken: state.cachedToken,
          message: 'Registration completed. Verify OTP to continue.',
        ),
      );
    } catch (error) {
      emit(_failureState(error));
    }
  }

  Future<void> resendOtp() async {
    final RegisterParams? params = _pendingRegisterParams;
    if (params == null) {
      emit(
        AuthFailure(
          errorMessage: 'Unable to resend OTP. Please register again.',
          session: state.session,
          registrationResult: state.registrationResult,
          cachedToken: state.cachedToken,
        ),
      );
      return;
    }

    emit(_loadingState('resendOtp'));

    try {
      final result = await _registerUseCase(params);

      emit(
        AuthRegistered(
          registrationResult: result,
          session: state.session,
          cachedToken: state.cachedToken,
          message: 'OTP resent successfully.',
        ),
      );
    } catch (error) {
      emit(_failureState(error));
    }
  }

  Future<void> verifyOtp({required String email, required String otp}) async {
    emit(_loadingState('verifyOtp'));

    try {
      await _verifyOtpUseCase(OtpVerification(email: email, otp: otp));

      emit(
        AuthOtpVerified(
          registrationResult: state.registrationResult,
          session: state.session,
          cachedToken: state.cachedToken,
          message: 'OTP verified successfully. You can now login.',
        ),
      );
    } catch (error) {
      emit(_failureState(error));
    }
  }

  Future<void> logout() async {
    emit(_loadingState('logout'));

    try {
      await _logoutUseCase();
      emit(const AuthLoggedOut(message: 'Logged out successfully.'));
    } catch (error) {
      emit(_failureState(error));
    }
  }

  String _mapError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Something went wrong. Please try again.';
  }

  AuthLoading _loadingState(String operation) {
    return AuthLoading(
      operation: operation,
      session: state.session,
      registrationResult: state.registrationResult,
      cachedToken: state.cachedToken,
    );
  }

  AuthFailure _failureState(Object error) {
    return AuthFailure(
      errorMessage: _mapError(error),
      session: state.session,
      registrationResult: state.registrationResult,
      cachedToken: state.cachedToken,
    );
  }
}
