import '../../../../core/utils/result.dart';
import '../entities/subscription.dart';
import '../repositories/subscription_repository.dart';

/// Use case: Get current user's subscription
class GetCurrentSubscriptionUseCase {
  final SubscriptionRepository repository;
  
  GetCurrentSubscriptionUseCase(this.repository);
  
  Future<Result<Subscription?>> execute() async {
    return await repository.getCurrentSubscription();
  }
}

