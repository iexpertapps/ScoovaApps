import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/radius.dart';
import '../../theme/motion.dart';

/// Custom back button component following Scoova Design System v2.5
/// 
/// Features:
/// - Platform-aware icon (iOS: arrow_back_ios, Android: arrow_back)
/// - Design system tokens for styling
/// - Motion animations (press, release, enter)
/// - 48×48 hit area for accessibility
/// - Proper spacing and corner radius
class AppBackButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Color? iconColor;
  final bool enabled;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.iconColor,
    this.enabled = true,
  });

  @override
  State<AppBackButton> createState() => _AppBackButtonState();
}

class _AppBackButtonState extends State<AppBackButton>
    with TickerProviderStateMixin {
  late AnimationController _pressController;
  late AnimationController _fadeController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    // Press animation controller (for tap feedback)
    _pressController = AnimationController(
      duration: AppMotion.motionFast, // 150ms for press animation
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(
        parent: _pressController,
        curve: AppMotion.motionDefaultCurve,
      ),
    );
    
    // Fade-in and slide animation controller (for enter animation)
    _fadeController = AnimationController(
      duration: AppMotion.motionDefault, // 250ms for enter animation
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOutCubic,
      ),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-0.1, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOutCubic,
      ),
    );
    // Start fade-in animation
    _fadeController.forward();
  }

  @override
  void dispose() {
    _pressController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.enabled || !mounted) return;

    // Use custom callback if provided, otherwise use default navigation
    if (widget.onPressed != null) {
      widget.onPressed!();
    } else {
      // Default: navigate back using GoRouter
      if (context.mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = Platform.isIOS;
    // Use theme-aware color for dark mode support
    final theme = Theme.of(context);
    final defaultIconColor = theme.iconTheme.color ?? 
        (theme.brightness == Brightness.dark 
            ? AppColors.textPrimaryDark 
            : AppColors.textPrimary);
    final iconColor = widget.enabled
        ? (widget.iconColor ?? defaultIconColor)
        : AppColors.neutral500.withOpacity(0.4);

    // Platform-specific icon
    final icon = isIOS
        ? Icons.arrow_back_ios
        : Icons.arrow_back;

    return Semantics(
      label: 'Back',
      button: true,
      enabled: widget.enabled,
      child: GestureDetector(
        onTapDown: widget.enabled ? (_) => _pressController.forward() : null,
        onTapUp: widget.enabled
            ? (_) {
                _pressController.reverse();
                _handleTap();
              }
            : null,
        onTapCancel: widget.enabled ? () => _pressController.reverse() : null,
        child: Container(
          width: AppSpacing.space_48, // 48×48 hit area
          height: AppSpacing.space_48,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.space_12,
            vertical: AppSpacing.space_12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.radius_8),
          ),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

