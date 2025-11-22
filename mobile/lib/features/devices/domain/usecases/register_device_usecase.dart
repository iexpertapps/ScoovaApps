import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/device.dart';
import '../repositories/device_repository.dart';

/// Use case: Register device
class RegisterDeviceUseCase {
  final DeviceRepository repository;
  
  RegisterDeviceUseCase(this.repository);
  
  Future<Result<Device>> execute({
    required String deviceToken,
    required String platform,
    required String deviceId,
    String? appVersion,
    String? osVersion,
    String? deviceModel,
    bool pushEnabled = true,
  }) async {
    if (deviceToken.isEmpty) {
      return const FailureResult(
        ValidationFailure('Device token cannot be empty'),
      );
    }
    
    if (deviceId.isEmpty) {
      return const FailureResult(
        ValidationFailure('Device ID cannot be empty'),
      );
    }
    
    if (platform != 'ios' && platform != 'android') {
      return const FailureResult(
        ValidationFailure('Platform must be "ios" or "android"'),
      );
    }
    
    return await repository.registerDevice(
      deviceToken: deviceToken,
      platform: platform,
      deviceId: deviceId,
      appVersion: appVersion,
      osVersion: osVersion,
      deviceModel: deviceModel,
      pushEnabled: pushEnabled,
    );
  }
}

