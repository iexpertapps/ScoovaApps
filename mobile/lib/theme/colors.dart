import 'package:flutter/material.dart';

/// Design token-based color system following Scoova Design System v2.5
/// Fallback colors from Scoova_Design_System_Flutter_v2_5.md
/// All colors reference tokens - never use hex values directly
/// 
/// Color hierarchy:
/// 1. AppConfig brand colors (from backend) - via DynamicTheme
/// 2. Design System v2.5 colors (this file) - fallback when AppConfig unavailable
class AppColors {
  AppColors._();

  // Primary Colors (Coral Accent - from Design System v2.5)
  // accentCoral500: Primary CTA
  static const Color primary500 = Color(0xFFFF385C); // accentCoral500 (light)
  // accentCoral400: Pressed state
  static const Color primary400 = Color(0xFFFF5A76); // accentCoral400 (light)
  // Dark mode variants
  static const Color primary500Dark = Color(0xFFFF647A); // accentCoral500 (dark)
  static const Color primary400Dark = Color(0xFFFF7B8E); // accentCoral400 (dark)

  // Surface Colors (from Design System v2.5)
  // surfacePrimary: Background
  static const Color surfacePrimary = Color(0xFFFFFFFF); // surfacePrimary (light)
  static const Color surfacePrimaryDark = Color(0xFF111111); // surfacePrimary (dark)

  // Text Colors (from Design System v2.5)
  // textPrimary: Headlines
  static const Color textPrimary = Color(0xFF111111); // textPrimary (light)
  static const Color textPrimaryDark = Color(0xFFFAFAFA); // textPrimary (dark)

  // Neutral Colors (for borders, dividers, secondary text)
  static const Color neutral100 = Color(0xFFF5F5F5);
  static const Color neutral200 = Color(0xFFE5E5E5); // Borders, dividers
  static const Color neutral300 = Color(0xFFD4D4D4); // Light borders, disabled
  static const Color neutral500 = Color(0xFF737373); // Secondary text
  static const Color neutral800 = Color(0xFF262626); // Primary text (fallback)

  // Semantic Colors (from Design System v2.5)
  // success: Success states
  static const Color success500 = Color(0xFF00A884); // success (light)
  static const Color success500Dark = Color(0xFF4ADEB8); // success (dark)
  
  // Error and Warning (maintained for consistency)
  static const Color error500 = Color(0xFFEF4444); // Errors, destructive actions
  static const Color warning500 = Color(0xFFF59E0B); // Warnings

  // Extended Color Palette (for future use)
  static const Color info500 = Color(0xFF3B82F6);
  
  // Legacy aliases for backward compatibility
  static const Color primary50 = Color(0xFFFFF0F2); // Light coral tint
  static const Color primary100 = Color(0xFFFFE0E4); // Lighter coral tint
  static const Color primary600 = Color(0xFFE91E63); // Deeper coral
  static const Color primary700 = Color(0xFFC2185B); // Darker coral
  static const Color neutral0 = surfacePrimary; // Alias for surfacePrimary

  /// Get color by token name
  /// Usage: AppColors.get('primary.500')
  /// Supports Design System v2.5 tokens: primary, surface, text, success, error, warning
  static Color? get(String token) {
    final parts = token.split('.');
    if (parts.length != 2) return null;

    final category = parts[0];
    final shade = parts[1];

    switch (category) {
      case 'primary':
        switch (shade) {
          case '50':
            return primary50;
          case '100':
            return primary100;
          case '400':
            return primary400;
          case '500':
            return primary500;
          case '600':
            return primary600;
          case '700':
            return primary700;
        }
        break;
      case 'neutral':
        switch (shade) {
          case '0':
            return neutral0;
          case '100':
            return neutral100;
          case '200':
            return neutral200;
          case '300':
            return neutral300;
          case '500':
            return neutral500;
          case '800':
            return neutral800;
        }
        break;
      case 'surface':
        // Design System v2.5: surfacePrimary
        if (shade == 'primary') return surfacePrimary;
        break;
      case 'text':
        // Design System v2.5: textPrimary
        if (shade == 'primary') return textPrimary;
        break;
      case 'error':
        if (shade == '500') return error500;
        break;
      case 'success':
        if (shade == '500') return success500;
        break;
      case 'warning':
        if (shade == '500') return warning500;
        break;
    }
    return null;
  }

  /// Get color by token name with theme mode support
  /// Usage: AppColors.getForTheme('primary.500', isDark: true)
  /// Returns dark mode variant when available, otherwise light mode
  static Color? getForTheme(String token, {bool isDark = false}) {
    if (!isDark) return get(token);
    
    // Handle dark mode variants
    final parts = token.split('.');
    if (parts.length != 2) return null;

    final category = parts[0];
    final shade = parts[1];

    switch (category) {
      case 'primary':
        switch (shade) {
          case '400':
            return primary400Dark;
          case '500':
            return primary500Dark;
          default:
            return get(token); // Fallback to light mode for other shades
        }
      case 'surface':
        if (shade == 'primary') return surfacePrimaryDark;
        break;
      case 'text':
        if (shade == 'primary') return textPrimaryDark;
        break;
      case 'success':
        if (shade == '500') return success500Dark;
        break;
    }
    
    // Fallback to light mode if no dark variant
    return get(token);
  }
}

