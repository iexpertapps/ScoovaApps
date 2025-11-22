import 'package:flutter_stripe/flutter_stripe.dart';
import '../../features/app_config/domain/entities/app_config.dart';
import '../config/app_config.dart' as StaticConfig;
import '../config/config_service.dart';

/// Service to manage Stripe initialization and configuration
/// Uses ReAct Config Resolver: AppConfig API → Environment variables → null (graceful degradation)
/// Never throws - always allows app to continue
class StripeService {
  StripeService._();

  static bool _initialized = false;
  static String? _currentPublishableKey;

  /// Initialize Stripe with publishable key from resolved config or environment
  /// Should be called when AppConfig is loaded or updated
  /// Uses ReAct pattern: API → Environment → null (graceful degradation)
  static Future<void> initialize(AppConfig? appConfig) async {
    try {
      String? publishableKey;

      // Priority 1: Use AppConfig API value (via ReAct resolver)
      if (appConfig != null) {
        publishableKey = appConfig.stripePublishableKey;
      }

      // Priority 2: Try resolved config from ConfigService (if AppConfig was null but resolved config exists)
      if (publishableKey == null || publishableKey.isEmpty) {
        final resolvedStripe = ConfigService.getStripe();
        publishableKey = resolvedStripe.publishableKey;
      }

      // Priority 3: Fallback to environment variable
      if (publishableKey == null || publishableKey.isEmpty) {
        const envKey = StaticConfig.AppConfig.stripePublishableKey;
        if (envKey.isNotEmpty) {
          publishableKey = envKey;
        }
      }

      // Only initialize if we have a key and it's different from current
      if (publishableKey != null &&
          publishableKey.isNotEmpty &&
          publishableKey != _currentPublishableKey) {
        Stripe.publishableKey = publishableKey;
        await Stripe.instance.applySettings();
        _currentPublishableKey = publishableKey;
        _initialized = true;
      }
    } catch (e) {
      // Log error but don't throw - allows app to continue
      // Stripe will be initialized when payment is attempted
      // Error handling: Never break UI
      _initialized = false;
    }
  }

  /// Get Stripe price ID for a subscription tier
  /// Uses ReAct pattern: AppConfig API → Resolved Config → null
  /// Returns null if not found (graceful degradation)
  static String? getPriceId(
    AppConfig? appConfig,
    String tier,
    String billingCycle,
  ) {
    // Priority 1: Direct AppConfig
    if (appConfig != null) {
      final priceId = appConfig.getStripePriceId(tier, billingCycle);
      if (priceId != null && priceId.isNotEmpty) {
        return priceId;
      }
    }

    // Priority 2: Resolved config from ConfigService
    final resolvedStripe = ConfigService.getStripe();
    final priceIdKey = '${tier}_$billingCycle';
    final priceId = resolvedStripe.priceIds[priceIdKey];
    if (priceId != null && priceId.isNotEmpty) {
      return priceId;
    }

    // No price ID found - return null (graceful degradation)
    return null;
  }

  /// Check if Stripe is initialized
  static bool get isInitialized => _initialized;

  /// Get current publishable key
  static String? get currentPublishableKey => _currentPublishableKey;
}
