import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../../../theme/motion.dart';
import '../../domain/usecases/subscribe_usecase.dart';
import '../../domain/entities/subscription.dart';

// Events
abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class InitializePaymentEvent extends PaymentEvent {
  final SubscriptionPlan plan;
  final String paymentMethodId;

  const InitializePaymentEvent({
    required this.plan,
    required this.paymentMethodId,
  });

  @override
  List<Object?> get props => [plan, paymentMethodId];
}

class ProcessPaymentEvent extends PaymentEvent {
  final SubscriptionPlan plan;
  final String paymentMethodId;
  final Map<String, dynamic>? paymentData;

  const ProcessPaymentEvent({
    required this.plan,
    required this.paymentMethodId,
    this.paymentData,
  });

  @override
  List<Object?> get props => [plan, paymentMethodId, paymentData];
}

class PaymentMethodChangedEvent extends PaymentEvent {
  final String paymentMethodId;

  const PaymentMethodChangedEvent(this.paymentMethodId);

  @override
  List<Object?> get props => [paymentMethodId];
}

class CancelPaymentEvent extends PaymentEvent {}

// States
abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {}

class PaymentInitializing extends PaymentState {
  final SubscriptionPlan plan;

  const PaymentInitializing(this.plan);

  @override
  List<Object?> get props => [plan];
}

class PaymentReady extends PaymentState {
  final SubscriptionPlan plan;
  final String paymentMethodId;

  const PaymentReady({
    required this.plan,
    required this.paymentMethodId,
  });

  @override
  List<Object?> get props => [plan, paymentMethodId];
}

class PaymentProcessing extends PaymentState {
  final SubscriptionPlan plan;
  final String paymentMethodId;

  const PaymentProcessing({
    required this.plan,
    required this.paymentMethodId,
  });

  @override
  List<Object?> get props => [plan, paymentMethodId];
}

class PaymentSuccess extends PaymentState {
  final String subscriptionId;
  final SubscriptionPlan plan;

  const PaymentSuccess({
    required this.subscriptionId,
    required this.plan,
  });

  @override
  List<Object?> get props => [subscriptionId, plan];
}

class PaymentError extends PaymentState {
  final String message;

  const PaymentError(this.message);

  @override
  List<Object?> get props => [message];
}

class PaymentCancelled extends PaymentState {}

// BLoC
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final SubscribeUseCase subscribeUseCase;

  PaymentBloc({
    required this.subscribeUseCase,
  }) : super(PaymentInitial()) {
    on<InitializePaymentEvent>(_onInitializePayment);
    on<ProcessPaymentEvent>(_onProcessPayment);
    on<PaymentMethodChangedEvent>(_onPaymentMethodChanged);
    on<CancelPaymentEvent>(_onCancelPayment);
  }

  Future<void> _onInitializePayment(
    InitializePaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentInitializing(event.plan));

    // Initialize payment (e.g., Stripe setup)
    // This would typically involve setting up payment intent
    await Future.delayed(AppMotion.motionSpring); // 400ms

    emit(PaymentReady(
      plan: event.plan,
      paymentMethodId: event.paymentMethodId,
    ));
  }

  Future<void> _onProcessPayment(
    ProcessPaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentProcessing(
      plan: event.plan,
      paymentMethodId: event.paymentMethodId,
    ));

    final result = await subscribeUseCase.execute(
      planId: event.plan.id,
      paymentMethodId: event.paymentMethodId,
      metadata: event.paymentData,
    );

    result.foldNamed(
      onSuccess: (subscription) {
        emit(PaymentSuccess(
          subscriptionId: subscription.id,
          plan: event.plan,
        ));
      },
      onFailure: (failure) => emit(PaymentError(failure.message)),
    );
  }

  void _onPaymentMethodChanged(
    PaymentMethodChangedEvent event,
    Emitter<PaymentState> emit,
  ) {
    final currentState = state;
    if (currentState is PaymentReady) {
      emit(PaymentReady(
        plan: currentState.plan,
        paymentMethodId: event.paymentMethodId,
      ));
    }
  }

  void _onCancelPayment(
    CancelPaymentEvent event,
    Emitter<PaymentState> emit,
  ) {
    emit(PaymentCancelled());
  }
}
