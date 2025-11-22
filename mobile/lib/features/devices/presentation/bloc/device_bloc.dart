import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/device.dart';
import '../../domain/usecases/register_device_usecase.dart';
import '../../domain/repositories/device_repository.dart';

// Events
abstract class DeviceEvent extends Equatable {
  const DeviceEvent();
  
  @override
  List<Object?> get props => [];
}

class RegisterDeviceEvent extends DeviceEvent {
  final String deviceToken;
  final String platform;
  final String deviceId;
  final String? appVersion;
  final String? osVersion;
  final String? deviceModel;
  final bool pushEnabled;
  
  const RegisterDeviceEvent({
    required this.deviceToken,
    required this.platform,
    required this.deviceId,
    this.appVersion,
    this.osVersion,
    this.deviceModel,
    this.pushEnabled = true,
  });
  
  @override
  List<Object?> get props => [deviceToken, platform, deviceId, appVersion, osVersion, deviceModel, pushEnabled];
}

class UpdateDeviceEvent extends DeviceEvent {
  final String deviceId;
  final String? deviceToken;
  final bool? pushEnabled;
  
  const UpdateDeviceEvent({
    required this.deviceId,
    this.deviceToken,
    this.pushEnabled,
  });
  
  @override
  List<Object?> get props => [deviceId, deviceToken, pushEnabled];
}

class UnregisterDeviceEvent extends DeviceEvent {
  final String deviceId;
  
  const UnregisterDeviceEvent(this.deviceId);
  
  @override
  List<Object?> get props => [deviceId];
}

class LoadUserDevicesEvent extends DeviceEvent {
  final int page;
  final int pageSize;
  
  const LoadUserDevicesEvent({
    this.page = 1,
    this.pageSize = 20,
  });
  
  @override
  List<Object?> get props => [page, pageSize];
}

// States
abstract class DeviceState extends Equatable {
  const DeviceState();
  
  @override
  List<Object?> get props => [];
}

class DeviceInitial extends DeviceState {}

class DeviceLoading extends DeviceState {}

class DeviceRegistered extends DeviceState {
  final Device device;
  
  const DeviceRegistered(this.device);
  
  @override
  List<Object?> get props => [device];
}

class DeviceUpdated extends DeviceState {
  final Device device;
  
  const DeviceUpdated(this.device);
  
  @override
  List<Object?> get props => [device];
}

class DeviceUnregistered extends DeviceState {}

class DevicesLoaded extends DeviceState {
  final List<Device> devices;
  
  const DevicesLoaded(this.devices);
  
  @override
  List<Object?> get props => [devices];
}

class DeviceError extends DeviceState {
  final String message;
  
  const DeviceError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class DeviceBloc extends Bloc<DeviceEvent, DeviceState> {
  final RegisterDeviceUseCase registerDeviceUseCase;
  final DeviceRepository repository;
  
  DeviceBloc({
    required this.registerDeviceUseCase,
    required this.repository,
  }) : super(DeviceInitial()) {
    on<RegisterDeviceEvent>(_onRegisterDevice);
    on<UpdateDeviceEvent>(_onUpdateDevice);
    on<UnregisterDeviceEvent>(_onUnregisterDevice);
    on<LoadUserDevicesEvent>(_onLoadUserDevices);
  }
  
  Future<void> _onRegisterDevice(
    RegisterDeviceEvent event,
    Emitter<DeviceState> emit,
  ) async {
    emit(DeviceLoading());
    
    final result = await registerDeviceUseCase.execute(
      deviceToken: event.deviceToken,
      platform: event.platform,
      deviceId: event.deviceId,
      appVersion: event.appVersion,
      osVersion: event.osVersion,
      deviceModel: event.deviceModel,
      pushEnabled: event.pushEnabled,
    );
    
    result.foldNamed(
      onSuccess: (device) => emit(DeviceRegistered(device)),
      onFailure: (failure) => emit(DeviceError(failure.message)),
    );
  }
  
  Future<void> _onUpdateDevice(
    UpdateDeviceEvent event,
    Emitter<DeviceState> emit,
  ) async {
    emit(DeviceLoading());
    
    final result = await repository.updateDevice(
      deviceId: event.deviceId,
      deviceToken: event.deviceToken,
      pushEnabled: event.pushEnabled,
    );
    
    result.foldNamed(
      onSuccess: (device) => emit(DeviceUpdated(device)),
      onFailure: (failure) => emit(DeviceError(failure.message)),
    );
  }
  
  Future<void> _onUnregisterDevice(
    UnregisterDeviceEvent event,
    Emitter<DeviceState> emit,
  ) async {
    emit(DeviceLoading());
    
    final result = await repository.unregisterDevice(event.deviceId);
    
    result.foldNamed(
      onSuccess: (_) => emit(DeviceUnregistered()),
      onFailure: (failure) => emit(DeviceError(failure.message)),
    );
  }
  
  Future<void> _onLoadUserDevices(
    LoadUserDevicesEvent event,
    Emitter<DeviceState> emit,
  ) async {
    emit(DeviceLoading());
    
    final result = await repository.getUserDevices(
      page: event.page,
      pageSize: event.pageSize,
    );
    
    result.foldNamed(
      onSuccess: (devices) => emit(DevicesLoaded(devices)),
      onFailure: (failure) => emit(DeviceError(failure.message)),
    );
  }
}
