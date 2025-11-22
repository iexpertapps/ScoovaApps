import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/subscription.dart';
import '../repositories/subscription_repository.dart';

/// Use case: Subscribe to a plan
class SubscribeUseCase {
  final SubscriptionRepository repository;
  
  SubscribeUseCase(this.repository);
  
  Future<Result<Subscription>> execute({
    required String planId,
    required String paymentMethodId,
    Map<String, dynamic>? metadata,
  }) async {
    if (planId.isEmpty) {
      return const FailureResult(
        ValidationFailure('Plan ID cannot be empty'),
      );
    }
    
    if (paymentMethodId.isEmpty) {
      return const FailureResult(
        ValidationFailure('Payment method ID cannot be empty'),
      );
    }
    
    return await repository.subscribe(
      planId: planId,
      paymentMethodId: paymentMethodId,
      metadata: metadata,
    );
  }
}

