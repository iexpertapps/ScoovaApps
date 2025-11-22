import 'package:flutter/material.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';

/// Section header component following design system
/// Used for content sections throughout the app
/// 
/// Props:
/// - title: String (required)
/// - action: Widget? (optional action button/link)
/// 
/// Customization:
/// - All styling uses design tokens
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? action;

  const SectionHeader({
    super.key,
    required this.title,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.symmetric(
        horizontal: AppSpacing.spacing4,
        vertical: AppSpacing.spacing2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTypography.h4(),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

