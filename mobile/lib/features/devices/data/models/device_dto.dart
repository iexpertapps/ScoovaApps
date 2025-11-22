import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/device.dart';

part 'device_dto.g.dart';

/// Device DTO
@JsonSerializable()
class DeviceDTO {
  final String id;
  @JsonKey(name: 'user_id')
  final String? userId;
  @JsonKey(name: 'device_token')
  final String deviceToken;
  final String platform;
  @JsonKey(name: 'device_id')
  final String deviceId;
  @JsonKey(name: 'app_version')
  final String? appVersion;
  @JsonKey(name: 'os_version')
  final String? osVersion;
  @JsonKey(name: 'device_model')
  final String? deviceModel;
  @JsonKey(name: 'push_enabled')
  final bool pushEnabled;
  @JsonKey(name: 'registered_at')
  final String registeredAt;
  @JsonKey(name: 'last_active')
  final String? lastActive;
  
  DeviceDTO({
    required this.id,
    this.userId,
    required this.deviceToken,
    required this.platform,
    required this.deviceId,
    this.appVersion,
    this.osVersion,
    this.deviceModel,
    required this.pushEnabled,
    required this.registeredAt,
    this.lastActive,
  });
  
  factory DeviceDTO.fromJson(Map<String, dynamic> json) => _$DeviceDTOFromJson(json);
  Map<String, dynamic> toJson() => _$DeviceDTOToJson(this);
  
  Device toEntity() {
    return Device(
      id: id,
      userId: userId,
      deviceToken: deviceToken,
      platform: platform,
      deviceId: deviceId,
      appVersion: appVersion,
      osVersion: osVersion,
      deviceModel: deviceModel,
      pushEnabled: pushEnabled,
      registeredAt: DateTime.parse(registeredAt),
      lastActive: lastActive != null ? DateTime.parse(lastActive!) : null,
    );
  }
}

