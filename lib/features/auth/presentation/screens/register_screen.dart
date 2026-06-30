import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart'
    show StringTranslateExtension;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tharad_tech/core/custom_widgets/app_primary_button.dart';
import 'package:tharad_tech/core/custom_widgets/app_text_field.dart';
import 'package:tharad_tech/core/theme/app_images.dart';
import 'package:tharad_tech/core/theme/app_icons.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_loading_label.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _imagePathController = TextEditingController();
  bool _isPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _imagePathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: _handleAuthState,
      builder: (BuildContext context, AuthState state) {
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Image.asset(
                    AppImages.appIcon,
                    height: 72,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    AppStrings.registerSectionTitle.tr(),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 22),
                _RegisterFieldLabel(label: AppStrings.registerImageLabel.tr()),
                const SizedBox(height: 6),
                _UploadPlaceholder(
                  imagePathController: _imagePathController,
                  onTap: _pickImage,
                ),
                const SizedBox(height: 12),
                _RegisterFieldLabel(label: AppStrings.usernameLabel.tr()),
                const SizedBox(height: 6),
                AppTextField(
                  controller: _usernameController,
                  label: '',
                  hintText: 'thar22',
                ),
                const SizedBox(height: 12),
                _RegisterFieldLabel(label: AppStrings.emailLabel.tr()),
                const SizedBox(height: 6),
                AppTextField(
                  controller: _emailController,
                  label: '',
                  hintText: 'Tharad@gmail.com',
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: 12),
                _RegisterFieldLabel(label: AppStrings.passwordLabel.tr()),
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
                const SizedBox(height: 12),
                _RegisterFieldLabel(
                  label: AppStrings.confirmPasswordLabel.tr(),
                ),
                const SizedBox(height: 6),
                AppTextField(
                  controller: _confirmPasswordController,
                  label: '',
                  obscureText: _isConfirmPasswordObscured,
                  suffixIcon: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 14,
                      end: 4,
                    ),
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordObscured =
                              !_isConfirmPasswordObscured;
                        });
                      },
                      icon: Icon(
                        _isConfirmPasswordObscured
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                AppPrimaryButton(
                  onPressed: state is AuthLoading
                      ? null
                      : () => _submitRegister(context),
                  child: AuthLoadingLabel(
                    isLoading: _isLoadingOperation(state, 'register'),
                    label: AppStrings.register.tr(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.alreadyHaveAccount.tr(),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        AppStrings.signIn.tr(),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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

    if (state is AuthRegistered) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => BlocProvider<AuthCubit>.value(
            value: context.read<AuthCubit>(),
            child: OtpScreen(initialEmail: state.registrationResult?.email),
          ),
        ),
      );
    }
  }

  void _submitRegister(BuildContext context) {
    final String email = _emailController.text.trim();
    final String username = _usernameController.text.trim();
    final String password = _passwordController.text;
    final String passwordConfirmation = _confirmPasswordController.text;

    if (email.isEmpty ||
        username.isEmpty ||
        password.isEmpty ||
        passwordConfirmation.isEmpty) {
      _showValidationError(AppStrings.registerValidation.tr());
      return;
    }

    if (password != passwordConfirmation) {
      _showValidationError(AppStrings.passwordMismatch.tr());
      return;
    }

    context.read<AuthCubit>().register(
      email: email,
      username: username,
      password: password,
      passwordConfirmation: passwordConfirmation,
      imagePath: _imagePathController.text.trim().isEmpty
          ? null
          : _imagePathController.text.trim(),
    );
  }

  bool _isLoadingOperation(AuthState state, String operation) {
    return state is AuthLoading && state.operation == operation;
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (!mounted || image == null) {
        return;
      }

      setState(() {
        _imagePathController.text = image.path;
      });
    } on MissingPluginException {
      if (!mounted) {
        return;
      }

      _showValidationError(
        'Image picker is not available yet. Run flutter pub get and restart the app completely.',
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showValidationError('Unable to pick image right now.');
    }
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(message)),
      );
  }
}

class _RegisterFieldLabel extends StatelessWidget {
  const _RegisterFieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _UploadPlaceholder extends StatelessWidget {
  const _UploadPlaceholder({
    required this.imagePathController,
    required this.onTap,
  });

  final TextEditingController imagePathController;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasPath = imagePathController.text.trim().isNotEmpty;
    final String imagePath = imagePathController.text.trim();
    final String fileName = hasPath
        ? File(imagePath).uri.pathSegments.last
        : '';

    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter: const _DashedRoundedRectPainter(
          strokeWidth: 1.6,
          dashWidth: 8,
          dashGap: 8,
          color: AppColors.primary,
          radius: 8,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: hasPath
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : AppColors.sheetsBackground,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: hasPath
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.primaryDark,
                          size: 28,
                        )
                      : SvgPicture.asset(
                          AppIcons.upload,
                          width: 28,
                          height: 28,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                hasPath ? fileName : AppStrings.registerImageFormats.tr(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: hasPath ? AppColors.textDark : AppColors.textMuted,
                  fontWeight: hasPath ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                hasPath
                    ? 'Tap to choose a different image'
                    : AppStrings.registerImageMaxSize.tr(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: hasPath ? AppColors.primaryDark : AppColors.textMuted,
                  fontWeight: hasPath ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashGap,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius - (strokeWidth / 2)),
    );
    final Path path = Path()..addRRect(rRect);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashGap != dashGap;
  }
}
