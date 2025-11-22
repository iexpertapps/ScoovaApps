import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../buttons/app_button.dart';

/// Empty state component following design system
/// Anatomy: Illustration, title, description, CTA button
/// 
/// Props:
/// - illustration: Widget? (optional illustration/icon)
/// - title: String (required)
/// - description: String? (optional)
/// - ctaLabel: String? (optional CTA button label)
/// - onCta: VoidCallback? (CTA button callback)
/// 
/// Customization:
/// - All styling uses design tokens
class AppEmptyState extends StatelessWidget {
  final Widget? illustration;
  final String title;
  final String? description;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const AppEmptyState({
    super.key,
    this.illustration,
    required this.title,
    this.description,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.all(AppSpacing.spacing8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (illustration != null) ...[
              illustration!,
              const SizedBox(height: AppSpacing.spacing6),
            ] else ...[
              const Icon(
                Icons.inbox_outlined,
                size: 64,
                color: AppColors.neutral500,
              ),
              const SizedBox(height: AppSpacing.spacing6),
            ],
            Text(
              title,
              style: AppTypography.h4(),
              textAlign: TextAlign.center,
            ),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.spacing4),
              Text(
                description!,
                style: AppTypography.bodyM(color: AppColors.neutral500),
                textAlign: TextAlign.center,
              ),
            ],
            if (ctaLabel != null && onCta != null) ...[
              const SizedBox(height: AppSpacing.spacing6),
              AppButton(
                label: ctaLabel!,
                variant: ButtonVariant.primary,
                onPressed: onCta,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// EmptyState widget for backward compatibility
class EmptyState extends StatelessWidget {
  final String title;
  final String? message;
  final Widget? illustration;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.illustration,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      title: title,
      description: message,
      illustration: illustration,
      ctaLabel: ctaLabel,
      onCta: onCta,
    );
  }
}

/// Example usage widget
class AppEmptyStateExample extends StatelessWidget {
  const AppEmptyStateExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Empty State Examples')),
      body: Column(
        children: [
          Expanded(
            child: AppEmptyState(
              title: 'No reviews yet',
              description: 'Be the first to review this school',
              ctaLabel: 'Write Review',
              onCta: () {
                debugPrint('CTA pressed');
              },
            ),
          ),
          const Expanded(
            child: AppEmptyState(
              illustration: Icon(
                Icons.search_off,
                size: 64,
                color: AppColors.neutral500,
              ),
              title: 'No results found',
              description: 'Try adjusting your search filters',
            ),
          ),
        ],
      ),
    );
  }
}

