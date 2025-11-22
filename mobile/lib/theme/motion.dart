import 'package:flutter/material.dart';

/// Motion/animation tokens following Scoova Design System v2.5
/// Tokens: motionDefault (250ms), motionSpring (400ms), motionFast (150ms)
class AppMotion {
  AppMotion._();

  // Design System v2.5 Motion Tokens
  // motionDefault: 250ms / easeOutCubic
  static const Duration motionDefault = Duration(milliseconds: 250);
  static const Curve motionDefaultCurve = Curves.easeOutCubic;
  
  // motionSpring: 400ms / elasticOut
  static const Duration motionSpring = Duration(milliseconds: 400);
  static const Curve motionSpringCurve = Curves.elasticOut;
  
  // motionFast: 150ms (for micro-interactions)
  static const Duration motionFast = Duration(milliseconds: 150);

  // Legacy support (backward compatibility)
  static const Duration fast = motionFast;
  static const Duration medium = motionDefault; // Maps to motionDefault
  static const Duration slow = Duration(milliseconds: 500); // Complex animations

  // Easing curves
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve easeOutCubic = motionDefaultCurve;

  /// Get duration by token name
  /// Usage: AppMotion.getDuration('motion.motionDefault')
  /// Supports: motionDefault, motionSpring, motionFast, fast, medium, slow
  static Duration getDuration(String token) {
    final parts = token.split('.');
    if (parts.length != 2) return motionDefault; // Default

    final value = parts[1];
    switch (value) {
      case 'motionDefault':
      case 'default':
        return motionDefault;
      case 'motionSpring':
      case 'spring':
        return motionSpring;
      case 'motionFast':
      case 'fast':
        return motionFast;
      case 'medium':
        return medium;
      case 'slow':
        return slow;
      default:
        return motionDefault;
    }
  }

  /// Get curve by token name
  /// Usage: AppMotion.getCurve('motion.motionDefault')
  /// Supports: motionDefault (easeOutCubic), motionSpring (elasticOut), easeOut, easeInOut
  static Curve getCurve(String token) {
    final parts = token.split('.');
    if (parts.length != 2) return motionDefaultCurve; // Default

    final value = parts[1];
    switch (value) {
      case 'motionDefault':
      case 'default':
        return motionDefaultCurve;
      case 'motionSpring':
      case 'spring':
        return motionSpringCurve;
      case 'easeOut':
        return easeOut;
      case 'easeInOut':
        return easeInOut;
      case 'easeOutCubic':
        return easeOutCubic;
      default:
        return motionDefaultCurve;
    }
  }
}

