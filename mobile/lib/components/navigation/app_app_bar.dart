import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';
import '../../theme/spacing.dart';
import '../buttons/icon_button.dart';
import '../navigation/back_button.dart';
import '../../../core/utils/navigation_helper.dart';

/// Custom AppBar component following design system v2.5
///
/// Props:
/// - title: String (required)
/// - actions: List<Widget>?
/// - leading: Widget?
/// - automaticallyImplyLeading: bool? (null = auto-detect, true/false = override)
/// - backgroundColor: Color?
/// - hideBackButton: bool? (convenience parameter to hide back button)
/// - forceShowBackButton: bool? (force show back button even on root routes - not recommended)
/// - forceHideBackButton: bool? (force hide back button)
///
/// Customization:
/// - All styling uses design tokens
/// - Follows platform conventions (iOS CupertinoNavigationBar, Android Material AppBar)
/// - Auto-detects root vs child routes for back button visibility
///
/// Fix: Enhanced to intelligently handle back button visibility based on route context.
/// Prevents back button from appearing on root screens and ensures proper navigation behavior.
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool? automaticallyImplyLeading;
  final Color? backgroundColor;
  final bool? hideBackButton;
  final bool? forceShowBackButton;
  final bool? forceHideBackButton;

  const AppAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading,
    this.hideBackButton,
    this.backgroundColor,
    this.forceShowBackButton,
    this.forceHideBackButton,
  });

  @override
  Widget build(BuildContext context) {
    final isIOS = Platform.isIOS;

    // Auto-detect if back button should be shown
    // Fix: Uses ModalRoute.canPop as primary check, with NavigationHelper as fallback
    // This ensures back button only appears when navigation is possible
    bool shouldShowBack;
    if (hideBackButton == true || forceHideBackButton == true) {
      // Explicitly hide back button
      shouldShowBack = false;
    } else if (automaticallyImplyLeading != null) {
      // Explicit override
      shouldShowBack = automaticallyImplyLeading!;
    } else if (forceShowBackButton == true) {
      // Force show (but still check if it's a root route)
      try {
        final isRoot = NavigationHelper.isRootRoute(
          NavigationHelper.getCurrentRoutePath(context) ?? '',
        );
        shouldShowBack = !isRoot; // Never show on root routes even if forced
      } catch (e) {
        // If navigation helper fails, default to showing back button if forced
        shouldShowBack = true;
      }
    } else {
      // Auto-detect: check if route can pop (has navigation history)
      final canPop = ModalRoute.of(context)?.canPop ?? false;
      // Also check NavigationHelper for root route detection
      try {
        final isRoot = NavigationHelper.isRootRoute(
          NavigationHelper.getCurrentRoutePath(context) ?? '',
        );
        // Show back button only if can pop and not a root route
        shouldShowBack = canPop && !isRoot;
      } catch (e) {
        // If navigation helper fails, fall back to canPop check only
        shouldShowBack = canPop;
      }
    }

    // Determine leading widget
    Widget? leadingWidget = leading;
    if (leadingWidget == null && shouldShowBack) {
      // Use custom back button with design system tokens
      leadingWidget = const AppBackButton();
    }

    // Use theme-aware background color for dark mode support
    final theme = Theme.of(context);
    final defaultBackgroundColor = backgroundColor ??
        theme.appBarTheme.backgroundColor ??
        (theme.brightness == Brightness.dark
            ? AppColors.surfacePrimaryDark
            : AppColors.surfacePrimary);

    if (isIOS) {
      // iOS: Use CupertinoNavigationBar
      return CupertinoNavigationBar(
        middle: Text(
          title,
          style: AppTypography.h4(),
        ),
        backgroundColor: defaultBackgroundColor,
        leading: shouldShowBack ? leadingWidget : null,
        // Fix: Actions are properly handled by CupertinoNavigationBar
        // Row with mainAxisSize.min ensures proper alignment
        // No manual spacing needed - CupertinoNavigationBar handles spacing automatically
        trailing: actions != null && actions!.isNotEmpty
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: actions!,
              )
            : null,
        border: null, // Remove border for cleaner look
        transitionBetweenRoutes: true,
        automaticallyImplyLeading: false, // We handle leading manually
      );
    } else {
      // Android: Use Material AppBar
      // Use theme-aware colors for dark mode support
      final iconColor = theme.iconTheme.color ??
          (theme.brightness == Brightness.dark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimary);

      return AppBar(
        title: Text(
          title,
          style: AppTypography.h4(),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: defaultBackgroundColor,
        elevation: 0,
        leading: leadingWidget,
        automaticallyImplyLeading: shouldShowBack,
        // Fix: Actions are properly handled by Material AppBar
        // No manual spacing needed - AppBar handles spacing automatically
        // This prevents layout shifting when icons are added/removed
        actions: actions,
        iconTheme: IconThemeData(color: iconColor),
        // Fix: Ensure proper spacing between leading icon and title
        // Follows DS v2.5 spacing tokens (4-6 spacing range)
        titleSpacing: AppSpacing.space_4,
        // Fix: Prevent title from being clipped when actions are present
        centerTitle: false,
      );
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Example usage widget
class AppAppBarExample extends StatelessWidget {
  const AppAppBarExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Example AppBar',
        actions: [
          AppIconButton(
            icon: Icons.search,
            onPressed: () {},
          ),
          AppIconButton(
            icon: Icons.more_vert,
            onPressed: () {},
          ),
        ],
      ),
      body: const Center(child: Text('AppBar Example')),
    );
  }
}
