import 'package:flutter_test/flutter_test.dart';
import 'package:tharad_tech/core/constants/app_strings.dart';

void main() {
  group('AppStrings', () {
    test('exposes stable app-level localization keys', () {
      expect(AppStrings.appTitle, 'app.title');
      expect(AppStrings.authTitle, 'auth.title');
      expect(AppStrings.loginTab, 'auth.tabs.login');
      expect(AppStrings.registerTab, 'auth.tabs.register');
      expect(AppStrings.otpTab, 'auth.tabs.otp');
    });

    test('exposes auth validation and summary keys', () {
      expect(AppStrings.loginValidation, 'auth.validation.loginRequired');
      expect(AppStrings.registerValidation, 'auth.validation.registerRequired');
      expect(AppStrings.passwordMismatch, 'auth.validation.passwordMismatch');
      expect(AppStrings.otpValidation, 'auth.validation.otpRequired');
      expect(AppStrings.cachedToken, 'auth.summary.cachedToken');
      expect(
        AppStrings.lastRegisteredEmail,
        'auth.summary.lastRegisteredEmail',
      );
    });
  });
}
