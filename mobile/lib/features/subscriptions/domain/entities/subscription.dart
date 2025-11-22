/// Subscription entity (Domain layer)
class Subscription {
  final String id;
  final String userId;
  final String planId;
  final String planName;
  final String status; // 'active', 'inactive', 'cancelled'
  final String billingCycle; // 'monthly', 'yearly'
  final double price;
  final String currency;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? cancelledAt;
  final String? stripeSubscriptionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  const Subscription({
    required this.id,
    required this.userId,
    required this.planId,
    required this.planName,
    required this.status,
    required this.billingCycle,
    required this.price,
    required this.currency,
    this.startDate,
    this.endDate,
    this.cancelledAt,
    this.stripeSubscriptionId,
    this.createdAt,
    this.updatedAt,
  });
  
  /// Check if subscription is active
  bool get isActive => status == 'active';
  
  /// Check if subscription is cancelled
  bool get isCancelled => status == 'cancelled';
  
  /// Get formatted price
  String get formattedPrice {
    return '$currency ${price.toStringAsFixed(2)}';
  }
  
  /// Get billing cycle display
  String get billingCycleDisplay {
    return billingCycle == 'monthly' ? 'Monthly' : 'Yearly';
  }
}

/// Subscription Plan entity
class SubscriptionPlan {
  final String id;
  final String name;
  final String type; // 'individual', 'institution'
  final String billingCycle; // 'monthly', 'yearly'
  final double price;
  final String currency;
  final List<String> features;
  final bool isPopular;
  final DateTime? createdAt;
  
  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.type,
    required this.billingCycle,
    required this.price,
    required this.currency,
    required this.features,
    this.isPopular = false,
    this.createdAt,
  });
  
  /// Get formatted price
  String get formattedPrice {
    return '$currency ${price.toStringAsFixed(2)}';
  }
  
  /// Get billing cycle display
  String get billingCycleDisplay {
    return billingCycle == 'monthly' ? 'Monthly' : 'Yearly';
  }
}

