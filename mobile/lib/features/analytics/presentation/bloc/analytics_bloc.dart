import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/school_analytics.dart';
import '../../domain/usecases/get_school_analytics_usecase.dart';

// Events
abstract class AnalyticsEvent extends Equatable {
  const AnalyticsEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadSchoolAnalyticsEvent extends AnalyticsEvent {
  final String schoolId;
  
  const LoadSchoolAnalyticsEvent(this.schoolId);
  
  @override
  List<Object?> get props => [schoolId];
}

// States
abstract class AnalyticsState extends Equatable {
  const AnalyticsState();
  
  @override
  List<Object?> get props => [];
}

class AnalyticsInitial extends AnalyticsState {}

class AnalyticsLoading extends AnalyticsState {}

class AnalyticsLoaded extends AnalyticsState {
  final SchoolAnalytics analytics;
  
  const AnalyticsLoaded(this.analytics);
  
  @override
  List<Object?> get props => [analytics];
}

class AnalyticsError extends AnalyticsState {
  final String message;
  
  const AnalyticsError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  final GetSchoolAnalyticsUseCase getSchoolAnalyticsUseCase;
  
  AnalyticsBloc({
    required this.getSchoolAnalyticsUseCase,
  }) : super(AnalyticsInitial()) {
    on<LoadSchoolAnalyticsEvent>(_onLoadSchoolAnalytics);
  }
  
  Future<void> _onLoadSchoolAnalytics(
    LoadSchoolAnalyticsEvent event,
    Emitter<AnalyticsState> emit,
  ) async {
    emit(AnalyticsLoading());
    
    final result = await getSchoolAnalyticsUseCase.execute(event.schoolId);
    
    result.foldNamed(
      onSuccess: (analytics) => emit(AnalyticsLoaded(analytics)),
      onFailure: (failure) => emit(AnalyticsError(failure.message)),
    );
  }
}

