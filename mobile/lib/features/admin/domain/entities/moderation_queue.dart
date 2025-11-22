/// Moderation Queue entity (Domain layer)
class ModerationQueueItem {
  final String id;
  final String type; // 'review', 'reply', 'school_claim'
  final String resourceId;
  final Map<String, dynamic> resourceData;
  final String status; // 'pending', 'approved', 'rejected'
  final DateTime createdAt;
  final DateTime? moderatedAt;
  final String? moderatorId;
  
  const ModerationQueueItem({
    required this.id,
    required this.type,
    required this.resourceId,
    required this.resourceData,
    this.status = 'pending',
    required this.createdAt,
    this.moderatedAt,
    this.moderatorId,
  });
  
  /// Check if item is pending
  bool get isPending => status == 'pending';
  
  /// Check if item is approved
  bool get isApproved => status == 'approved';
  
  /// Check if item is rejected
  bool get isRejected => status == 'rejected';
}

/// Analytics entity
class Analytics {
  final Map<String, dynamic> subscriptionTrends;
  final Map<String, dynamic> reviewVolumes;
  final Map<String, dynamic> surveyTrends;
  final Map<String, dynamic> interactionAnalytics;
  final DateTime generatedAt;
  
  const Analytics({
    required this.subscriptionTrends,
    required this.reviewVolumes,
    required this.surveyTrends,
    required this.interactionAnalytics,
    required this.generatedAt,
  });
}

