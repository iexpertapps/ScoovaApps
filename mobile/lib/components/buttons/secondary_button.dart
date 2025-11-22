/// Secondary button component wrapper
/// Uses AppButton internally with ButtonVariant.secondary
library;

import 'package:flutter/material.dart';
import 'app_button.dart' show AppButton, ButtonSize, ButtonVariant;

class SecondaryButton extends StatelessWidget {
  final String label;
  final ButtonSize size;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? icon;

  const SecondaryButton({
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
      variant: ButtonVariant.secondary,
      size: size,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
    );
  }
}

