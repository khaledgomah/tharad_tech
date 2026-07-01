import 'package:easy_localization/easy_localization.dart'
    show StringTranslateExtension;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tharad_tech/core/custom_widgets/app_primary_button.dart';
import 'package:tharad_tech/core/custom_widgets/app_text_field.dart';
import 'package:tharad_tech/core/custom_widgets/image_upload_box.dart';
import 'package:tharad_tech/core/theme/app_images.dart';
import '../../../home/presentation/screens/main_screen.dart';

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
                ImageUploadBox(
                  label: AppStrings.registerImageLabel.tr(),
                  onTap: _pickImage,
                  pickedImagePath: _imagePathController.text.trim().isEmpty
                      ? null
                      : _imagePathController.text.trim(),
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
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: AppColors.primaryDark),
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

  void _handleAuthState(BuildContext ctx, AuthState state) {
    if (state.message != null && state.message!.isNotEmpty) {
      ScaffoldMessenger.of(ctx)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message!)));
    }

    if (state is AuthFailure && state.errorMessage.isNotEmpty) {
      ScaffoldMessenger.of(ctx)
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

    if (state is AuthAuthenticated || state is AuthSessionRestored) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const MainScreen(),
        ),
        (Route<dynamic> route) => false,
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
