import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../components/navigation/app_app_bar.dart';
import '../../../../components/cards/app_card.dart';
import '../../../../components/typography/section_header.dart';
import '../../../../theme/spacing.dart';
import '../../../../theme/typography.dart';
import '../../../../theme/colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Settings'),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(title: 'Account'),
            const SizedBox(height: AppSpacing.spacing4),
            AppCard(
              variant: CardVariant.elevated,
              child: Column(
                children: [
                  _buildSettingsItem(
                    icon: Icons.notifications_outlined,
                    title: 'Notifications',
                    subtitle: 'Manage notification preferences',
                    onTap: () {
                      context.go('/profile/settings/notifications');
                    },
                  ),
                  const Divider(height: AppSpacing.spacing6),
                  _buildSettingsItem(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy',
                    subtitle: 'Privacy and data settings',
                    onTap: () {
                      // Navigate to privacy settings
                    },
                  ),
                  const Divider(height: AppSpacing.spacing6),
                  _buildSettingsItem(
                    icon: Icons.language_outlined,
                    title: 'Language',
                    subtitle: 'App language preferences',
                    onTap: () {
                      // Navigate to language settings
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.spacing6),
            const SectionHeader(title: 'About'),
            const SizedBox(height: AppSpacing.spacing4),
            AppCard(
              variant: CardVariant.elevated,
              child: Column(
                children: [
                  _buildSettingsItem(
                    icon: Icons.info_outline,
                    title: 'App Version',
                    subtitle: '1.0.0',
                    onTap: null,
                  ),
                  const Divider(height: AppSpacing.spacing6),
                  _buildSettingsItem(
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    subtitle: 'Get help and contact support',
                    onTap: () {
                      // Navigate to help
                    },
                  ),
                  const Divider(height: AppSpacing.spacing6),
                  _buildSettingsItem(
                    icon: Icons.description_outlined,
                    title: 'Terms & Conditions',
                    subtitle: 'View terms and conditions',
                    onTap: () {
                      // Navigate to terms
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Semantics(
      label: title,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.symmetric(vertical: AppSpacing.spacing2),
          child: Row(
            children: [
              Icon(icon, color: AppColors.neutral500),
              const SizedBox(width: AppSpacing.spacing4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyM(),
                    ),
                    const SizedBox(height: AppSpacing.spacing1),
                    Text(
                      subtitle,
                      style: AppTypography.caption(),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.neutral500,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

