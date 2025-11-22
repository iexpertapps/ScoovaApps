import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../domain/usecases/get_dashboard_data_usecase.dart';

// Events
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadDashboardEvent extends DashboardEvent {
  final int featuredLimit;
  final int recentLimit;
  
  const LoadDashboardEvent({
    this.featuredLimit = 5,
    this.recentLimit = 10,
  });
  
  @override
  List<Object?> get props => [featuredLimit, recentLimit];
}

class RefreshDashboardEvent extends DashboardEvent {
  final int featuredLimit;
  final int recentLimit;
  
  const RefreshDashboardEvent({
    this.featuredLimit = 5,
    this.recentLimit = 10,
  });
  
  @override
  List<Object?> get props => [featuredLimit, recentLimit];
}

// States
abstract class DashboardState extends Equatable {
  const DashboardState();
  
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardData data;
  
  const DashboardLoaded(this.data);
  
  @override
  List<Object?> get props => [data];
}

class DashboardRefreshing extends DashboardState {
  final DashboardData data;
  
  const DashboardRefreshing(this.data);
  
  @override
  List<Object?> get props => [data];
}

class DashboardError extends DashboardState {
  final String message;
  
  const DashboardError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardDataUseCase getDashboardDataUseCase;
  
  DashboardBloc({
    required this.getDashboardDataUseCase,
  }) : super(DashboardInitial()) {
    on<LoadDashboardEvent>(_onLoadDashboard);
    on<RefreshDashboardEvent>(_onRefreshDashboard);
  }
  
  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    
    final result = await getDashboardDataUseCase.execute(
      featuredLimit: event.featuredLimit,
      recentLimit: event.recentLimit,
    );
    
    result.foldNamed(
      onSuccess: (data) => emit(DashboardLoaded(data)),
      onFailure: (failure) => emit(DashboardError(failure.message)),
    );
  }
  
  Future<void> _onRefreshDashboard(
    RefreshDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state is DashboardLoaded) {
      emit(DashboardRefreshing((state as DashboardLoaded).data));
    } else {
      emit(DashboardLoading());
    }
    
    final result = await getDashboardDataUseCase.execute(
      featuredLimit: event.featuredLimit,
      recentLimit: event.recentLimit,
    );
    
    result.foldNamed(
      onSuccess: (data) => emit(DashboardLoaded(data)),
      onFailure: (failure) => emit(DashboardError(failure.message)),
    );
  }
}

