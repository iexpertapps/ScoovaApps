import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/radius.dart';
import '../../theme/motion.dart';

/// Icon button component following design system
/// 
/// Props:
/// - icon: IconData (required)
/// - onPressed: VoidCallback?
/// - size: double (default: 44.0 for minimum touch target)
/// - backgroundColor: Color?
/// - iconColor: Color?
/// 
/// Customization:
/// - All colors and sizes can be overridden
class AppIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;
  final String? tooltip;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 44.0, // Minimum touch target
    this.backgroundColor,
    this.iconColor,
    this.tooltip,
  });

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton>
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: AppMotion.motionDefaultCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.backgroundColor ?? Colors.transparent;
    final iconColor = widget.iconColor ?? AppColors.neutral800;

    Widget button = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.all(AppRadius.radius_full),
      ),
      child: Icon(
        widget.icon,
        color: iconColor,
        size: 24,
      ),
    );

    if (widget.onPressed == null) {
      return Opacity(
        opacity: 0.5,
        child: button,
      );
    }

    Widget interactiveButton = Semantics(
      label: widget.tooltip ?? 'Icon button',
      button: true,
      enabled: widget.onPressed != null,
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

    if (widget.tooltip != null) {
      return Tooltip(
        message: widget.tooltip!,
        child: interactiveButton,
      );
    }

    return interactiveButton;
  }
}

/// Example usage widget
class AppIconButtonExample extends StatelessWidget {
  const AppIconButtonExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Icon Button Examples')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIconButton(
              icon: Icons.favorite,
              onPressed: () {},
              tooltip: 'Like',
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppIconButton(
              icon: Icons.share,
              onPressed: () {},
              backgroundColor: AppColors.primary100,
              iconColor: AppColors.primary500,
            ),
            const SizedBox(height: AppSpacing.spacing4),
            const AppIconButton(
              icon: Icons.more_vert,
              onPressed: null, // Disabled
            ),
          ],
        ),
      ),
    );
  }
}

