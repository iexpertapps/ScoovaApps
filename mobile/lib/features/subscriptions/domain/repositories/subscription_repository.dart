import '../../../../core/utils/result.dart';
import '../entities/subscription.dart';

/// Subscription repository interface (Domain layer)
abstract class SubscriptionRepository {
  /// Get subscription plans
  Future<Result<List<SubscriptionPlan>>> getPlans({
    String? type, // 'individual' or 'institution'
    String? billingCycle, // 'monthly' or 'yearly'
  });
  
  /// Get current user's subscription
  Future<Result<Subscription?>> getCurrentSubscription();
  
  /// Subscribe to a plan
  Future<Result<Subscription>> subscribe({
    required String planId,
    required String paymentMethodId,
    Map<String, dynamic>? metadata,
  });
  
  /// Cancel subscription
  Future<Result<void>> cancelSubscription(String subscriptionId);
  
  /// Update subscription
  Future<Result<Subscription>> updateSubscription({
    required String subscriptionId,
    String? planId,
    String? paymentMethodId,
  });
}

