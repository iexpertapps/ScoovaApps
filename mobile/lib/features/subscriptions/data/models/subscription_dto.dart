import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/subscription.dart';

part 'subscription_dto.g.dart';

/// Subscription DTO
@JsonSerializable()
class SubscriptionDTO {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'plan_id')
  final String planId;
  @JsonKey(name: 'plan_name')
  final String planName;
  final String status;
  @JsonKey(name: 'billing_cycle')
  final String billingCycle;
  final double price;
  final String currency;
  @JsonKey(name: 'start_date')
  final String? startDate;
  @JsonKey(name: 'end_date')
  final String? endDate;
  @JsonKey(name: 'cancelled_at')
  final String? cancelledAt;
  @JsonKey(name: 'stripe_subscription_id')
  final String? stripeSubscriptionId;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  
  SubscriptionDTO({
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
  
  factory SubscriptionDTO.fromJson(Map<String, dynamic> json) => _$SubscriptionDTOFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionDTOToJson(this);
  
  Subscription toEntity() {
    return Subscription(
      id: id,
      userId: userId,
      planId: planId,
      planName: planName,
      status: status,
      billingCycle: billingCycle,
      price: price,
      currency: currency,
      startDate: startDate != null ? DateTime.parse(startDate!) : null,
      endDate: endDate != null ? DateTime.parse(endDate!) : null,
      cancelledAt: cancelledAt != null ? DateTime.parse(cancelledAt!) : null,
      stripeSubscriptionId: stripeSubscriptionId,
      createdAt: createdAt != null ? DateTime.parse(createdAt!) : null,
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
    );
  }
}

/// Subscription Plan DTO
@JsonSerializable()
class SubscriptionPlanDTO {
  final String id;
  final String name;
  final String type;
  @JsonKey(name: 'billing_cycle')
  final String billingCycle;
  final double price;
  final String currency;
  final List<String> features;
  @JsonKey(name: 'is_popular')
  final bool? isPopular;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  
  SubscriptionPlanDTO({
    required this.id,
    required this.name,
    required this.type,
    required this.billingCycle,
    required this.price,
    required this.currency,
    required this.features,
    this.isPopular,
    this.createdAt,
  });
  
  factory SubscriptionPlanDTO.fromJson(Map<String, dynamic> json) => _$SubscriptionPlanDTOFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionPlanDTOToJson(this);
  
  SubscriptionPlan toEntity() {
    return SubscriptionPlan(
      id: id,
      name: name,
      type: type,
      billingCycle: billingCycle,
      price: price,
      currency: currency,
      features: features,
      isPopular: isPopular ?? false,
      createdAt: createdAt != null ? DateTime.parse(createdAt!) : null,
    );
  }
}

