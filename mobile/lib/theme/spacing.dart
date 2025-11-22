import 'package:flutter/material.dart';

/// Spacing tokens following Scoova Design System v2.5
/// All spacing values match Design System v2.5: space_0, space_2, space_4, space_8, space_12, space_16, space_20, space_24, space_32, space_40, space_48
class AppSpacing {
  AppSpacing._();

  // Design System v2.5 Spacing Tokens
  static const double space_0 = 0.0;
  static const double space_2 = 2.0;
  static const double space_4 = 4.0;
  static const double space_8 = 8.0;
  static const double space_12 = 12.0;
  static const double space_16 = 16.0;
  static const double space_20 = 20.0;
  static const double space_24 = 24.0;
  static const double space_32 = 32.0;
  static const double space_40 = 40.0;
  static const double space_48 = 48.0;

  // Legacy support (backward compatibility)
  static const double spacing1 = space_4; // 4.0
  static const double spacing2 = space_8; // 8.0
  static const double spacing3 = space_12; // 12.0
  static const double spacing4 = space_16; // 16.0
  static const double spacing5 = space_20; // 20.0
  static const double spacing6 = space_24; // 24.0
  static const double spacing8 = space_32; // 32.0
  static const double spacing10 = space_40; // 40.0
  static const double spacing12 = space_48; // 48.0

  /// Get spacing by token name
  /// Usage: AppSpacing.get('spacing.space_4') or AppSpacing.get('spacing.4')
  /// Supports both Design System v2.5 naming (space_X) and legacy naming (1-12)
  static double get(String token) {
    final parts = token.split('.');
    if (parts.length != 2) return space_16; // Default

    final value = parts[1];
    
    // Design System v2.5 naming
    switch (value) {
      case 'space_0':
      case '0':
        return space_0;
      case 'space_2':
      case '2':
        return space_2;
      case 'space_4':
      case '4':
        return space_4;
      case 'space_8':
      case '8':
        return space_8;
      case 'space_12':
      case '12':
        return space_12;
      case 'space_16':
      case '16':
        return space_16;
      case 'space_20':
      case '20':
        return space_20;
      case 'space_24':
      case '24':
        return space_24;
      case 'space_32':
      case '32':
        return space_32;
      case 'space_40':
      case '40':
        return space_40;
      case 'space_48':
      case '48':
        return space_48;
    }
    
    // Legacy support
    switch (value) {
      case '1':
        return spacing1;
      case '3':
        return spacing3;
      case '5':
        return spacing5;
      case '6':
        return spacing6;
      case '10':
        return spacing10;
      default:
        return space_16; // Default
    }
  }

  /// Helper methods for common EdgeInsets patterns
  static EdgeInsets all(double value) => EdgeInsets.all(value);
  static EdgeInsets symmetric({double? horizontal, double? vertical}) =>
      EdgeInsets.symmetric(
        horizontal: horizontal ?? 0,
        vertical: vertical ?? 0,
      );
  static EdgeInsets only({
    double? top,
    double? bottom,
    double? left,
    double? right,
  }) =>
      EdgeInsets.only(
        top: top ?? 0,
        bottom: bottom ?? 0,
        left: left ?? 0,
        right: right ?? 0,
      );
  
  /// Helper methods for EdgeInsetsDirectional (RTL support)
  static EdgeInsetsDirectional allDirectional(double value) => EdgeInsetsDirectional.all(value);
  static EdgeInsetsDirectional symmetricDirectional({double? horizontal, double? vertical}) =>
      EdgeInsetsDirectional.symmetric(
        horizontal: horizontal ?? 0,
        vertical: vertical ?? 0,
      );
  static EdgeInsetsDirectional onlyDirectional({
    double? top,
    double? bottom,
    double? start,
    double? end,
  }) =>
      EdgeInsetsDirectional.only(
        top: top ?? 0,
        bottom: bottom ?? 0,
        start: start ?? 0,
        end: end ?? 0,
      );
}

