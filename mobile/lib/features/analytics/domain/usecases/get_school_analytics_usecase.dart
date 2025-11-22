import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/school_analytics.dart';
import '../repositories/analytics_repository.dart';

/// Use case: Get school analytics
class GetSchoolAnalyticsUseCase {
  final AnalyticsRepository repository;
  
  GetSchoolAnalyticsUseCase(this.repository);
  
  Future<Result<SchoolAnalytics>> execute(String schoolId) async {
    if (schoolId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    return await repository.getSchoolAnalytics(schoolId.trim());
  }
}

