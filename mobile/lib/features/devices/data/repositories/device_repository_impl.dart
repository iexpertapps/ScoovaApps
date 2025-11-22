import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/device.dart';
import '../../domain/repositories/device_repository.dart';
import '../datasources/device_remote_datasource.dart';

/// Device repository implementation
class DeviceRepositoryImpl implements DeviceRepository {
  final DeviceRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  
  DeviceRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<Result<Device>> registerDevice({
    required String deviceToken,
    required String platform,
    required String deviceId,
    String? appVersion,
    String? osVersion,
    String? deviceModel,
    bool pushEnabled = true,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = {
            'device_token': deviceToken,
            'platform': platform,
            'device_id': deviceId,
            if (appVersion != null) 'app_version': appVersion,
            if (osVersion != null) 'os_version': osVersion,
            if (deviceModel != null) 'device_model': deviceModel,
            'push_enabled': pushEnabled,
          };
          
          final dto = await remoteDataSource.registerDevice(data);
          final device = dto.toEntity();
          return Success(device);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to register device: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<Device>> updateDevice({
    required String deviceId,
    String? deviceToken,
    bool? pushEnabled,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = <String, dynamic>{};
          if (deviceToken != null) data['device_token'] = deviceToken;
          if (pushEnabled != null) data['push_enabled'] = pushEnabled;
          
          final dto = await remoteDataSource.updateDevice(deviceId, data);
          final device = dto.toEntity();
          return Success(device);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to update device: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> unregisterDevice(String deviceId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.unregisterDevice(deviceId);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to unregister device: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<List<Device>>> getUserDevices({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getUserDevices(
            page: page,
            pageSize: pageSize,
          );
          
          final devices = dtos.map((dto) => dto.toEntity()).toList();
          return Success(devices);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to load devices: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}

