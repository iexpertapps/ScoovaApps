import 'package:flutter/material.dart';
import 'app_text_field.dart' show AppTextField;

/// Password input component
/// Specialized wrapper for AppTextField with obscureText enabled
class PasswordInput extends StatelessWidget {
  final String label;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final TextEditingController? controller;

  const PasswordInput({
    super.key,
    required this.label,
    this.hint,
    this.errorText,
    this.onChanged,
    this.enabled = true,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: label,
      hint: hint ?? 'Enter your password',
      errorText: errorText,
      onChanged: onChanged,
      obscureText: true,
      enabled: enabled,
      controller: controller,
      prefixIcon: const Icon(Icons.lock_outlined),
    );
  }
}

