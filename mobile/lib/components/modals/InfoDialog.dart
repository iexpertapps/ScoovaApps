import 'package:flutter/material.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../buttons/app_button.dart' show AppButton, ButtonVariant;
import 'app_modal.dart' show AppModal;

/// Info dialog component for displaying information
/// Uses AppModal internally
class InfoDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onClose;

  const InfoDialog({
    super.key,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onClose,
  });

  /// Show info dialog
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String message,
    String? buttonLabel,
    VoidCallback? onClose,
  }) {
    return AppModal.showAsDialog(
      context: context,
      title: title,
      child: InfoDialog(
        title: title,
        message: message,
        buttonLabel: buttonLabel,
        onClose: onClose,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          message,
          style: AppTypography.bodyM(),
        ),
        const SizedBox(height: AppSpacing.spacing6),
        AppButton(
          label: buttonLabel ?? 'OK',
          variant: ButtonVariant.primary,
          onPressed: () {
            Navigator.of(context).pop();
            onClose?.call();
          },
        ),
      ],
    );
  }
}

