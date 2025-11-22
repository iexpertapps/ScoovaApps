import '../../../../core/utils/result.dart';
import '../entities/subscription.dart';
import '../repositories/subscription_repository.dart';

/// Use case: Get subscription plans
class GetSubscriptionPlansUseCase {
  final SubscriptionRepository repository;
  
  GetSubscriptionPlansUseCase(this.repository);
  
  Future<Result<List<SubscriptionPlan>>> execute({
    String? type,
    String? billingCycle,
  }) async {
    return await repository.getPlans(
      type: type,
      billingCycle: billingCycle,
    );
  }
}

