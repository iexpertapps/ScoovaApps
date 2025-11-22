import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';

/// List item component following design system
/// 
/// Props:
/// - title: String (required)
/// - subtitle: String?
/// - leading: Widget?
/// - trailing: Widget?
/// - onTap: VoidCallback?
/// 
/// Customization:
/// - All styling uses design tokens
class AppListItem extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  const AppListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.symmetric(
          horizontal: AppSpacing.spacing4,
          vertical: AppSpacing.spacing3,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.spacing4),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyM(),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.spacing1),
                    Text(
                      subtitle!,
                      style: AppTypography.caption(),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.spacing4),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Divider list item
class AppListDivider extends StatelessWidget {
  const AppListDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(
      color: AppColors.neutral200,
      height: 1,
    );
  }
}

/// Example usage widget
class AppListItemExample extends StatelessWidget {
  const AppListItemExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List Item Examples')),
      body: ListView(
        children: [
          AppListItem(
            title: 'Item with Icon',
            subtitle: 'Subtitle text',
            leading: const Icon(Icons.school, color: AppColors.primary500),
            trailing: const Icon(Icons.chevron_right, color: AppColors.neutral500),
            onTap: () {
              debugPrint('Item tapped');
            },
          ),
          const AppListDivider(),
          AppListItem(
            title: 'Simple Item',
            onTap: () {},
          ),
          const AppListDivider(),
          AppListItem(
            title: 'Item with Trailing',
            subtitle: 'Additional information',
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

