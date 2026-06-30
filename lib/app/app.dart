import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_strings.dart';
import '../core/di/service_locator.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/auth/presentation/screens/login_screen.dart';

class TharadTechApp extends StatelessWidget {
  const TharadTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => gitIt<AuthCubit>(),
      child: MaterialApp(
        title: AppStrings.appTitle.tr(),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        home: const LoginScreen(),
      ),
    );
  }
}
