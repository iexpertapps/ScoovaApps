import 'package:equatable/equatable.dart';

/// School analytics entity
class SchoolAnalytics extends Equatable {
  final String schoolId;
  final String schoolName;
  final int totalReviews;
  final int totalFollowers;
  final double? averageRating;
  final int reviewsThisMonth;
  final int reviewsLastMonth;
  final List<ReviewTrend> reviewTrends;
  final List<RatingDistribution> ratingDistribution;
  final ReviewStatusBreakdown statusBreakdown;
  final EngagementMetrics engagement;
  
  const SchoolAnalytics({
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

  /// Calculate review growth percentage
  double get reviewGrowth {
    if (reviewsLastMonth == 0) {
      return reviewsThisMonth > 0 ? 100.0 : 0.0;
    }
    return ((reviewsThisMonth - reviewsLastMonth) / reviewsLastMonth) * 100;
  }

  @override
  List<Object?> get props => [
        schoolId,
        schoolName,
        totalReviews,
        totalFollowers,
        averageRating,
        reviewsThisMonth,
        reviewsLastMonth,
        reviewTrends,
        ratingDistribution,
        statusBreakdown,
        engagement,
      ];
}

/// Review trend data point
class ReviewTrend extends Equatable {
  final String period; // e.g., "2024-01", "Jan 2024"
  final int count;
  final DateTime date;

  const ReviewTrend({
    required this.period,
    required this.count,
    required this.date,
  });

  @override
  List<Object?> get props => [period, count, date];
}

/// Rating distribution
class RatingDistribution extends Equatable {
  final int rating; // 1-5
  final int count;
  final double percentage;

  const RatingDistribution({
    required this.rating,
    required this.count,
    required this.percentage,
  });

  @override
  List<Object?> get props => [rating, count, percentage];
}

/// Review status breakdown
class ReviewStatusBreakdown extends Equatable {
  final int approved;
  final int pending;
  final int rejected;

  const ReviewStatusBreakdown({
    required this.approved,
    required this.pending,
    required this.rejected,
  });

  int get total => approved + pending + rejected;

  @override
  List<Object?> get props => [approved, pending, rejected];
}

/// Engagement metrics
class EngagementMetrics extends Equatable {
  final int totalViews;
  final int profileViews;
  final int reviewViews;
  final int surveyResponses;
  final double engagementRate;

  const EngagementMetrics({
    required this.totalViews,
    required this.profileViews,
    required this.reviewViews,
    required this.surveyResponses,
    required this.engagementRate,
  });

  @override
  List<Object?> get props => [
        totalViews,
        profileViews,
        reviewViews,
        surveyResponses,
        engagementRate,
      ];
}

