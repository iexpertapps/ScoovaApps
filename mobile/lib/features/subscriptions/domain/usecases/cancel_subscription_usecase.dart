import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/subscription_repository.dart';

/// Use case: Cancel subscription
class CancelSubscriptionUseCase {
  final SubscriptionRepository repository;
  
  CancelSubscriptionUseCase(this.repository);
  
  Future<Result<void>> execute(String subscriptionId) async {
    if (subscriptionId.isEmpty) {
      return const FailureResult(
        ValidationFailure('Subscription ID cannot be empty'),
      );
    }
    
    return await repository.cancelSubscription(subscriptionId);
  }
}

