import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tharad_tech/core/custom_widgets/app_primary_button.dart';
import 'package:tharad_tech/core/custom_widgets/app_text_field.dart';
import 'package:tharad_tech/core/theme/app_images.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_loading_label.dart';
import 'register_screen.dart';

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
        final bool isArabic = context.locale.languageCode == 'ar';
        final String languageLabel = isArabic
            ? AppStrings.languageEnglish.tr()
            : AppStrings.languageArabic.tr();

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                InkWell(
                  onTap: () => _toggleLanguage(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SvgPicture.asset(
                          AppIcons.language,
                          width: 22,
                          height: 22,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 6),

                        Text(
                          languageLabel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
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
                    padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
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
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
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
          floatingActionButton: state.hasCachedSession
              ? FloatingActionButton.extended(
                  onPressed: isLoading
                      ? null
                      : () => context.read<AuthCubit>().logout(),
                  label: Text(AppStrings.logout.tr()),
                  icon: SvgPicture.asset(
                    AppIcons.logout,
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppColors.iconOnPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  void _handleAuthState(BuildContext context, AuthState state) {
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

  Future<void> _toggleLanguage(BuildContext context) async {
    Locale selectedLocale = context.locale;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.transparent,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return SafeArea(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.languageTitle.tr(),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 18),
                      _LanguageOptionTile(
                        label: AppStrings.languageArabic.tr(),
                        isSelected: selectedLocale.languageCode == 'ar',
                        horizontalPadding: 20,
                        indicatorGap: 12,
                        onTap: () {
                          setSheetState(() {
                            selectedLocale = const Locale('ar');
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _LanguageOptionTile(
                        label: AppStrings.languageEnglish.tr(),
                        isSelected: selectedLocale.languageCode == 'en',
                        horizontalPadding: 20,
                        indicatorGap: 12,
                        onTap: () {
                          setSheetState(() {
                            selectedLocale = const Locale('en');
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.transparent,
                            shadowColor: AppColors.transparent,
                            minimumSize: const Size.fromHeight(52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            Navigator.of(sheetContext).pop();
                            await context.setLocale(selectedLocale);
                          },
                          child: Text(AppStrings.apply.tr()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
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
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.label,
    required this.isSelected,
    required this.horizontalPadding,
    required this.indicatorGap,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final double horizontalPadding;
  final double indicatorGap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(width: indicatorGap),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Center(
                      child: CircleAvatar(
                        radius: 5,
                        backgroundColor: AppColors.primary,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
