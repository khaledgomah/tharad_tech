import 'dart:async';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/custom_widgets/app_primary_button.dart';
import '../../../../core/custom_widgets/app_text_field.dart';
import '../../../../core/custom_widgets/image_upload_box.dart';
import '../../../../core/custom_widgets/language_switcher.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileRepository _profileRepository = gitIt<ProfileRepository>();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  UserProfile? _profile;
  String? _pickedImagePath;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isPasswordObscured = true;
  bool _isNewPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;
  String? _successMessage;
  Timer? _successMessageTimer;
  String? _errorMessage;
  Timer? _errorMessageTimer;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _successMessageTimer?.cancel();
    _errorMessageTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final UserProfile profile = await _profileRepository.getProfile();
      if (mounted) {
        setState(() {
          _profile = profile;
          _usernameController.text = profile.username;
          _emailController.text = profile.email;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      _showError(e.toString());
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (image != null) {
        setState(() {
          _pickedImagePath = image.path;
        });
      }
    } on PlatformException catch (_) {
      _showError(AppStrings.profileImagePickerError.tr());
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    _successMessageTimer?.cancel();
    _successMessage = null;
    _errorMessageTimer?.cancel();
    setState(() {
      _errorMessage = message;
    });
    _errorMessageTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _errorMessage = null;
        });
      }
    });
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    _errorMessageTimer?.cancel();
    _errorMessage = null;
    _successMessageTimer?.cancel();
    setState(() {
      _successMessage = message;
    });
    _successMessageTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _successMessage = null;
        });
      }
    });
  }

  Future<void> _saveChanges() async {
    final String username = _usernameController.text.trim();
    final String email = _emailController.text.trim();
    final String currentPassword = _currentPasswordController.text;
    final String newPassword = _newPasswordController.text;
    final String confirmPassword = _confirmPasswordController.text;

    if (username.isEmpty || email.isEmpty) {
      _showError(AppStrings.profileUsernameEmailRequired.tr());
      return;
    }

    if (currentPassword.isEmpty) {
      _showError(AppStrings.profileCurrentPasswordRequired.tr());
      return;
    }

    if (newPassword.isNotEmpty && newPassword != confirmPassword) {
      _showError(AppStrings.passwordMismatch.tr());
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final UserProfile updated = await _profileRepository.updateProfile(
        username: username,
        email: email,
        password: currentPassword,
        newPassword: newPassword.isEmpty ? null : newPassword,
        imagePath: _pickedImagePath,
      );

      setState(() {
        _profile = updated;
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        _pickedImagePath = null;
        _isSaving = false;
      });

      _showSuccess(AppStrings.profileUpdateSuccess.tr());
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      _showError(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.sheetsBackground,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[AppColors.primary, AppColors.primaryDeep],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
        ),
        toolbarHeight: 80,
        centerTitle: true,
        title: Text(
          AppStrings.profileTitle.tr(),
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(color: AppColors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              padding: const EdgeInsets.all(8.0),
              decoration: const BoxDecoration(
                color: AppColors.softOverlay,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                AppIcons.notification,
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
        elevation: 0,
        backgroundColor: AppColors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LanguageSwitcher(),
                    ),
                    const SizedBox(height: 16),

                    _ProfileFieldLabel(label: AppStrings.usernameLabel.tr()),
                    const SizedBox(height: 6),
                    AppTextField(
                      controller: _usernameController,
                      label: '',
                      keyboardType: TextInputType.name,
                    ),
                    const SizedBox(height: 12),

                    _ProfileFieldLabel(label: AppStrings.emailLabel.tr()),
                    const SizedBox(height: 6),
                    AppTextField(
                      controller: _emailController,
                      label: '',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),

                    ImageUploadBox(
                      label: AppStrings.registerImageLabel.tr(),
                      onTap: _pickImage,
                      pickedImagePath: _pickedImagePath,
                      networkImageUrl: _profile?.image,
                    ),
                    const SizedBox(height: 12),

                    _ProfileFieldLabel(
                      label: AppStrings.profileCurrentPassword.tr(),
                    ),
                    const SizedBox(height: 6),
                    AppTextField(
                      controller: _currentPasswordController,
                      label: '',
                      obscureText: _isPasswordObscured,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isPasswordObscured = !_isPasswordObscured;
                          });
                        },
                        icon: Icon(
                          _isPasswordObscured
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    _ProfileFieldLabel(
                      label: AppStrings.profileNewPassword.tr(),
                    ),
                    const SizedBox(height: 6),
                    AppTextField(
                      controller: _newPasswordController,
                      label: '',
                      obscureText: _isNewPasswordObscured,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isNewPasswordObscured = !_isNewPasswordObscured;
                          });
                        },
                        icon: Icon(
                          _isNewPasswordObscured
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    _ProfileFieldLabel(
                      label: AppStrings.profileNewPasswordConfirm.tr(),
                    ),
                    const SizedBox(height: 6),
                    AppTextField(
                      controller: _confirmPasswordController,
                      label: '',
                      obscureText: _isConfirmPasswordObscured,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isConfirmPasswordObscured =
                                !_isConfirmPasswordObscured;
                          });
                        },
                        icon: Icon(
                          _isConfirmPasswordObscured
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    AppPrimaryButton(
                      onPressed: _isSaving ? null : _saveChanges,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              AppStrings.profileSave.tr(),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(color: AppColors.white),
                            ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              if (_successMessage != null)
                Positioned(
                  top: 16,
                  left: 24,
                  right: 24,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32.0,
                        vertical: 12.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(24.0),
                      ),
                      child: Text(
                        _successMessage!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              if (_errorMessage != null)
                Positioned(
                  top: 16,
                  left: 24,
                  right: 24,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32.0,
                        vertical: 12.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(24.0),
                      ),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileFieldLabel extends StatelessWidget {
  const _ProfileFieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}
