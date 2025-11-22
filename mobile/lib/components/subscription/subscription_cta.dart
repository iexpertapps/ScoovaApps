import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';
import '../buttons/app_button.dart';

/// Subscription CTA component following design system
/// Used in locked content overlays to prompt subscription
/// 
/// Props:
/// - title: String? (optional custom title)
/// - description: String? (optional custom description)
/// - onSubscribe: VoidCallback? (required subscription action)
/// - onViewPlans: VoidCallback? (optional view plans action)
/// 
/// Customization:
/// - All styling uses design tokens
class SubscriptionCTA extends StatelessWidget {
  final String? title;
  final String? description;
  final VoidCallback? onSubscribe;
  final VoidCallback? onViewPlans;

  const SubscriptionCTA({
    super.key,
    this.title,
    this.description,
    this.onSubscribe,
    this.onViewPlans,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.all(AppSpacing.spacing6),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: AppRadius.all(AppRadius.large),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.lock,
            size: 48,
            color: AppColors.primary500,
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            title ?? 'Subscribe to unlock',
            style: AppTypography.h4(),
            textAlign: TextAlign.center,
          ),
          if (description != null) ...[
            const SizedBox(height: AppSpacing.spacing2),
            Text(
              description!,
              style: AppTypography.bodyM(color: AppColors.neutral500),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.spacing6),
          if (onSubscribe != null)
            AppButton(
              label: 'Subscribe Now',
              variant: ButtonVariant.primary,
              onPressed: onSubscribe,
            ),
          if (onViewPlans != null) ...[
            const SizedBox(height: AppSpacing.spacing2),
            TextButton(
              onPressed: onViewPlans,
              child: Text(
                'View Plans',
                style: AppTypography.bodyM(
                  color: AppColors.primary500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Example usage widget
class SubscriptionCTAExample extends StatelessWidget {
  const SubscriptionCTAExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription CTA Example')),
      body: Center(
        child: SubscriptionCTA(
          title: 'Subscribe to view full review',
          description: 'Get access to all reviews and premium features',
          onSubscribe: () {
            debugPrint('Subscribe pressed');
          },
          onViewPlans: () {
            debugPrint('View plans pressed');
          },
        ),
      ),
    );
  }
}

