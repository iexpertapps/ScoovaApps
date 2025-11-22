import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/usecases/get_app_config_usecase.dart';

// Events
abstract class AppConfigEvent extends Equatable {
  const AppConfigEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadAppConfigEvent extends AppConfigEvent {
  final String? platform;
  final String? etag;
  final String? lastModified;
  
  const LoadAppConfigEvent({
    this.platform,
    this.etag,
    this.lastModified,
  });
  
  @override
  List<Object?> get props => [platform, etag, lastModified];
}

class RefreshAppConfigEvent extends AppConfigEvent {
  final String? platform;
  
  const RefreshAppConfigEvent({this.platform});
  
  @override
  List<Object?> get props => [platform];
}

// States
abstract class AppConfigState extends Equatable {
  const AppConfigState();
  
  @override
  List<Object?> get props => [];
}

class AppConfigInitial extends AppConfigState {}

class AppConfigLoading extends AppConfigState {}

class AppConfigLoaded extends AppConfigState {
  final AppConfig config;
  final String? etag;
  final String? lastModified;
  
  const AppConfigLoaded({
    required this.config,
    this.etag,
    this.lastModified,
  });
  
  @override
  List<Object?> get props => [config, etag, lastModified];
}

class AppConfigNotModified extends AppConfigState {
  final AppConfig cachedConfig;
  
  const AppConfigNotModified(this.cachedConfig);
  
  @override
  List<Object?> get props => [cachedConfig];
}

class AppConfigError extends AppConfigState {
  final String message;
  
  const AppConfigError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class AppConfigBloc extends Bloc<AppConfigEvent, AppConfigState> {
  final GetAppConfigUseCase getAppConfigUseCase;
  AppConfig? _cachedConfig;
  String? _cachedEtag;
  String? _cachedLastModified;

  AppConfigBloc({
    required this.getAppConfigUseCase,
  }) : super(AppConfigInitial()) {
    on<LoadAppConfigEvent>(_onLoadAppConfig);
    on<RefreshAppConfigEvent>(_onRefreshAppConfig);
  }

  Future<void> _onLoadAppConfig(
    LoadAppConfigEvent event,
    Emitter<AppConfigState> emit,
  ) async {
    // If we have cached config and conditional headers, use them
    if (_cachedConfig != null && (event.etag != null || event.lastModified != null)) {
      emit(AppConfigLoading());
    } else if (_cachedConfig == null) {
      emit(AppConfigLoading());
    }
    
    final result = await getAppConfigUseCase.execute(
      platform: event.platform,
      etag: event.etag ?? _cachedEtag,
      lastModified: event.lastModified ?? _cachedLastModified,
    );
    
    result.foldNamed(
      onSuccess: (config) {
        _cachedConfig = config;
        // Note: ETag and Last-Modified would come from response headers
        // For now, we'll store the config
        emit(AppConfigLoaded(config: config));
      },
      onFailure: (failure) {
        // If we have cached config and got 304, use cached
        if (_cachedConfig != null && failure.message.contains('304')) {
          emit(AppConfigNotModified(_cachedConfig!));
        } else {
          emit(AppConfigError(failure.message));
        }
      },
    );
  }

  Future<void> _onRefreshAppConfig(
    RefreshAppConfigEvent event,
    Emitter<AppConfigState> emit,
  ) async {
    emit(AppConfigLoading());
    
    // Clear cache headers to force refresh
    _cachedEtag = null;
    _cachedLastModified = null;
    
    final result = await getAppConfigUseCase.execute(
      platform: event.platform,
    );
    
    result.foldNamed(
      onSuccess: (config) {
        _cachedConfig = config;
        emit(AppConfigLoaded(config: config));
      },
      onFailure: (failure) => emit(AppConfigError(failure.message)),
    );
  }
}

