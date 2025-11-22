import 'dart:io' as io;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Helper class to get device information
class DeviceInfoHelper {
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  
  /// Get platform string ('ios' or 'android')
  static String getPlatform() {
    if (io.Platform.isIOS) {
      return 'ios';
    } else if (io.Platform.isAndroid) {
      return 'android';
    }
    return 'unknown';
  }
  
  /// Get device ID (unique identifier)
  static Future<String> getDeviceId() async {
    try {
      if (io.Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? 'unknown';
      } else if (io.Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        return androidInfo.id;
      }
    } catch (e) {
      // Fallback to a default value
    }
    return 'unknown';
  }
  
  /// Get OS version
  static Future<String?> getOsVersion() async {
    try {
      if (io.Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return 'iOS ${iosInfo.systemVersion}';
      } else if (io.Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        return 'Android ${androidInfo.version.release}';
      }
    } catch (e) {
      // Return null if unable to get OS version
    }
    return null;
  }
  
  /// Get device model
  static Future<String?> getDeviceModel() async {
    try {
      if (io.Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return iosInfo.model;
      } else if (io.Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        return '${androidInfo.manufacturer} ${androidInfo.model}';
      }
    } catch (e) {
      // Return null if unable to get device model
    }
    return null;
  }
  
  /// Get app version
  static Future<String?> getAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e) {
      return null;
    }
  }
  
  /// Get device info map for API requests
  static Future<Map<String, dynamic>> getDeviceInfoMap({
    String? deviceToken,
    bool pushEnabled = true,
  }) async {
    final platform = getPlatform();
    final deviceId = await getDeviceId();
    final osVersion = await getOsVersion();
    final deviceModel = await getDeviceModel();
    final appVersion = await getAppVersion();
    
    return {
      'platform': platform,
      'device_id': deviceId,
      if (osVersion != null) 'os_version': osVersion,
      if (deviceModel != null) 'device_model': deviceModel,
      if (appVersion != null) 'app_version': appVersion,
      if (deviceToken != null) 'device_token': deviceToken,
      'push_enabled': pushEnabled,
    };
  }
}

