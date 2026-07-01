import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tharad_tech/core/custom_widgets/app_primary_button.dart';
import 'package:tharad_tech/core/custom_widgets/app_text_field.dart';
import 'package:tharad_tech/core/theme/app_images.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_loading_label.dart';
import 'register_screen.dart';
import '../../../home/presentation/screens/main_screen.dart';
import '../../../../core/custom_widgets/language_switcher.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _isPasswordObscured = true;

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().restoreSession();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: _handleAuthState,
      builder: (BuildContext context, AuthState state) {
        final bool isLoading = state is AuthLoading;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: LanguageSwitcher(),
                ),
                const SizedBox(height: 100),
                Center(
                  child: Image.asset(
                    AppImages.appIcon,
                    height: 58,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 100),
                Center(
                  child: Text(
                    AppStrings.loginTab.tr(),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 24),
                _FieldLabel(label: AppStrings.emailLabel.tr()),
                const SizedBox(height: 6),
                AppTextField(
                  controller: _emailController,
                  label: '',
                  hintText: 'Tharad@gmail.com',
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: 12),
                _FieldLabel(label: AppStrings.passwordLabel.tr()),
                const SizedBox(height: 6),
                AppTextField(
                  controller: _passwordController,
                  label: '',
                  obscureText: _isPasswordObscured,
                  suffixIcon: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 14,
                      end: 4,
                    ),
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          _isPasswordObscured = !_isPasswordObscured;
                        });
                      },
                      icon: Icon(
                        _isPasswordObscured
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: isLoading
                          ? null
                          : (bool? value) {
                              setState(() {
                                _rememberMe = value ?? false;
                              });
                            },
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: const BorderSide(color: AppColors.textDark),
                    ),
                    Text(
                      AppStrings.rememberMe.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {},
                      child: Text(
                        AppStrings.forgotPassword.tr(),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                              decorationThickness: 1,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                AppPrimaryButton(
                  onPressed: isLoading ? null : () => _submitLogin(context),
                  child: AuthLoadingLabel(
                    isLoading: _isLoadingOperation(state, 'login'),
                    label: AppStrings.login.tr(),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textDark,
                      ),
                      children: [
                        TextSpan(text: AppStrings.noAccount.tr()),
                        const TextSpan(text: ' '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: GestureDetector(
                            onTap: () => _openRegisterScreen(context),
                            child: Text(
                              AppStrings.createAccount.tr(),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.primary,
                                    decorationThickness: 1,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state is AuthAuthenticated || state is AuthSessionRestored) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const MainScreen(),
        ),
        (Route<dynamic> route) => false,
      );
      return;
    }

    if (state.message != null && state.message!.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message!)));
    }

    if (state is AuthFailure && state.errorMessage.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            content: Text(state.errorMessage),
          ),
        );
    }
  }

  void _submitLogin(BuildContext context) {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showValidationError(AppStrings.loginValidation.tr());
      return;
    }

    context.read<AuthCubit>().login(
      email: email,
      password: password,
      rememberMe: _rememberMe,
    );
  }

  void _openRegisterScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => BlocProvider<AuthCubit>.value(
          value: context.read<AuthCubit>(),
          child: const RegisterScreen(),
        ),
      ),
    );
  }

  bool _isLoadingOperation(AuthState state, String operation) {
    return state is AuthLoading && state.operation == operation;
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(message)),
      );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}
