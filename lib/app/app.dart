import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class TharadTechApp extends StatelessWidget {
  const TharadTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tharad Tech',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const Placeholder(),
    );
  }
}
