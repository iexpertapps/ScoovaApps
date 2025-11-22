import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';
import '../../theme/motion.dart';

/// Button variant enum
enum ButtonVariant {
  primary,
  secondary,
  text,
}

/// Button size enum
enum ButtonSize {
  large,
  medium,
  small,
}

/// Reusable button component following design system
/// 
/// Props:
/// - variant: ButtonVariant.primary | .secondary | .text
/// - size: ButtonSize.large | .medium | .small
/// - onPressed: VoidCallback?
/// - isLoading: bool
/// - icon: Widget?
/// - label: String
/// 
/// Customization:
/// - backgroundColor: Override default background color
/// - textColor: Override default text color
/// - padding: Override default padding
/// - borderRadius: Override default border radius
class AppButton extends StatefulWidget {
  final String label;
  final ButtonVariant variant;
  final ButtonSize size;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final EdgeInsets? padding;
  final double? borderRadius;

  const AppButton({
    super.key,
    required this.label,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.medium,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.padding,
    this.borderRadius,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppMotion.motionFast, // 150ms for micro-interactions
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: AppMotion.motionDefaultCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getBackgroundColor() {
    if (widget.backgroundColor != null) return widget.backgroundColor!;
    
    if (widget.onPressed == null || widget.isLoading) {
      return AppColors.neutral200;
    }

    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppColors.primary500;
      case ButtonVariant.secondary:
        return Colors.transparent;
      case ButtonVariant.text:
        return Colors.transparent;
    }
  }

  Color _getTextColor() {
    if (widget.textColor != null) return widget.textColor!;
    
    if (widget.onPressed == null || widget.isLoading) {
      return AppColors.neutral500;
    }

    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppColors.neutral0;
      case ButtonVariant.secondary:
        return AppColors.primary500;
      case ButtonVariant.text:
        return AppColors.primary500;
    }
  }

  Color _getBorderColor() {
    if (widget.onPressed == null || widget.isLoading) {
      return AppColors.neutral200;
    }
    return AppColors.primary500;
  }

  EdgeInsets _getPadding() {
    if (widget.padding != null) return widget.padding!;

    switch (widget.size) {
      case ButtonSize.large:
        return AppSpacing.symmetric(
          horizontal: AppSpacing.spacing6,
          vertical: AppSpacing.spacing4,
        );
      case ButtonSize.medium:
        return AppSpacing.symmetric(
          horizontal: AppSpacing.spacing5,
          vertical: AppSpacing.spacing3,
        );
      case ButtonSize.small:
        return AppSpacing.symmetric(
          horizontal: AppSpacing.spacing4,
          vertical: AppSpacing.spacing2,
        );
    }
  }

  double _getBorderRadius() {
    return widget.borderRadius ?? AppRadius.medium;
  }

  double _getMinHeight() {
    switch (widget.size) {
      case ButtonSize.large:
        return 52.0;
      case ButtonSize.medium:
        return 44.0; // Minimum touch target
      case ButtonSize.small:
        return 36.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = _getBackgroundColor();
    final textColor = _getTextColor();
    final borderColor = _getBorderColor();
    final padding = _getPadding();
    final borderRadius = _getBorderRadius();
    final minHeight = _getMinHeight();

    Widget content = widget.isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                widget.icon!,
                const SizedBox(width: AppSpacing.spacing2),
              ],
              Text(
                widget.label,
                style: AppTypography.button(
                  color: textColor,
                ),
              ),
            ],
          );

    Widget button = Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.all(borderRadius),
        border: widget.variant == ButtonVariant.secondary
            ? Border.all(color: borderColor, width: 1)
            : null,
      ),
      child: Center(child: content),
    );

    if (widget.onPressed == null || widget.isLoading) {
      return button;
    }

    return Semantics(
      label: widget.label,
      button: true,
      enabled: widget.onPressed != null && !widget.isLoading,
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          widget.onPressed?.call();
        },
        onTapCancel: () => _controller.reverse(),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: button,
        ),
      ),
    );
  }
}

/// Example usage widget
class AppButtonExample extends StatelessWidget {
  const AppButtonExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Button Examples')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Primary Buttons
            AppButton(
              label: 'Primary Button',
              variant: ButtonVariant.primary,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppButton(
              label: 'Primary with Icon',
              variant: ButtonVariant.primary,
              icon: const Icon(Icons.add, size: 20),
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppButton(
              label: 'Primary Loading',
              variant: ButtonVariant.primary,
              isLoading: true,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.spacing4),
            const AppButton(
              label: 'Primary Disabled',
              variant: ButtonVariant.primary,
              onPressed: null,
            ),
            const SizedBox(height: AppSpacing.spacing8),
            
            // Secondary Buttons
            AppButton(
              label: 'Secondary Button',
              variant: ButtonVariant.secondary,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.spacing4),
            const AppButton(
              label: 'Secondary Disabled',
              variant: ButtonVariant.secondary,
              onPressed: null,
            ),
            const SizedBox(height: AppSpacing.spacing8),
            
            // Text Buttons
            AppButton(
              label: 'Text Button',
              variant: ButtonVariant.text,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.spacing8),
            
            // Sizes
            AppButton(
              label: 'Large Button',
              variant: ButtonVariant.primary,
              size: ButtonSize.large,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppButton(
              label: 'Small Button',
              variant: ButtonVariant.primary,
              size: ButtonSize.small,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

