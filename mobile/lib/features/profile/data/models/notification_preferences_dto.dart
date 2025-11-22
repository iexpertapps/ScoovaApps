import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/notification_preferences.dart';

part 'notification_preferences_dto.g.dart';

/// Notification preferences DTO (Data Transfer Object)
@JsonSerializable()
class NotificationPreferencesDTO {
  final String id;
  @JsonKey(name: 'user')
  final String userId;
  @JsonKey(name: 'push_enabled')
  final bool pushEnabled;
  @JsonKey(name: 'email_enabled')
  final bool emailEnabled;
  @JsonKey(name: 'new_reviews_enabled')
  final bool newReviewsEnabled;
  @JsonKey(name: 'profile_updates_enabled')
  final bool profileUpdatesEnabled;
  @JsonKey(name: 'survey_invitations_enabled')
  final bool surveyInvitationsEnabled;
  @JsonKey(name: 'subscription_updates_enabled')
  final bool subscriptionUpdatesEnabled;
  @JsonKey(name: 'marketing_enabled')
  final bool marketingEnabled;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  NotificationPreferencesDTO({
    required this.id,
    required this.userId,
    this.pushEnabled = true,
    this.emailEnabled = true,
    this.newReviewsEnabled = true,
    this.profileUpdatesEnabled = true,
    this.surveyInvitationsEnabled = true,
    this.subscriptionUpdatesEnabled = true,
    this.marketingEnabled = false,
    this.updatedAt,
  });
  
  factory NotificationPreferencesDTO.fromJson(Map<String, dynamic> json) => 
    _$NotificationPreferencesDTOFromJson(json);
  
  Map<String, dynamic> toJson() => _$NotificationPreferencesDTOToJson(this);
  
  /// Convert DTO to Domain Entity
  NotificationPreferences toEntity() {
    return NotificationPreferences(
      id: id,
      userId: userId,
      pushEnabled: pushEnabled,
      emailEnabled: emailEnabled,
      newReviewsEnabled: newReviewsEnabled,
      profileUpdatesEnabled: profileUpdatesEnabled,
      surveyInvitationsEnabled: surveyInvitationsEnabled,
      subscriptionUpdatesEnabled: subscriptionUpdatesEnabled,
      marketingEnabled: marketingEnabled,
      updatedAt: updatedAt,
    );
  }
  
  /// Create DTO from Entity
  factory NotificationPreferencesDTO.fromEntity(NotificationPreferences prefs) {
    return NotificationPreferencesDTO(
      id: prefs.id,
      userId: prefs.userId,
      pushEnabled: prefs.pushEnabled,
      emailEnabled: prefs.emailEnabled,
      newReviewsEnabled: prefs.newReviewsEnabled,
      profileUpdatesEnabled: prefs.profileUpdatesEnabled,
      surveyInvitationsEnabled: prefs.surveyInvitationsEnabled,
      subscriptionUpdatesEnabled: prefs.subscriptionUpdatesEnabled,
      marketingEnabled: prefs.marketingEnabled,
      updatedAt: prefs.updatedAt,
    );
  }
}

