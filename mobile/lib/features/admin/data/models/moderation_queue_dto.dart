import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/moderation_queue.dart';

part 'moderation_queue_dto.g.dart';

/// Moderation Queue Item DTO
@JsonSerializable()
class ModerationQueueItemDTO {
  final String id;
  final String type;
  @JsonKey(name: 'resource_id')
  final String resourceId;
  @JsonKey(name: 'resource_data')
  final Map<String, dynamic> resourceData;
  final String status;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'moderated_at')
  final String? moderatedAt;
  @JsonKey(name: 'moderator_id')
  final String? moderatorId;
  
  ModerationQueueItemDTO({
    required this.id,
    required this.type,
    required this.resourceId,
    required this.resourceData,
    required this.status,
    required this.createdAt,
    this.moderatedAt,
    this.moderatorId,
  });
  
  factory ModerationQueueItemDTO.fromJson(Map<String, dynamic> json) => _$ModerationQueueItemDTOFromJson(json);
  Map<String, dynamic> toJson() => _$ModerationQueueItemDTOToJson(this);
  
  ModerationQueueItem toEntity() {
    return ModerationQueueItem(
      id: id,
      type: type,
      resourceId: resourceId,
      resourceData: resourceData,
      status: status,
      createdAt: DateTime.parse(createdAt),
      moderatedAt: moderatedAt != null ? DateTime.parse(moderatedAt!) : null,
      moderatorId: moderatorId,
    );
  }
}

/// Analytics DTO
@JsonSerializable()
class AnalyticsDTO {
  @JsonKey(name: 'subscription_trends')
  final Map<String, dynamic> subscriptionTrends;
  @JsonKey(name: 'review_volumes')
  final Map<String, dynamic> reviewVolumes;
  @JsonKey(name: 'survey_trends')
  final Map<String, dynamic> surveyTrends;
  @JsonKey(name: 'interaction_analytics')
  final Map<String, dynamic> interactionAnalytics;
  @JsonKey(name: 'generated_at')
  final String generatedAt;
  
  AnalyticsDTO({
    required this.subscriptionTrends,
    required this.reviewVolumes,
    required this.surveyTrends,
    required this.interactionAnalytics,
    required this.generatedAt,
  });
  
  factory AnalyticsDTO.fromJson(Map<String, dynamic> json) => _$AnalyticsDTOFromJson(json);
  Map<String, dynamic> toJson() => _$AnalyticsDTOToJson(this);
  
  Analytics toEntity() {
    return Analytics(
      subscriptionTrends: subscriptionTrends,
      reviewVolumes: reviewVolumes,
      surveyTrends: surveyTrends,
      interactionAnalytics: interactionAnalytics,
      generatedAt: DateTime.parse(generatedAt),
    );
  }
}

