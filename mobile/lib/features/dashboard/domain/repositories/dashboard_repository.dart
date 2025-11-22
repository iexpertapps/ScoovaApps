import '../../../../core/utils/result.dart';
import '../entities/dashboard_data.dart';
import '../../../schools/domain/entities/school.dart';
import '../../../people/domain/entities/person.dart';

/// Dashboard repository interface (Domain layer)
abstract class DashboardRepository {
  /// Get dashboard data (aggregated from schools and people)
  Future<Result<DashboardData>> getDashboardData({
    int featuredLimit = 5,
    int recentLimit = 10,
  });
  
  /// Get featured schools
  Future<Result<List<School>>> getFeaturedSchools({int limit = 5});
  
  /// Get recent schools
  Future<Result<List<School>>> getRecentSchools({int limit = 10});
  
  /// Get featured people
  Future<Result<List<Person>>> getFeaturedPeople({int limit = 5});
  
  /// Get recent people
  Future<Result<List<Person>>> getRecentPeople({int limit = 10});
}
