import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/badges/app_badge.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';

class SubscriptionSuccessScreen extends StatelessWidget {
  const SubscriptionSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Success',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Subscription success is a root route, so back button will be hidden automatically
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.spacing8),
            const Icon(
              Icons.check_circle,
              size: 80,
              color: AppColors.success500,
            ),
            const SizedBox(height: AppSpacing.spacing6),
            Text(
              'Subscription Successful!',
              style: AppTypography.displayXL(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              'Your subscription has been activated. You now have access to all premium features.',
              style: AppTypography.bodyM(color: AppColors.neutral500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.spacing8),
            AppCard(
              variant: CardVariant.elevated,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subscription Status',
                        style: AppTypography.titleL(),
                      ),
                      const AppBadge(
                        label: 'Active',
                        variant: BadgeVariant.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    'You can now access all premium features including:',
                    style: AppTypography.bodyM(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  _buildFeatureItem('Unlimited reviews'),
                  _buildFeatureItem('Advanced search filters'),
                  _buildFeatureItem('Priority support'),
                  _buildFeatureItem('Analytics dashboard'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.spacing8),
            AppButton(
              label: 'Get Started',
              variant: ButtonVariant.primary,
              onPressed: () {
                context.go('/dashboard');
              },
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppButton(
              label: 'View Subscription',
              variant: ButtonVariant.secondary,
              onPressed: () {
                context.go('/subscription');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacing2),
      child: Row(
        children: [
          const Icon(
            Icons.check,
            size: 20,
            color: AppColors.success500,
          ),
          const SizedBox(width: AppSpacing.spacing2),
          Text(
            feature,
            style: AppTypography.bodyM(),
          ),
        ],
      ),
    );
  }
}

