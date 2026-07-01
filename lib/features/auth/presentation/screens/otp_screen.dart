import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tharad_tech/core/custom_widgets/app_primary_button.dart';
import 'package:tharad_tech/core/theme/app_images.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_loading_label.dart';
import '../../../home/presentation/screens/main_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({this.initialEmail, super.key});

  final String? initialEmail;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  late final TextEditingController _emailController;
  late final List<TextEditingController> _otpControllers;
  late final List<FocusNode> _otpFocusNodes;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
    _otpControllers = List<TextEditingController>.generate(
      4,
      (_) => TextEditingController(),
    );
    _otpFocusNodes = List<FocusNode>.generate(4, (_) => FocusNode());
  }

  @override
  void dispose() {
    _emailController.dispose();
    for (final TextEditingController controller in _otpControllers) {
      controller.dispose();
    }
    for (final FocusNode focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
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
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              children: [
                const SizedBox(height: 28),
                Center(
                  child: Image.asset(
                    AppImages.appIcon,
                    height: 74,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 72),
                Text(
                  AppStrings.otpSectionTitle.tr(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  AppStrings.otpSectionSubtitle.tr(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 34),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      4,
                      (index) => SizedBox(
                        width: 64,
                        height: 64,
                        child: TextField(
                          controller: _otpControllers[index],
                          focusNode: _otpFocusNodes[index],
                          onChanged: (String val) =>
                              _handleOtpChanged(val, index),
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(1),
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            counterText: '',
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      AppStrings.otpResendPrompt.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: !isLoading
                          ? () => context.read<AuthCubit>().resendOtp()
                          : null,
                      child: Text(
                        AppStrings.otpResendAction.tr(),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(
                              color: !isLoading
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 34),
                AppPrimaryButton(
                  onPressed: isLoading ? null : () => _submitOtp(context),
                  child: AuthLoadingLabel(
                    isLoading:
                        state is AuthLoading && state.operation == 'verifyOtp',
                    label: AppStrings.continueAction.tr(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleOtpChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (index < 3) {
        _otpFocusNodes[index + 1].requestFocus();
      } else {
        _otpFocusNodes[index].unfocus();
      }
    } else {
      if (index > 0) {
        _otpFocusNodes[index - 1].requestFocus();
      }
    }
  }

  void _submitOtp(BuildContext context) {
    final String otp = _otpControllers
        .map((controller) => controller.text)
        .join();
    if (otp.length < 4) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            content: Text(AppStrings.otpValidation.tr()),
          ),
        );
      return;
    }

    context.read<AuthCubit>().verifyOtp(email: _emailController.text, otp: otp);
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

    if (state is AuthOtpVerified) {
      Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
    }

    if (state is AuthAuthenticated || state is AuthSessionRestored) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const MainScreen(),
        ),
        (Route<dynamic> route) => false,
      );
    }
  }
}
