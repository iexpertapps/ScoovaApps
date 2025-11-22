import '../../domain/entities/school_analytics.dart';

/// School analytics DTO
class SchoolAnalyticsDTO {
  final String schoolId;
  final String schoolName;
  final int totalReviews;
  final int totalFollowers;
  final double? averageRating;
  final int reviewsThisMonth;
  final int reviewsLastMonth;
  final List<Map<String, dynamic>> reviewTrends;
  final List<Map<String, dynamic>> ratingDistribution;
  final Map<String, dynamic> statusBreakdown;
  final Map<String, dynamic> engagement;

  SchoolAnalyticsDTO({
    required this.schoolId,
    required this.schoolName,
    required this.totalReviews,
    required this.totalFollowers,
    this.averageRating,
    required this.reviewsThisMonth,
    required this.reviewsLastMonth,
    required this.reviewTrends,
    required this.ratingDistribution,
    required this.statusBreakdown,
    required this.engagement,
  });

  factory SchoolAnalyticsDTO.fromJson(Map<String, dynamic> json) {
    return SchoolAnalyticsDTO(
      schoolId: json['school_id'] as String? ?? json['id'] as String? ?? '',
      schoolName: json['school_name'] as String? ?? '',
      totalReviews: json['total_reviews'] as int? ?? 0,
      totalFollowers: json['total_followers'] as int? ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble(),
      reviewsThisMonth: json['reviews_this_month'] as int? ?? 0,
      reviewsLastMonth: json['reviews_last_month'] as int? ?? 0,
      reviewTrends: (json['review_trends'] as List?)?.cast<Map<String, dynamic>>() ?? [],
      ratingDistribution: (json['rating_distribution'] as List?)?.cast<Map<String, dynamic>>() ?? [],
      statusBreakdown: json['status_breakdown'] as Map<String, dynamic>? ?? {},
      engagement: json['engagement'] as Map<String, dynamic>? ?? {},
    );
  }

  SchoolAnalytics toEntity() {
    return SchoolAnalytics(
      schoolId: schoolId,
      schoolName: schoolName,
      totalReviews: totalReviews,
      totalFollowers: totalFollowers,
      averageRating: averageRating,
      reviewsThisMonth: reviewsThisMonth,
      reviewsLastMonth: reviewsLastMonth,
      reviewTrends: reviewTrends.map((trend) {
        final dateStr = trend['date'] as String? ?? trend['period'] as String? ?? '';
        DateTime date;
        try {
          date = DateTime.parse(dateStr);
        } catch (e) {
          date = DateTime.now();
        }
        return ReviewTrend(
          period: trend['period'] as String? ?? dateStr,
          count: trend['count'] as int? ?? 0,
          date: date,
        );
      }).toList(),
      ratingDistribution: ratingDistribution.map((dist) {
        final rating = dist['rating'] as int? ?? 0;
        final count = dist['count'] as int? ?? 0;
        final total = ratingDistribution.fold<int>(0, (sum, d) => sum + (d['count'] as int? ?? 0));
        final percentage = total > 0 ? (count / total) * 100 : 0.0;
        return RatingDistribution(
          rating: rating,
          count: count,
          percentage: percentage,
        );
      }).toList(),
      statusBreakdown: ReviewStatusBreakdown(
        approved: statusBreakdown['approved'] as int? ?? 0,
        pending: statusBreakdown['pending'] as int? ?? 0,
        rejected: statusBreakdown['rejected'] as int? ?? 0,
      ),
      engagement: EngagementMetrics(
        totalViews: engagement['total_views'] as int? ?? 0,
        profileViews: engagement['profile_views'] as int? ?? 0,
        reviewViews: engagement['review_views'] as int? ?? 0,
        surveyResponses: engagement['survey_responses'] as int? ?? 0,
        engagementRate: (engagement['engagement_rate'] as num?)?.toDouble() ?? 0.0,
      ),
    );
  }
}

