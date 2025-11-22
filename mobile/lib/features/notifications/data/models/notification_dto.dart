import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/notification.dart';

part 'notification_dto.g.dart';

/// Notification DTO
@JsonSerializable()
class NotificationDTO {
  final String id;
  @JsonKey(name: 'user_id')
  final String? userId;
  final String type;
  final String title;
  final String message;
  final Map<String, dynamic>? data;
  @JsonKey(name: 'is_read')
  final bool isRead;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'read_at')
  final String? readAt;
  
  NotificationDTO({
    required this.id,
    this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.data,
    required this.isRead,
    required this.createdAt,
    this.readAt,
  });
  
  factory NotificationDTO.fromJson(Map<String, dynamic> json) => _$NotificationDTOFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationDTOToJson(this);
  
  Notification toEntity() {
    return Notification(
      id: id,
      userId: userId,
      type: type,
      title: title,
      message: message,
      data: data,
      isRead: isRead,
      createdAt: DateTime.parse(createdAt),
      readAt: readAt != null ? DateTime.parse(readAt!) : null,
    );
  }
}

