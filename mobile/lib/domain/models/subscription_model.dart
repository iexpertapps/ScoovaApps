import 'package:json_annotation/json_annotation.dart';

part 'subscription_model.g.dart';

@JsonSerializable()
class SubscriptionModel {
  final String id;
  final String type;
  final String status;
  final DateTime? expiryDate;
  final DateTime? startDate;
  final Map<String, dynamic>? plan;
  
  SubscriptionModel({
    required this.id,
    required this.type,
    required this.status,
    this.expiryDate,
    this.startDate,
    this.plan,
  });
  
  factory SubscriptionModel.fromJson(Map<String, dynamic> json) => _$SubscriptionModelFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionModelToJson(this);
}

