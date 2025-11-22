/// Report entity (Domain layer)
class Report {
  final String type; // 'subscription_trends', 'review_volumes', 'survey_trends', 'user_activity', etc.
  final DateTime startDate;
  final DateTime endDate;
  final DateTime generatedAt;
  final Map<String, dynamic> data;
  final Map<String, dynamic> summary;
  
  const Report({
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.generatedAt,
    required this.data,
    required this.summary,
  });
  
  /// Get formatted report type name
  String get typeFormatted {
    switch (type) {
      case 'subscription_trends':
        return 'Subscription Trends';
      case 'review_volumes':
        return 'Review Volumes';
      case 'survey_trends':
        return 'Survey Trends';
      case 'user_activity':
        return 'User Activity';
      case 'school_analytics':
        return 'School Analytics';
      case 'moderation_stats':
        return 'Moderation Statistics';
      default:
        return type.replaceAll('_', ' ').split(' ').map((word) {
          return word[0].toUpperCase() + word.substring(1);
        }).join(' ');
    }
  }
}

