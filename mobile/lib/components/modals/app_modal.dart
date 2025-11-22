import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';
import '../../theme/elevation.dart';
import '../../theme/motion.dart';
import '../buttons/app_button.dart';
import '../buttons/icon_button.dart';

/// Modal component following design system
/// iOS: Bottom sheet (slides up), handle bar, swipe to dismiss
/// Android: Material dialog or bottom sheet
/// 
/// Props:
/// - title: String? (optional)
/// - child: Widget (required)
/// - onDismiss: VoidCallback?
/// - showHandle: bool (default: true for bottom sheet)
/// - isBottomSheet: bool (default: true)
/// 
/// Customization:
/// - All styling uses design tokens
class AppModal extends StatelessWidget {
  final String? title;
  final Widget child;
  final VoidCallback? onDismiss;
  final bool showHandle;
  final bool isBottomSheet;

  const AppModal({
    super.key,
    this.title,
    required this.child,
    this.onDismiss,
    this.showHandle = true,
    this.isBottomSheet = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isBottomSheet) {
      return DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.neutral0,
              borderRadius: AppRadius.only(
                topLeft: AppRadius.radius_16,
                topRight: AppRadius.radius_16,
              ),
              boxShadow: AppElevation.elevation3,
            ),
            child: Column(
              children: [
                if (showHandle)
                  Container(
                    margin: AppSpacing.only(top: AppSpacing.space_8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.neutral200,
                      borderRadius: AppRadius.all(AppRadius.radius_full),
                    ),
                  ),
                if (title != null) ...[
                  Padding(
                    padding: AppSpacing.all(AppSpacing.spacing4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title!,
                          style: AppTypography.titleL(),
                        ),
                        if (onDismiss != null)
                          AppIconButton(
                            icon: Icons.close,
                            onPressed: () {
                              Navigator.of(context).pop();
                              onDismiss?.call();
                            },
                          ),
                      ],
                    ),
                  ),
                ],
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: AppSpacing.all(AppSpacing.spacing4),
                    child: child,
                  ),
                ),
              ],
            ),
          );
        },
      );
    } else {
      // Dialog style
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.all(AppRadius.radius_16),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null) ...[
                Padding(
                  padding: AppSpacing.all(AppSpacing.spacing4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title!,
                        style: AppTypography.titleL(),
                      ),
                      if (onDismiss != null)
                        AppIconButton(
                          icon: Icons.close,
                          onPressed: () {
                            Navigator.of(context).pop();
                            onDismiss?.call();
                          },
                        ),
                    ],
                  ),
                ),
              ],
              Flexible(
                child: SingleChildScrollView(
                  padding: AppSpacing.all(AppSpacing.spacing4),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  /// Show modal as bottom sheet with blur overlay and fade+slideUp animation
  static Future<T?> showBottomSheet<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    VoidCallback? onDismiss,
    bool showHandle = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AnimatedModalWrapper(
        child: AppModal(
          title: title,
          onDismiss: onDismiss,
          showHandle: showHandle,
          isBottomSheet: true,
          child: child,
        ),
      ),
    );
  }

  /// Show modal as dialog with blur overlay and fade animation
  static Future<T?> showAsDialog<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    VoidCallback? onDismiss,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      transitionDuration: AppMotion.motionDefault, // 250ms fade
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      pageBuilder: (context, animation, secondaryAnimation) {
        return AppModal(
          title: title,
          onDismiss: onDismiss,
          isBottomSheet: false,
          child: child,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        // Blur overlay
        final fadeAnimation = CurvedAnimation(
          parent: animation,
          curve: AppMotion.motionDefaultCurve,
        );
        
        return Stack(
          children: [
            // Blur overlay background
            FadeTransition(
              opacity: fadeAnimation,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.transparent),
              ),
            ),
            // Dialog content with fade
            FadeTransition(
              opacity: fadeAnimation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.9, end: 1.0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: AppMotion.motionDefaultCurve,
                  ),
                ),
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Confirmation dialog component
class AppConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.onConfirm,
    this.onCancel,
  });

  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AppConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppModal(
      title: title,
      isBottomSheet: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            style: AppTypography.bodyM(),
          ),
          const SizedBox(height: AppSpacing.spacing6),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: cancelText,
                  variant: ButtonVariant.secondary,
                  onPressed: () {
                    Navigator.of(context).pop(false);
                    onCancel?.call();
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              Expanded(
                child: AppButton(
                  label: confirmText,
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    Navigator.of(context).pop(true);
                    onConfirm?.call();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Animated wrapper for modal content with blur overlay
class _AnimatedModalWrapper extends StatefulWidget {
  final Widget child;

  const _AnimatedModalWrapper({required this.child});

  @override
  State<_AnimatedModalWrapper> createState() => _AnimatedModalWrapperState();
}

class _AnimatedModalWrapperState extends State<_AnimatedModalWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppMotion.motionDefault,
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.motionDefaultCurve,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppMotion.motionDefaultCurve,
    ));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Blur overlay background
        FadeTransition(
          opacity: _fadeAnimation,
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
        ),
        // Modal content with slide up
        SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

/// Example usage widget
class AppModalExample extends StatelessWidget {
  const AppModalExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modal Examples')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppButton(
              label: 'Show Bottom Sheet',
              onPressed: () {
                AppModal.showBottomSheet(
                  context: context,
                  title: 'Bottom Sheet',
                  child: const Text('This is a bottom sheet modal'),
                );
              },
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppButton(
              label: 'Show Dialog',
              onPressed: () {
                AppModal.showAsDialog(
                  context: context,
                  title: 'Dialog',
                  child: const Text('This is a dialog modal'),
                );
              },
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppButton(
              label: 'Show Confirm Dialog',
              onPressed: () {
                AppConfirmDialog.show(
                  context: context,
                  title: 'Confirm Action',
                  message: 'Are you sure you want to proceed?',
                ).then((confirmed) {
                  debugPrint('Confirmed: $confirmed');
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

