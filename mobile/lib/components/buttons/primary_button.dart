/// Primary button component wrapper
/// Uses AppButton internally with ButtonVariant.primary
library;

import 'package:flutter/material.dart';
import 'app_button.dart' show AppButton, ButtonSize, ButtonVariant;

class PrimaryButton extends StatelessWidget {
  final String label;
  final ButtonSize size;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    this.size = ButtonSize.medium,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      variant: ButtonVariant.primary,
      size: size,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
    );
  }
}

