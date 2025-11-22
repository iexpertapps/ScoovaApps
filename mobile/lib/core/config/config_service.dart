import '../../features/app_config/domain/entities/app_config.dart';
import 'react_config_resolver.dart';

/// Centralized config service that provides access to resolved configuration
/// Uses ReAct pattern to merge API + MD design system
/// 
/// Error Handling: Never throws - always returns valid config even if API fails
class ConfigService {
  ConfigService._();

  static AppConfig? _currentConfig;
  static ResolvedConfig? _cachedResolvedConfig;

  /// Update the current AppConfig and invalidate cache
  /// Should be called when AppConfig is loaded or refreshed
  static void updateConfig(AppConfig? config) {
    _currentConfig = config;
    _cachedResolvedConfig = null; // Invalidate cache
  }

  /// Get the current AppConfig (raw API response)
  static AppConfig? get currentConfig => _currentConfig;

  /// Get resolved configuration (API + MD merge)
  /// Always returns a valid config - never null
  /// Uses cached result if config hasn't changed
  static ResolvedConfig getResolvedConfig() {
    // Return cached if available and config hasn't changed
    if (_cachedResolvedConfig != null) {
      return _cachedResolvedConfig!;
    }

    // Resolve using ReAct pattern
    // This will always return a valid config, even if API config is null
    try {
      _cachedResolvedConfig = ReActConfigResolver.resolve(_currentConfig);
      return _cachedResolvedConfig!;
    } catch (e) {
      // Log error internally but continue with fallback
      // This ensures UI never breaks
      // In production, you might want to log to crash reporting service
      // ignore: avoid_print
      print('ConfigService: Error resolving config, using fallback: $e');
      
      // Return resolved config with null API (will use MD fallback)
      _cachedResolvedConfig = ReActConfigResolver.resolve(null);
      return _cachedResolvedConfig!;
    }
  }

  /// Get resolved colors (light or dark)
  static ResolvedColors getColors() {
    return getResolvedConfig().colors;
  }

  /// Get resolved typography
  static ResolvedTypography getTypography() {
    return getResolvedConfig().typography;
  }

  /// Get resolved Stripe configuration
  static ResolvedStripe getStripe() {
    return getResolvedConfig().stripe;
  }

  /// Get resolved keys (Stripe, Apple, Google, Firebase)
  static ResolvedKeys getKeys() {
    return getResolvedConfig().keys;
  }

  /// Get feature flags
  static Map<String, dynamic> getFeatureFlags() {
    return getResolvedConfig().featureFlags;
  }

  /// Get URLs (privacy policy, terms, help center)
  static Map<String, dynamic> getUrls() {
    return getResolvedConfig().urls;
  }

  /// Get app versioning info
  static Map<String, dynamic> getVersioning() {
    return getResolvedConfig().versioning;
  }

  /// Get resolved motion tokens
  static ResolvedMotion getMotion() {
    return getResolvedConfig().motion;
  }

  /// Get resolved UI tokens (spacing, radius, elevation)
  static ResolvedUITokens getUITokens() {
    return getResolvedConfig().uiTokens;
  }

  /// Clear cache (useful for testing or forced refresh)
  static void clearCache() {
    _cachedResolvedConfig = null;
  }
}

