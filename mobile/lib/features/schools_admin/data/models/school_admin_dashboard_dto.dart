import '../../domain/entities/school_admin_dashboard_data.dart';
import '../../../../domain/models/school_model.dart';

/// School Admin Dashboard DTO
class SchoolAdminDashboardDTO {
  final String schoolId;
  final String schoolName;
  final int followersCount;
  final int reviewsCount;
  final int surveysCount;
  final double? averageScore;
  final int pendingReviewsCount;
  final int pendingRepliesCount;
  final List<Map<String, dynamic>> recentReviews;
  
  SchoolAdminDashboardDTO({
    required this.schoolId,
    required this.schoolName,
    required this.followersCount,
    required this.reviewsCount,
    required this.surveysCount,
    this.averageScore,
    this.pendingReviewsCount = 0,
    this.pendingRepliesCount = 0,
    this.recentReviews = const [],
  });
  
  factory SchoolAdminDashboardDTO.fromApiResponse({
    required SchoolModel school,
    required List<dynamic> reviews,
    required List<dynamic> surveys,
  }) {
    // Calculate pending reviews
    final pendingReviews = reviews.where((r) {
      final status = (r as Map<String, dynamic>)['status'] as String?;
      return status == 'pending';
    }).length;
    
    // Calculate pending replies (reviews without replies)
    final pendingReplies = reviews.where((r) {
      final reply = (r as Map<String, dynamic>)['reply'] as Map<String, dynamic>?;
      return reply == null;
    }).length;
    
    return SchoolAdminDashboardDTO(
      schoolId: school.id,
      schoolName: school.name,
      followersCount: school.followerCount ?? 0,
      reviewsCount: school.reviewCount ?? 0,
      surveysCount: surveys.length,
      averageScore: school.averageRating,
      pendingReviewsCount: pendingReviews,
      pendingRepliesCount: pendingReplies,
      recentReviews: reviews.map((r) => r as Map<String, dynamic>).toList(),
    );
  }
  
  SchoolAdminDashboardData toEntity() {
    return SchoolAdminDashboardData(
      schoolId: schoolId,
      schoolName: schoolName,
      followersCount: followersCount,
      reviewsCount: reviewsCount,
      surveysCount: surveysCount,
      averageScore: averageScore,
      pendingReviewsCount: pendingReviewsCount,
      pendingRepliesCount: pendingRepliesCount,
      recentReviews: recentReviews.map((r) => RecentReview(
        id: r['id'] as String? ?? '',
        title: r['title'] as String? ?? '',
        preview: r['content'] as String?,
        overallRating: (r['overall_rating'] as num?)?.toInt() ?? 0,
        reviewerType: r['reviewer_type'] as String? ?? 'alumni',
        status: r['status'] as String? ?? 'pending',
        createdAt: r['created_at'] != null
            ? DateTime.parse(r['created_at'] as String)
            : DateTime.now(),
        hasReply: r['reply'] != null,
      )).toList(),
      quickActions: _buildQuickActions(),
    );
  }
  
  List<QuickAction> _buildQuickActions() {
    return [
      QuickAction(
        id: 'edit_profile',
        title: 'Edit Profile',
        description: 'Update school information',
        icon: 'edit',
        route: '/schools/$schoolId/edit',
      ),
      QuickAction(
        id: 'manage_reviews',
        title: 'Manage Reviews',
        description: 'View and reply to reviews',
        icon: 'reviews',
        route: '/schools/$schoolId/reviews/manage',
      ),
      QuickAction(
        id: 'create_survey',
        title: 'Create Survey',
        description: 'Create a new survey',
        icon: 'survey',
        route: '/surveys/create?school_id=$schoolId',
      ),
      QuickAction(
        id: 'view_analytics',
        title: 'View Analytics',
        description: 'See detailed analytics',
        icon: 'analytics',
        route: '/schools/$schoolId/analytics',
      ),
    ];
  }
}

