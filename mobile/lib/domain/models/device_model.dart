import 'package:json_annotation/json_annotation.dart';

part 'device_model.g.dart';

@JsonSerializable()
class DeviceModel {
  final String id;
  final String deviceToken;
  final String platform;
  final String deviceId;
  final bool pushEnabled;
  final DateTime? lastActive;
  final DateTime? registeredAt;
  
  DeviceModel({
    required this.id,
    required this.deviceToken,
    required this.platform,
    required this.deviceId,
    required this.pushEnabled,
    this.lastActive,
    this.registeredAt,
  });
  
  factory DeviceModel.fromJson(Map<String, dynamic> json) => _$DeviceModelFromJson(json);
  Map<String, dynamic> toJson() => _$DeviceModelToJson(this);
}

