import '../../../../core/utils/result.dart';
import '../entities/school_analytics.dart';

/// Analytics repository interface (Domain layer)
abstract class AnalyticsRepository {
  /// Get school analytics
  Future<Result<SchoolAnalytics>> getSchoolAnalytics(String schoolId);
}

