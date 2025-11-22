import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';

/// Text field component following design system
/// 
/// Props:
/// - label: String (required)
/// - hint: String?
/// - errorText: String?
/// - onChanged: ValueChanged<String>?
/// - obscureText: bool (default: false)
/// - enabled: bool (default: true)
/// - prefixIcon: Widget?
/// - suffixIcon: Widget?
/// 
/// States: Default, Focused, Error, Disabled
/// 
/// Customization:
/// - All colors, spacing, and typography use design tokens
class AppTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final bool enabled;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? maxLength;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.errorText,
    this.onChanged,
    this.obscureText = false,
    this.enabled = true,
    this.prefixIcon,
    this.suffixIcon,
    this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          label,
          style: AppTypography.bodyM(
            color: enabled ? AppColors.neutral800 : AppColors.neutral500,
            fontWeight: AppTypography.medium,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing2),
        
        // Text Field
        TextField(
          controller: controller,
          onChanged: onChanged,
          obscureText: obscureText,
          enabled: enabled,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          style: AppTypography.input(
            color: enabled ? AppColors.neutral800 : AppColors.neutral500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.input(color: AppColors.neutral500),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: enabled ? AppColors.neutral0 : AppColors.neutral100,
            border: OutlineInputBorder(
              borderRadius: AppRadius.all(AppRadius.radius_8),
              borderSide: BorderSide(
                color: hasError ? AppColors.error500 : AppColors.neutral200,
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.all(AppRadius.radius_8),
              borderSide: BorderSide(
                color: hasError ? AppColors.error500 : AppColors.neutral200,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.all(AppRadius.radius_8),
              borderSide: BorderSide(
                color: hasError ? AppColors.error500 : AppColors.primary500,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppRadius.all(AppRadius.radius_8),
              borderSide: const BorderSide(
                color: AppColors.error500,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: AppRadius.all(AppRadius.radius_8),
              borderSide: const BorderSide(
                color: AppColors.error500,
                width: 2,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.all(AppRadius.radius_8),
              borderSide: const BorderSide(
                color: AppColors.neutral200,
                width: 1,
              ),
            ),
            contentPadding: AppSpacing.all(AppSpacing.spacing4),
            errorText: hasError ? errorText : null,
            errorStyle: AppTypography.caption(color: AppColors.error500),
          ),
        ),
      ],
    );
  }
}

/// Example usage widget
class AppTextFieldExample extends StatefulWidget {
  const AppTextFieldExample({super.key});

  @override
  State<AppTextFieldExample> createState() => _AppTextFieldExampleState();
}

class _AppTextFieldExampleState extends State<AppTextFieldExample> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Text Field Examples')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Email',
              hint: 'Enter your email',
              prefixIcon: const Icon(Icons.email_outlined),
              errorText: _errorText,
              onChanged: (value) {
                setState(() {
                  _errorText = value.isEmpty ? 'Email is required' : null;
                });
              },
            ),
            const SizedBox(height: AppSpacing.spacing6),
            const AppTextField(
              label: 'Password',
              hint: 'Enter your password',
              obscureText: true,
              prefixIcon: Icon(Icons.lock_outlined),
            ),
            const SizedBox(height: AppSpacing.spacing6),
            const AppTextField(
              label: 'With Error',
              hint: 'This field has an error',
              errorText: 'This field is required',
            ),
            const SizedBox(height: AppSpacing.spacing6),
            const AppTextField(
              label: 'Disabled',
              hint: 'This field is disabled',
              enabled: false,
            ),
            const SizedBox(height: AppSpacing.spacing6),
            const AppTextField(
              label: 'Multiline',
              hint: 'Enter multiple lines',
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }
}

