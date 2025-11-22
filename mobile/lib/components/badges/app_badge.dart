import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';

/// Badge variant enum
enum BadgeVariant {
  primary,
  success,
  error,
  warning,
  neutral,
}

/// Badge component following design system
/// 
/// Props:
/// - label: String (required)
/// - variant: BadgeVariant (default: primary)
/// 
/// Customization:
/// - All styling uses design tokens
class AppBadge extends StatelessWidget {
  final String label;
  final BadgeVariant variant;

  const AppBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.primary,
  });

  Color _getBackgroundColor() {
    switch (variant) {
      case BadgeVariant.primary:
        return AppColors.primary500;
      case BadgeVariant.success:
        return AppColors.success500;
      case BadgeVariant.error:
        return AppColors.error500;
      case BadgeVariant.warning:
        return AppColors.warning500;
      case BadgeVariant.neutral:
        return AppColors.neutral500;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.symmetric(
        horizontal: AppSpacing.spacing2,
        vertical: AppSpacing.spacing1,
      ),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: AppRadius.all(AppRadius.small),
      ),
      child: Text(
        label,
        style: AppTypography.caption(
          color: AppColors.neutral0,
          fontWeight: AppTypography.medium,
        ),
      ),
    );
  }
}

/// Example usage widget
class AppBadgeExample extends StatelessWidget {
  const AppBadgeExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Badge Examples')),
      body: const Center(
        child: Wrap(
          spacing: AppSpacing.spacing4,
          runSpacing: AppSpacing.spacing4,
          children: [
            AppBadge(label: 'Primary', variant: BadgeVariant.primary),
            AppBadge(label: 'Success', variant: BadgeVariant.success),
            AppBadge(label: 'Error', variant: BadgeVariant.error),
            AppBadge(label: 'Warning', variant: BadgeVariant.warning),
            AppBadge(label: 'Neutral', variant: BadgeVariant.neutral),
          ],
        ),
      ),
    );
  }
}

