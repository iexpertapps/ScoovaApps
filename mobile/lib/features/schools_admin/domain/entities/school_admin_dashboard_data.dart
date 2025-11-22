/// School Admin Dashboard Data entity
class SchoolAdminDashboardData {
  final String schoolId;
  final String schoolName;
  final int followersCount;
  final int reviewsCount;
  final int surveysCount;
  final double? averageScore;
  final int pendingReviewsCount;
  final int pendingRepliesCount;
  final List<RecentReview> recentReviews;
  final List<QuickAction> quickActions;
  
  const SchoolAdminDashboardData({
    required this.schoolId,
    required this.schoolName,
    required this.followersCount,
    required this.reviewsCount,
    required this.surveysCount,
    this.averageScore,
    this.pendingReviewsCount = 0,
    this.pendingRepliesCount = 0,
    this.recentReviews = const [],
    this.quickActions = const [],
  });
}

/// Recent Review entity for dashboard
class RecentReview {
  final String id;
  final String title;
  final String? preview;
  final int overallRating;
  final String reviewerType;
  final String status;
  final DateTime createdAt;
  final bool hasReply;
  
  const RecentReview({
    required this.id,
    required this.title,
    this.preview,
    required this.overallRating,
    required this.reviewerType,
    required this.status,
    required this.createdAt,
    this.hasReply = false,
  });
}

/// Quick Action entity
class QuickAction {
  final String id;
  final String title;
  final String description;
  final String icon;
  final String route;
  
  const QuickAction({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.route,
  });
}

