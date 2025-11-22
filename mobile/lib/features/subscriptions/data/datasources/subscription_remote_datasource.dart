import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/subscription_api_service.dart';
import '../models/subscription_dto.dart';

/// Remote data source for subscriptions
abstract class SubscriptionRemoteDataSource {
  Future<List<SubscriptionPlanDTO>> getPlans({
    String? type,
    String? billingCycle,
  });
  Future<SubscriptionDTO?> getCurrentSubscription();
  Future<SubscriptionDTO> subscribe(Map<String, dynamic> data);
  Future<void> cancelSubscription(String subscriptionId);
  Future<SubscriptionDTO> updateSubscription(Map<String, dynamic> data);
}

class SubscriptionRemoteDataSourceImpl implements SubscriptionRemoteDataSource {
  final SubscriptionAPI api;
  
  SubscriptionRemoteDataSourceImpl(this.api);
  
  @override
  Future<List<SubscriptionPlanDTO>> getPlans({
    String? type,
    String? billingCycle,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        if (type != null) 'type': type,
        if (billingCycle != null) 'billing_cycle': billingCycle,
      };
      
      final response = await api.list(queryParams.isEmpty ? null : queryParams);
      
      if (response['results'] != null) {
        final results = response['results'] as List;
        return results.map((json) => SubscriptionPlanDTO.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to load plans: ${e.toString()}');
    }
  }
  
  @override
  Future<SubscriptionDTO?> getCurrentSubscription() async {
    try {
      final subscriptionModel = await api.getCurrent();
      // Convert SubscriptionModel to SubscriptionDTO via JSON
      return SubscriptionDTO.fromJson(subscriptionModel.toJson());
    } catch (e) {
      return null;
    }
  }
  
  @override
  Future<SubscriptionDTO> subscribe(Map<String, dynamic> data) async {
    try {
      final response = await api.create(data);
      // API returns Map<String, dynamic>
      if (response['subscription'] != null) {
        return SubscriptionDTO.fromJson(response['subscription'] as Map<String, dynamic>);
      }
      return SubscriptionDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Subscription failed: ${e.toString()}');
    }
  }
  
  @override
  Future<void> cancelSubscription(String subscriptionId) async {
    try {
      // API cancel() doesn't take parameters, cancels current subscription
      await api.cancel();
    } catch (e) {
      throw ServerFailure('Failed to cancel subscription: ${e.toString()}');
    }
  }
  
  @override
  Future<SubscriptionDTO> updateSubscription(Map<String, dynamic> data) async {
    try {
      // Update subscription is not directly available in API
      // This might need to be handled via verify endpoint or removed
      throw const ServerFailure('Update subscription not available in API');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Update failed: ${e.toString()}');
    }
  }
}

