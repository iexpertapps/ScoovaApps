import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/school_admin_dashboard_data.dart';
import '../../domain/usecases/get_school_admin_dashboard_usecase.dart';

// Events
abstract class SchoolAdminEvent extends Equatable {
  const SchoolAdminEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadSchoolAdminDashboardEvent extends SchoolAdminEvent {
  final String? schoolId;
  
  const LoadSchoolAdminDashboardEvent({this.schoolId});
  
  @override
  List<Object?> get props => [schoolId];
}

class RefreshSchoolAdminDashboardEvent extends SchoolAdminEvent {
  final String? schoolId;
  
  const RefreshSchoolAdminDashboardEvent({this.schoolId});
  
  @override
  List<Object?> get props => [schoolId];
}

// States
abstract class SchoolAdminState extends Equatable {
  const SchoolAdminState();
  
  @override
  List<Object?> get props => [];
}

class SchoolAdminInitial extends SchoolAdminState {}

class SchoolAdminLoading extends SchoolAdminState {}

class SchoolAdminDashboardLoaded extends SchoolAdminState {
  final SchoolAdminDashboardData data;
  
  const SchoolAdminDashboardLoaded(this.data);
  
  @override
  List<Object?> get props => [data];
}

class SchoolAdminError extends SchoolAdminState {
  final String message;
  
  const SchoolAdminError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class SchoolAdminBloc extends Bloc<SchoolAdminEvent, SchoolAdminState> {
  final GetSchoolAdminDashboardUseCase getDashboardUseCase;
  
  SchoolAdminBloc({
    required this.getDashboardUseCase,
  }) : super(SchoolAdminInitial()) {
    on<LoadSchoolAdminDashboardEvent>(_onLoadDashboard);
    on<RefreshSchoolAdminDashboardEvent>(_onRefreshDashboard);
  }
  
  Future<void> _onLoadDashboard(
    LoadSchoolAdminDashboardEvent event,
    Emitter<SchoolAdminState> emit,
  ) async {
    emit(SchoolAdminLoading());
    
    final result = await getDashboardUseCase.execute(schoolId: event.schoolId);
    
    result.foldNamed(
      onSuccess: (data) => emit(SchoolAdminDashboardLoaded(data)),
      onFailure: (failure) => emit(SchoolAdminError(failure.message)),
    );
  }
  
  Future<void> _onRefreshDashboard(
    RefreshSchoolAdminDashboardEvent event,
    Emitter<SchoolAdminState> emit,
  ) async {
    if (state is SchoolAdminDashboardLoaded) {
      // Keep showing current data while refreshing
    } else {
      emit(SchoolAdminLoading());
    }
    
    final result = await getDashboardUseCase.execute(schoolId: event.schoolId);
    
    result.foldNamed(
      onSuccess: (data) => emit(SchoolAdminDashboardLoaded(data)),
      onFailure: (failure) => emit(SchoolAdminError(failure.message)),
    );
  }
}

