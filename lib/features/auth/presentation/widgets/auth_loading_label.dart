import 'package:flutter/material.dart';

class AuthLoadingLabel extends StatelessWidget {
  const AuthLoadingLabel({
    required this.isLoading,
    required this.label,
    super.key,
  });

  final bool isLoading;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return Text(label);
    }

    return const SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
