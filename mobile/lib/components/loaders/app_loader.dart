import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';

/// Loader component following design system
///
/// Props:
/// - size: double (default: 24.0)
/// - color: Color? (default: primary500)
///
/// Customization:
/// - Size and color can be customized
class AppLoader extends StatelessWidget {
  final double size;
  final Color? color;

  const AppLoader({
    super.key,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          color ?? AppColors.primary500,
        ),
      ),
    );
  }
}

/// Full screen loader overlay
class AppFullScreenLoader extends StatelessWidget {
  final String? message;

  const AppFullScreenLoader({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.neutral0.withValues(alpha: 0.8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLoader(size: 48),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.spacing4),
              Text(
                message!,
                style: AppTypography.bodyM(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Example usage widget
class AppLoaderExample extends StatelessWidget {
  const AppLoaderExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loader Examples')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppLoader(),
            SizedBox(height: 32),
            AppLoader(size: 48),
            SizedBox(height: 32),
            AppLoader(size: 32, color: AppColors.success500),
            SizedBox(height: 32),
            AppFullScreenLoader(message: 'Loading...'),
          ],
        ),
      ),
    );
  }
}
