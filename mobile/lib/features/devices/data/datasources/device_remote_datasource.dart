import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/device_api_service.dart';
import '../models/device_dto.dart';

/// Remote data source for devices
abstract class DeviceRemoteDataSource {
  Future<DeviceDTO> registerDevice(Map<String, dynamic> data);
  Future<DeviceDTO> updateDevice(String deviceId, Map<String, dynamic> data);
  Future<void> unregisterDevice(String deviceId);
  Future<List<DeviceDTO>> getUserDevices({int page = 1, int pageSize = 20});
}

class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  final DeviceAPI api;
  
  DeviceRemoteDataSourceImpl(this.api);
  
  @override
  Future<DeviceDTO> registerDevice(Map<String, dynamic> data) async {
    try {
      final deviceModel = await api.register(data);
      // Convert DeviceModel to DeviceDTO via JSON
      return DeviceDTO.fromJson(deviceModel.toJson());
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to register device: ${e.toString()}');
    }
  }
  
  @override
  Future<DeviceDTO> updateDevice(String deviceId, Map<String, dynamic> data) async {
    try {
      final deviceModel = await api.update(deviceId, data);
      // Convert DeviceModel to DeviceDTO via JSON
      return DeviceDTO.fromJson(deviceModel.toJson());
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to update device: ${e.toString()}');
    }
  }
  
  @override
  Future<void> unregisterDevice(String deviceId) async {
    try {
      await api.unregister(deviceId);
    } catch (e) {
      throw ServerFailure('Failed to unregister device: ${e.toString()}');
    }
  }
  
  @override
  Future<List<DeviceDTO>> getUserDevices({int page = 1, int pageSize = 20}) async {
    try {
      final response = await api.list();
      if (response['results'] != null) {
        final results = response['results'] as List;
        return results.map((json) => DeviceDTO.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to load devices: ${e.toString()}');
    }
  }
}

