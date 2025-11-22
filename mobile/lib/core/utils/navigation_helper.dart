import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Navigation helper utilities for determining back button visibility
/// and route hierarchy
class NavigationHelper {
  NavigationHelper._();

  /// Root routes that should never show a back button
  /// These are entry points or main navigation destinations
  static const Set<String> _rootRoutes = {
    '/onboarding',
    '/login',
    '/register',
    '/forgot-password',
    '/reset-password',
    '/dashboard', // Main entry point after login
    // Note: /schools, /people, /search are navigated from dashboard, so they should show back button
    '/surveys',
    '/subscription',
    '/admin',
    '/profile',
    '/notifications',
    '/following',
  };

  /// Check if a route path is a root route
  /// Root routes should not show a back button
  static bool isRootRoute(String path) {
    // Normalize path (remove query parameters and trailing slashes)
    final normalizedPath = path.split('?').first.split('#').first;
    final cleanPath = normalizedPath.endsWith('/') && normalizedPath.length > 1
        ? normalizedPath.substring(0, normalizedPath.length - 1)
        : normalizedPath;

    // Check exact match
    if (_rootRoutes.contains(cleanPath)) {
      return true;
    }

    // Check if path is exactly '/' or empty
    if (cleanPath == '/' || cleanPath.isEmpty) {
      return true;
    }

    return false;
  }

  /// Check if the Navigator can pop (has a route to go back to)
  ///
  /// Fix: Uses both Navigator.canPop and ModalRoute.canPop for reliability.
  /// This prevents "Could not find the correct Provider" errors by ensuring
  /// we check navigation state before accessing context.
  static bool canPop(BuildContext context) {
    // First check ModalRoute (more reliable for GoRouter)
    final route = ModalRoute.of(context);
    if (route != null) {
      return route.canPop;
    }
    // Fallback to Navigator.canPop
    return Navigator.canPop(context);
  }

  /// Determine if back button should appear based on context and route
  ///
  /// Rules:
  /// - Root routes: never show back button
  /// - If Navigator can't pop: don't show back button
  /// - Child routes: show back button if Navigator can pop
  static bool shouldShowBackButton(
    BuildContext context, {
    String? routePath,
    bool? forceShow,
    bool? forceHide,
  }) {
    // Force hide takes precedence
    if (forceHide == true) {
      return false;
    }

    // Force show takes precedence (unless it's a root route)
    if (forceShow == true) {
      final path = routePath ?? _getCurrentRoutePath(context);
      if (path != null && isRootRoute(path)) {
        return false; // Never show on root routes even if forced
      }
      return true;
    }

    // Check if it's a root route
    final path = routePath ?? _getCurrentRoutePath(context);
    if (path != null && isRootRoute(path)) {
      return false;
    }

    // Check if Navigator can pop
    if (!canPop(context)) {
      return false;
    }

    // Default: show back button for child routes that can pop
    return true;
  }

  /// Get current route path from GoRouter context
  static String? _getCurrentRoutePath(BuildContext context) {
    try {
      final router = GoRouter.of(context);
      return router.routerDelegate.currentConfiguration.uri.path;
    } catch (e) {
      // If GoRouter is not available, try to get from Navigator
      final route = ModalRoute.of(context);
      if (route != null) {
        final settings = route.settings;
        if (settings.name != null) {
          return settings.name;
        }
      }
      return null;
    }
  }

  /// Get current route path (public method)
  static String? getCurrentRoutePath(BuildContext context) {
    return _getCurrentRoutePath(context);
  }
}
