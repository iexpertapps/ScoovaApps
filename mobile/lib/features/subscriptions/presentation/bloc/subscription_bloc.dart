import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/usecases/get_subscription_plans_usecase.dart';
import '../../domain/usecases/subscribe_usecase.dart';
import '../../domain/usecases/cancel_subscription_usecase.dart';
import '../../domain/repositories/subscription_repository.dart';

// Events
abstract class SubscriptionEvent extends Equatable {
  const SubscriptionEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadPlansEvent extends SubscriptionEvent {
  final String? type;
  final String? billingCycle;
  
  const LoadPlansEvent({this.type, this.billingCycle});
  
  @override
  List<Object?> get props => [type, billingCycle];
}

class LoadCurrentSubscriptionEvent extends SubscriptionEvent {}

class SubscribeEvent extends SubscriptionEvent {
  final String planId;
  final String paymentMethodId;
  final Map<String, dynamic>? metadata;
  
  const SubscribeEvent({
    required this.planId,
    required this.paymentMethodId,
    this.metadata,
  });
  
  @override
  List<Object?> get props => [planId, paymentMethodId, metadata];
}

class CancelSubscriptionEvent extends SubscriptionEvent {
  final String subscriptionId;
  
  const CancelSubscriptionEvent(this.subscriptionId);
  
  @override
  List<Object?> get props => [subscriptionId];
}

// States
abstract class SubscriptionState extends Equatable {
  const SubscriptionState();
  
  @override
  List<Object?> get props => [];
}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class PlansLoaded extends SubscriptionState {
  final List<SubscriptionPlan> plans;
  
  const PlansLoaded(this.plans);
  
  @override
  List<Object?> get props => [plans];
}

class CurrentSubscriptionLoaded extends SubscriptionState {
  final Subscription? subscription;
  
  const CurrentSubscriptionLoaded(this.subscription);
  
  @override
  List<Object?> get props => [subscription];
}

class SubscriptionSubscribed extends SubscriptionState {
  final Subscription subscription;
  
  const SubscriptionSubscribed(this.subscription);
  
  @override
  List<Object?> get props => [subscription];
}

class SubscriptionCancelled extends SubscriptionState {}

class SubscriptionError extends SubscriptionState {
  final String message;
  
  const SubscriptionError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final GetSubscriptionPlansUseCase getPlansUseCase;
  final SubscribeUseCase subscribeUseCase;
  final CancelSubscriptionUseCase cancelSubscriptionUseCase;
  final SubscriptionRepository repository; // For getting current subscription
  
  SubscriptionBloc({
    required this.getPlansUseCase,
    required this.subscribeUseCase,
    required this.cancelSubscriptionUseCase,
    required this.repository,
  }) : super(SubscriptionInitial()) {
    on<LoadPlansEvent>(_onLoadPlans);
    on<LoadCurrentSubscriptionEvent>(_onLoadCurrentSubscription);
    on<SubscribeEvent>(_onSubscribe);
    on<CancelSubscriptionEvent>(_onCancelSubscription);
  }
  
  Future<void> _onLoadPlans(
    LoadPlansEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    
    final result = await getPlansUseCase.execute(
      type: event.type,
      billingCycle: event.billingCycle,
    );
    
    result.foldNamed(
      onSuccess: (plans) => emit(PlansLoaded(plans)),
      onFailure: (failure) => emit(SubscriptionError(failure.message)),
    );
  }
  
  Future<void> _onLoadCurrentSubscription(
    LoadCurrentSubscriptionEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    
    final result = await repository.getCurrentSubscription();
    
    result.foldNamed(
      onSuccess: (subscription) => emit(CurrentSubscriptionLoaded(subscription)),
      onFailure: (failure) => emit(SubscriptionError(failure.message)),
    );
  }
  
  Future<void> _onSubscribe(
    SubscribeEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    
    final result = await subscribeUseCase.execute(
      planId: event.planId,
      paymentMethodId: event.paymentMethodId,
      metadata: event.metadata,
    );
    
    result.foldNamed(
      onSuccess: (subscription) => emit(SubscriptionSubscribed(subscription)),
      onFailure: (failure) => emit(SubscriptionError(failure.message)),
    );
  }
  
  Future<void> _onCancelSubscription(
    CancelSubscriptionEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    
    final result = await cancelSubscriptionUseCase.execute(event.subscriptionId);
    
    result.foldNamed(
      onSuccess: (_) => emit(SubscriptionCancelled()),
      onFailure: (failure) => emit(SubscriptionError(failure.message)),
    );
  }
}
