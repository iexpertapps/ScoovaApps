/// Device entity (Domain layer)
class Device {
  final String id;
  final String? userId;
  final String deviceToken;
  final String platform; // 'ios' or 'android'
  final String deviceId;
  final String? appVersion;
  final String? osVersion;
  final String? deviceModel;
  final bool pushEnabled;
  final DateTime registeredAt;
  final DateTime? lastActive;
  
  const Device({
    required this.id,
    this.userId,
    required this.deviceToken,
    required this.platform,
    required this.deviceId,
    this.appVersion,
    this.osVersion,
    this.deviceModel,
    this.pushEnabled = true,
    required this.registeredAt,
    this.lastActive,
  });
  
  /// Check if device is iOS
  bool get isIOS => platform == 'ios';
  
  /// Check if device is Android
  bool get isAndroid => platform == 'android';
}

