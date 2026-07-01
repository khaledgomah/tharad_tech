import '../../domain/entities/auth_session.dart';
import '../../domain/entities/registration_result.dart';

abstract class AuthState {
  const AuthState({
    this.message,
    this.session,
    this.registrationResult,
    this.cachedToken,
  });

  final String? message;
  final AuthSession? session;
  final RegistrationResult? registrationResult;
  final String? cachedToken;

  bool get hasCachedSession => cachedToken != null && cachedToken!.isNotEmpty;
  bool get isAuthenticated => this is AuthAuthenticated;
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading({
    required this.operation,
    super.message,
    super.session,
    super.registrationResult,
    super.cachedToken,
  });

  final String operation;
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({
    super.message,
    super.registrationResult,
  });
}

class AuthSessionRestored extends AuthState {
  const AuthSessionRestored({
    required super.cachedToken,
    super.message,
  });
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required super.session,
    required super.cachedToken,
    super.message,
    super.registrationResult,
  });
}

class AuthRegistered extends AuthState {
  const AuthRegistered({
    required super.registrationResult,
    super.message,
    super.session,
    super.cachedToken,
  });
}

class AuthOtpVerified extends AuthState {
  const AuthOtpVerified({
    super.message,
    super.registrationResult,
    super.session,
    super.cachedToken,
  });
}

class AuthLoggedOut extends AuthState {
  const AuthLoggedOut({
    super.message,
  });
}

class AuthFailure extends AuthState {
  const AuthFailure({
    required this.errorMessage,
    super.message,
    super.session,
    super.registrationResult,
    super.cachedToken,
  });

  final String errorMessage;
}
