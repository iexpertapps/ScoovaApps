import '../../../../core/utils/result.dart';
import '../entities/device.dart';

/// Device repository interface (Domain layer)
abstract class DeviceRepository {
  /// Register device
  Future<Result<Device>> registerDevice({
    required String deviceToken,
    required String platform,
    required String deviceId,
    String? appVersion,
    String? osVersion,
    String? deviceModel,
    bool pushEnabled = true,
  });
  
  /// Update device
  Future<Result<Device>> updateDevice({
    required String deviceId,
    String? deviceToken,
    bool? pushEnabled,
  });
  
  /// Unregister device
  Future<Result<void>> unregisterDevice(String deviceId);
  
  /// Get user's devices
  Future<Result<List<Device>>> getUserDevices({
    int page = 1,
    int pageSize = 20,
  });
}

