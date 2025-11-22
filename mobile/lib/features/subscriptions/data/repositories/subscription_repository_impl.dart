import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_remote_datasource.dart';

/// Subscription repository implementation
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  
  SubscriptionRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<Result<List<SubscriptionPlan>>> getPlans({
    String? type,
    String? billingCycle,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getPlans(
            type: type,
            billingCycle: billingCycle,
          );
          
          final plans = dtos.map((dto) => dto.toEntity()).toList();
          return Success(plans);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to load plans: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<Subscription?>> getCurrentSubscription() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getCurrentSubscription();
          if (dto != null) {
            return Success(dto.toEntity());
          }
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to load subscription: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<Subscription>> subscribe({
    required String planId,
    required String paymentMethodId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = {
            'plan_id': planId,
            'payment_method_id': paymentMethodId,
            if (metadata != null) ...metadata,
          };
          
          final dto = await remoteDataSource.subscribe(data);
          final subscription = dto.toEntity();
          return Success(subscription);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Subscription failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> cancelSubscription(String subscriptionId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.cancelSubscription(subscriptionId);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to cancel: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<Subscription>> updateSubscription({
    required String subscriptionId,
    String? planId,
    String? paymentMethodId,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = {
            'subscription_id': subscriptionId,
            if (planId != null) 'plan_id': planId,
            if (paymentMethodId != null) 'payment_method_id': paymentMethodId,
          };
          
          final dto = await remoteDataSource.updateSubscription(data);
          final subscription = dto.toEntity();
          return Success(subscription);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Update failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}

