import 'package:flutter/material.dart';

/// Elevation/shadow tokens following design system
/// iOS: BoxShadow, Android: Material elevation
class AppElevation {
  AppElevation._();

  /// Elevation 1 - Cards
  /// iOS: 0 1 3 rgba(0,0,0,0.12)
  /// Android: 2dp
  static List<BoxShadow> get elevation1 => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          offset: const Offset(0, 1),
          blurRadius: 3,
          spreadRadius: 0,
        ),
      ];

  /// Elevation 2 - Elevated cards
  /// iOS: 0 3 6 rgba(0,0,0,0.16)
  /// Android: 4dp
  static List<BoxShadow> get elevation2 => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.16),
          offset: const Offset(0, 3),
          blurRadius: 6,
          spreadRadius: 0,
        ),
      ];

  /// Elevation 3 - Modals
  /// iOS: 0 10 20 rgba(0,0,0,0.19)
  /// Android: 8dp
  static List<BoxShadow> get elevation3 => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.19),
          offset: const Offset(0, 10),
          blurRadius: 20,
          spreadRadius: 0,
        ),
      ];

  /// Get elevation by token name
  /// Usage: AppElevation.get('elevation.1')
  static List<BoxShadow> get(String token) {
    final parts = token.split('.');
    if (parts.length != 2) return elevation1; // Default

    final value = parts[1];
    switch (value) {
      case '1':
        return elevation1;
      case '2':
        return elevation2;
      case '3':
        return elevation3;
      default:
        return elevation1;
    }
  }

  /// Material elevation for Android (dp)
  static double getMaterialElevation(String token) {
    final parts = token.split('.');
    if (parts.length != 2) return 2.0; // Default

    final value = parts[1];
    switch (value) {
      case '1':
        return 2.0;
      case '2':
        return 4.0;
      case '3':
        return 8.0;
      default:
        return 2.0;
    }
  }
}
