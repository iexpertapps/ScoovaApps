/// Notification preferences entity (Domain layer)
class NotificationPreferences {
  final String id;
  final String userId;
  final bool pushEnabled;
  final bool emailEnabled;
  final bool newReviewsEnabled;
  final bool profileUpdatesEnabled;
  final bool surveyInvitationsEnabled;
  final bool subscriptionUpdatesEnabled;
  final bool marketingEnabled;
  final DateTime? updatedAt;
  
  const NotificationPreferences({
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
  
  /// Check if any notifications are enabled
  bool get hasAnyEnabled => 
    pushEnabled || 
    emailEnabled || 
    newReviewsEnabled || 
    profileUpdatesEnabled || 
    surveyInvitationsEnabled || 
    subscriptionUpdatesEnabled;
  
  /// Create default preferences
  factory NotificationPreferences.defaults(String userId) {
    return NotificationPreferences(
      id: '',
      userId: userId,
      pushEnabled: true,
      emailEnabled: true,
      newReviewsEnabled: true,
      profileUpdatesEnabled: true,
      surveyInvitationsEnabled: true,
      subscriptionUpdatesEnabled: true,
      marketingEnabled: false,
    );
  }
}

