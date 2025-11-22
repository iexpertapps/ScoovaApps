import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/radius.dart';
import '../../theme/elevation.dart';

/// Card variant enum
enum CardVariant {
  elevated,
  outlined,
  flat,
}

/// Base card component following design system
/// 
/// Props:
/// - child: Widget (required)
/// - variant: CardVariant (default: elevated)
/// - padding: EdgeInsets? (defaults to spacing.4)
/// - onTap: VoidCallback?
/// 
/// Customization:
/// - All spacing, colors, and elevation use design tokens
class AppCard extends StatelessWidget {
  final Widget child;
  final CardVariant variant;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  const AppCard({
    super.key,
    required this.child,
    this.variant = CardVariant.elevated,
    this.padding,
    this.onTap,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final defaultPadding = padding ?? AppSpacing.all(AppSpacing.spacing4);
    final bgColor = backgroundColor ?? AppColors.neutral0;

    Widget cardContent = Container(
      padding: defaultPadding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.all(AppRadius.large),
        border: variant == CardVariant.outlined
            ? Border.all(color: AppColors.neutral200, width: 1)
            : null,
        boxShadow: variant == CardVariant.elevated
            ? AppElevation.elevation1
            : null,
      ),
      child: child,
    );

    if (onTap != null) {
      return Semantics(
        label: 'Card',
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.all(AppRadius.large),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}

/// Example usage widget
class AppCardExample extends StatelessWidget {
  const AppCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Card Examples')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppCard(
              variant: CardVariant.elevated,
              child: Text('Elevated Card'),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            const AppCard(
              variant: CardVariant.outlined,
              child: Text('Outlined Card'),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            const AppCard(
              variant: CardVariant.flat,
              child: Text('Flat Card'),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppCard(
              variant: CardVariant.elevated,
              onTap: () {
                debugPrint('Card tapped');
              },
              child: const Text('Tappable Card'),
            ),
          ],
        ),
      ),
    );
  }
}

