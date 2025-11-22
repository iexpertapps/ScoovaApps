import 'package:flutter/material.dart';

/// App Configuration Entity
/// Represents the complete app configuration from the API
class AppConfig {
  final Map<String, dynamic> brandColors;
  final Map<String, dynamic>? gradients;
  final Map<String, dynamic> typography;
  final Map<String, dynamic> featureFlags;
  final Map<String, dynamic>? stripe;
  final Map<String, dynamic>? apple;
  final Map<String, dynamic>? google;
  final Map<String, dynamic>? firebase;
  final Map<String, dynamic> appVersioning;
  final Map<String, dynamic> urls;
  final Map<String, dynamic> config;

  AppConfig({
    required this.brandColors,
    this.gradients,
    required this.typography,
    required this.featureFlags,
    this.stripe,
    this.apple,
    this.google,
    this.firebase,
    required this.appVersioning,
    required this.urls,
    required this.config,
  });

  /// Get feature flag value
  bool getFeatureFlag(String key, {bool defaultValue = false}) {
    return featureFlags[key] as bool? ?? defaultValue;
  }

  /// Check if reviews are enabled
  bool get reviewsEnabled => getFeatureFlag('enable_reviews', defaultValue: true);

  /// Check if subscriptions are enabled
  bool get subscriptionsEnabled => getFeatureFlag('enable_subscriptions', defaultValue: true);

  /// Check if analytics are enabled
  bool get analyticsEnabled => getFeatureFlag('enable_analytics', defaultValue: true);

  /// Check if push notifications are enabled
  bool get pushNotificationsEnabled => getFeatureFlag('enable_push_notifications', defaultValue: true);

  /// Get Stripe publishable key
  String? get stripePublishableKey {
    return stripe?['publishable_key'] as String?;
  }

  /// Get Stripe price ID for a subscription tier
  String? getStripePriceId(String tier, String billingCycle) {
    final priceIds = stripe?['price_ids'] as Map<String, dynamic>?;
    return priceIds?['${tier}_$billingCycle'] as String?;
  }

  /// Get current app version
  String? get currentVersion {
    return appVersioning['current_version'] as String?;
  }

  /// Get minimum supported version
  String? get minSupportedVersion {
    return appVersioning['min_supported_version'] as String?;
  }

  /// Check if force update is required
  bool get forceUpdate {
    return appVersioning['force_update'] as bool? ?? false;
  }

  /// Get privacy policy URL
  String? get privacyPolicyUrl {
    return urls['privacy_policy_url'] as String?;
  }

  /// Get terms of service URL
  String? get termsUrl {
    return urls['terms_url'] as String?;
  }

  /// Get help center URL
  String? get helpCenterUrl {
    return urls['help_center_url'] as String?;
  }

  /// Get color from hex string with fallback
  /// Parses hex color string (e.g., "#FF385C") to Color
  static Color? parseColor(String? hexString, {Color? fallback}) {
    if (hexString == null || hexString.isEmpty) {
      return fallback;
    }
    
    try {
      // Remove # if present
      String hex = hexString.replaceAll('#', '');
      
      // Handle 6-digit hex
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
      
      // Handle 8-digit hex (with alpha)
      if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } catch (e) {
      // Invalid hex string, return fallback
    }
    
    return fallback;
  }

  /// Get light theme colors
  Map<String, dynamic>? get lightColors {
    return brandColors['light'] as Map<String, dynamic>?;
  }

  /// Get dark theme colors
  Map<String, dynamic>? get darkColors {
    return brandColors['dark'] as Map<String, dynamic>?;
  }

  /// Get color value from theme (light or dark)
  Color? getColor(String key, {bool isDark = false, Color? fallback}) {
    final themeColors = isDark ? darkColors : lightColors;
    if (themeColors == null) return fallback;
    
    final colorValue = themeColors[key] as String?;
    return parseColor(colorValue, fallback: fallback);
  }

  /// Get primary color for theme
  Color? getPrimaryColor({bool isDark = false, Color? fallback}) {
    return getColor('primary', isDark: isDark, fallback: fallback);
  }

  /// Get secondary color for theme
  Color? getSecondaryColor({bool isDark = false, Color? fallback}) {
    return getColor('secondary', isDark: isDark, fallback: fallback);
  }

  /// Get background color for theme
  Color? getBackgroundColor({bool isDark = false, Color? fallback}) {
    return getColor('background', isDark: isDark, fallback: fallback);
  }

  /// Get surface color for theme
  Color? getSurfaceColor({bool isDark = false, Color? fallback}) {
    return getColor('surface', isDark: isDark, fallback: fallback);
  }

  /// Get text primary color for theme
  Color? getTextPrimaryColor({bool isDark = false, Color? fallback}) {
    return getColor('text_primary', isDark: isDark, fallback: fallback);
  }

  /// Get text secondary color for theme
  Color? getTextSecondaryColor({bool isDark = false, Color? fallback}) {
    return getColor('text_secondary', isDark: isDark, fallback: fallback);
  }

  /// Get success color for theme
  Color? getSuccessColor({bool isDark = false, Color? fallback}) {
    return getColor('success', isDark: isDark, fallback: fallback);
  }

  /// Get warning color for theme
  Color? getWarningColor({bool isDark = false, Color? fallback}) {
    return getColor('warning', isDark: isDark, fallback: fallback);
  }

  /// Get error color for theme
  Color? getErrorColor({bool isDark = false, Color? fallback}) {
    return getColor('error', isDark: isDark, fallback: fallback);
  }
}

