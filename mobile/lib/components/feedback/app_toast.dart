import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';

/// Toast/Snackbar component following design system
/// iOS: Toast (top/bottom, auto-dismiss)
/// Android: Snackbar (bottom, action button)
///
/// Props:
/// - message: String (required)
/// - actionLabel: String? (optional action button)
/// - onAction: VoidCallback? (action button callback)
/// - duration: Duration? (default: 2-3 seconds)
///
/// Customization:
/// - All styling uses design tokens
class AppToast {
  /// Show toast at bottom (Android-style Snackbar)
  static void showBottom({
    required BuildContext context,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTypography.bodyM(color: AppColors.neutral0),
        ),
        backgroundColor: AppColors.neutral800.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.fixed,
        duration: duration ?? const Duration(seconds: 3), // 3 seconds default
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: AppColors.primary500,
                onPressed: onAction,
              )
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.all(AppRadius.radius_8),
        ),
        margin: AppSpacing.all(AppSpacing.space_16),
      ),
    );
  }

  /// Show toast at top (iOS-style Toast)
  static void showTop({
    required BuildContext context,
    required String message,
    Duration? duration,
  }) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + AppSpacing.space_16,
        left: AppSpacing.space_16,
        right: AppSpacing.space_16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: AppSpacing.symmetric(
              horizontal: AppSpacing.space_16,
              vertical: AppSpacing.space_12,
            ),
            decoration: BoxDecoration(
              color: AppColors.neutral800.withValues(alpha: 0.9),
              borderRadius: AppRadius.all(AppRadius.radius_8),
            ),
            child: Text(
              message,
              style: AppTypography.bodyM(color: AppColors.neutral0),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(duration ?? const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }
}

/// Example usage widget
class AppToastExample extends StatelessWidget {
  const AppToastExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Toast Examples')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                AppToast.showBottom(
                  context: context,
                  message: 'This is a bottom toast',
                );
              },
              child: const Text('Show Bottom Toast'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                AppToast.showTop(
                  context: context,
                  message: 'This is a top toast',
                );
              },
              child: const Text('Show Top Toast'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                AppToast.showBottom(
                  context: context,
                  message: 'Toast with action',
                  actionLabel: 'Undo',
                  onAction: () {
                    debugPrint('Action pressed');
                  },
                );
              },
              child: const Text('Show Toast with Action'),
            ),
          ],
        ),
      ),
    );
  }
}
