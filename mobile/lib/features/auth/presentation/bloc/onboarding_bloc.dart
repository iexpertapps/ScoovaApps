import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Events
abstract class OnboardingEvent extends Equatable {
  const OnboardingEvent();
  
  @override
  List<Object?> get props => [];
}

class OnboardingStarted extends OnboardingEvent {}

class OnboardingNextPage extends OnboardingEvent {}

class OnboardingPreviousPage extends OnboardingEvent {}

class OnboardingPageChanged extends OnboardingEvent {
  final int pageIndex;
  
  const OnboardingPageChanged(this.pageIndex);
  
  @override
  List<Object?> get props => [pageIndex];
}

class OnboardingCompleted extends OnboardingEvent {}

class OnboardingSkipped extends OnboardingEvent {}

// States
abstract class OnboardingState extends Equatable {
  const OnboardingState();
  
  @override
  List<Object?> get props => [];
}

class OnboardingInitial extends OnboardingState {
  final int currentPage;
  final int totalPages;
  
  const OnboardingInitial({
    this.currentPage = 0,
    this.totalPages = 3,
  });
  
  @override
  List<Object?> get props => [currentPage, totalPages];
}

class OnboardingPageState extends OnboardingState {
  final int currentPage;
  final int totalPages;
  final bool canGoNext;
  final bool canGoPrevious;
  
  const OnboardingPageState({
    required this.currentPage,
    required this.totalPages,
    this.canGoNext = true,
    this.canGoPrevious = true,
  });
  
  @override
  List<Object?> get props => [currentPage, totalPages, canGoNext, canGoPrevious];
}

class OnboardingCompletedState extends OnboardingState {}

// BLoC
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(const OnboardingInitial()) {
    on<OnboardingStarted>(_onStarted);
    on<OnboardingNextPage>(_onNextPage);
    on<OnboardingPreviousPage>(_onPreviousPage);
    on<OnboardingPageChanged>(_onPageChanged);
    on<OnboardingCompleted>(_onCompleted);
    on<OnboardingSkipped>(_onSkipped);
  }
  
  void _onStarted(
    OnboardingStarted event,
    Emitter<OnboardingState> emit,
  ) {
    emit(const OnboardingPageState(
      currentPage: 0,
      totalPages: 3,
      canGoNext: true,
      canGoPrevious: false,
    ));
  }
  
  void _onNextPage(
    OnboardingNextPage event,
    Emitter<OnboardingState> emit,
  ) {
    final currentState = state;
    if (currentState is OnboardingPageState) {
      final nextPage = currentState.currentPage + 1;
      if (nextPage < currentState.totalPages) {
        emit(OnboardingPageState(
          currentPage: nextPage,
          totalPages: currentState.totalPages,
          canGoNext: nextPage < currentState.totalPages - 1,
          canGoPrevious: true,
        ));
      } else {
        emit(OnboardingCompletedState());
      }
    }
  }
  
  void _onPreviousPage(
    OnboardingPreviousPage event,
    Emitter<OnboardingState> emit,
  ) {
    final currentState = state;
    if (currentState is OnboardingPageState) {
      final previousPage = currentState.currentPage - 1;
      if (previousPage >= 0) {
        emit(OnboardingPageState(
          currentPage: previousPage,
          totalPages: currentState.totalPages,
          canGoNext: true,
          canGoPrevious: previousPage > 0,
        ));
      }
    }
  }
  
  void _onPageChanged(
    OnboardingPageChanged event,
    Emitter<OnboardingState> emit,
  ) {
    final currentState = state;
    if (currentState is OnboardingPageState) {
      emit(OnboardingPageState(
        currentPage: event.pageIndex,
        totalPages: currentState.totalPages,
        canGoNext: event.pageIndex < currentState.totalPages - 1,
        canGoPrevious: event.pageIndex > 0,
      ));
    }
  }
  
  void _onCompleted(
    OnboardingCompleted event,
    Emitter<OnboardingState> emit,
  ) {
    emit(OnboardingCompletedState());
  }
  
  void _onSkipped(
    OnboardingSkipped event,
    Emitter<OnboardingState> emit,
  ) {
    emit(OnboardingCompletedState());
  }
}

