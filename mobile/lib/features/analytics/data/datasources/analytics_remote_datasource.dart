import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/school_api_service.dart';
import '../../../../data/api_services/review_api_service.dart';
import '../models/school_analytics_dto.dart';

/// Remote data source for analytics
abstract class AnalyticsRemoteDataSource {
  Future<SchoolAnalyticsDTO> getSchoolAnalytics(String schoolId);
}

class AnalyticsRemoteDataSourceImpl implements AnalyticsRemoteDataSource {
  final SchoolAPI schoolApi;
  final ReviewAPI reviewApi;

  AnalyticsRemoteDataSourceImpl({
    required this.schoolApi,
    required this.reviewApi,
  });

  @override
  Future<SchoolAnalyticsDTO> getSchoolAnalytics(String schoolId) async {
    try {
      // Get school details
      final schoolModel = await schoolApi.detail(schoolId);

      // Get reviews for analytics
      final reviewsResponse = await reviewApi.list({
        'school_id': schoolId,
        'page': 1,
        'page_size': 100, // Get more reviews for analytics
      });

      final reviews =
          (reviewsResponse['results'] as List?)?.cast<Map<String, dynamic>>() ??
              [];
      final totalReviews = reviewsResponse['count'] as int? ?? reviews.length;

      // Calculate analytics from reviews
      final now = DateTime.now();
      final thisMonth = DateTime(now.year, now.month);
      final lastMonth = DateTime(now.year, now.month - 1);

      int reviewsThisMonth = 0;
      int reviewsLastMonth = 0;
      double totalRating = 0;
      int ratingCount = 0;
      final ratingMap = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
      final statusMap = <String, int>{
        'approved': 0,
        'pending': 0,
        'rejected': 0
      };
      final trendMap = <String, int>{};

      for (final review in reviews) {
        final createdAt = review['created_at'] as String?;
        if (createdAt != null) {
          try {
            final date = DateTime.parse(createdAt);
            final monthKey =
                '${date.year}-${date.month.toString().padLeft(2, '0')}';
            trendMap[monthKey] = (trendMap[monthKey] ?? 0) + 1;

            if (date.isAfter(thisMonth.subtract(const Duration(days: 1)))) {
              reviewsThisMonth++;
            } else if (date
                    .isAfter(lastMonth.subtract(const Duration(days: 1))) &&
                date.isBefore(thisMonth)) {
              reviewsLastMonth++;
            }
          } catch (e) {
            // Skip invalid dates
          }
        }

        final rating = review['overall_rating'] as num?;
        if (rating != null) {
          final ratingInt = rating.toInt();
          if (ratingInt >= 1 && ratingInt <= 5) {
            ratingMap[ratingInt] = (ratingMap[ratingInt] ?? 0) + 1;
            totalRating += rating.toDouble();
            ratingCount++;
          }
        }

        final status = review['status'] as String? ?? 'pending';
        statusMap[status] = (statusMap[status] ?? 0) + 1;
      }

      final averageRating = ratingCount > 0 ? totalRating / ratingCount : null;

      // Build review trends (last 6 months)
      final trends = <Map<String, dynamic>>[];
      for (int i = 5; i >= 0; i--) {
        final date = DateTime(now.year, now.month - i);
        final monthKey =
            '${date.year}-${date.month.toString().padLeft(2, '0')}';
        final monthName = _getMonthName(date.month);
        trends.add({
          'period': '$monthName ${date.year}',
          'date': date.toIso8601String(),
          'count': trendMap[monthKey] ?? 0,
        });
      }

      // Build rating distribution
      final ratingDist = <Map<String, dynamic>>[];
      for (int i = 5; i >= 1; i--) {
        ratingDist.add({
          'rating': i,
          'count': ratingMap[i] ?? 0,
        });
      }

      // Get followers count (if available in school model)
      const followersCount =
          0; // Will be populated from school model if available

      return SchoolAnalyticsDTO(
        schoolId: schoolId,
        schoolName: schoolModel.name,
        totalReviews: totalReviews,
        totalFollowers: followersCount,
        averageRating: averageRating,
        reviewsThisMonth: reviewsThisMonth,
        reviewsLastMonth: reviewsLastMonth,
        reviewTrends: trends,
        ratingDistribution: ratingDist,
        statusBreakdown: {
          'approved': statusMap['approved'] ?? 0,
          'pending': statusMap['pending'] ?? 0,
          'rejected': statusMap['rejected'] ?? 0,
        },
        engagement: {
          'total_views': 0, // Not available from current API
          'profile_views': 0,
          'review_views': 0,
          'survey_responses': 0,
          'engagement_rate': 0.0,
        },
      );
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get school analytics: ${e.toString()}');
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }
}
