import 'package:flutter/material.dart';

/// Border radius tokens following Scoova Design System v2.5
/// Tokens: radius_0, radius_4, radius_8, radius_12, radius_16, radius_24
class AppRadius {
  AppRadius._();

  // Design System v2.5 Radius Tokens
  static const double radius_0 = 0.0;
  static const double radius_4 = 4.0;
  static const double radius_8 = 8.0;
  static const double radius_12 = 12.0;
  static const double radius_16 = 16.0;
  static const double radius_24 = 24.0;
  static const double radius_full = 9999.0; // Pills, avatars (not in DS v2.5 but needed)

  // Legacy support (backward compatibility)
  static const double small = radius_4;
  static const double medium = radius_8;
  static const double large = radius_12;
  static const double xlarge = radius_16;
  static const double full = radius_full;

  /// Get radius by token name
  /// Usage: AppRadius.get('radius.radius_8') or AppRadius.get('radius.8')
  /// Supports both Design System v2.5 naming (radius_X) and legacy naming (small, medium, large, xlarge, full)
  static double get(String token) {
    final parts = token.split('.');
    if (parts.length != 2) return radius_8; // Default

    final value = parts[1];
    
    // Design System v2.5 naming
    switch (value) {
      case 'radius_0':
      case '0':
        return radius_0;
      case 'radius_4':
      case '4':
        return radius_4;
      case 'radius_8':
      case '8':
        return radius_8;
      case 'radius_12':
      case '12':
        return radius_12;
      case 'radius_16':
      case '16':
        return radius_16;
      case 'radius_24':
      case '24':
        return radius_24;
      case 'radius_full':
      case 'full':
        return radius_full;
    }
    
    // Legacy support
    switch (value) {
      case 'small':
        return small;
      case 'medium':
        return medium;
      case 'large':
        return large;
      case 'xlarge':
        return xlarge;
      case 'full':
        return full;
      default:
        return radius_8; // Default
    }
  }

  /// Helper methods for BorderRadius
  static BorderRadius all(double value) => BorderRadius.circular(value);
  static BorderRadius only({
    double? topLeft,
    double? topRight,
    double? bottomLeft,
    double? bottomRight,
  }) =>
      BorderRadius.only(
        topLeft: Radius.circular(topLeft ?? 0),
        topRight: Radius.circular(topRight ?? 0),
        bottomLeft: Radius.circular(bottomLeft ?? 0),
        bottomRight: Radius.circular(bottomRight ?? 0),
      );
}

