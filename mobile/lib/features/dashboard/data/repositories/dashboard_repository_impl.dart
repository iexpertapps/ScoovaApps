import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../../schools/domain/entities/school.dart';
import '../../../schools/domain/repositories/school_repository.dart';
import '../../../people/domain/entities/person.dart';
import '../../../people/domain/repositories/person_repository.dart';

/// Dashboard repository implementation (Data layer)
class DashboardRepositoryImpl implements DashboardRepository {
  final SchoolRepository schoolRepository;
  final PersonRepository personRepository;
  final NetworkInfo networkInfo;
  
  DashboardRepositoryImpl({
    required this.schoolRepository,
    required this.personRepository,
    required this.networkInfo,
  });
  
  @override
  Future<Result<DashboardData>> getDashboardData({
    int featuredLimit = 5,
    int recentLimit = 10,
  }) async {
    try {
      // Get all data in parallel
      // Fix: Removed network check - let API calls handle connectivity errors properly
      // connectivity_plus can give false negatives (WiFi enabled but no internet)
      // Dio will provide accurate error messages based on actual API responses
      final featuredSchoolsResult = await getFeaturedSchools(limit: featuredLimit);
      final recentSchoolsResult = await getRecentSchools(limit: recentLimit);
      final featuredPeopleResult = await getFeaturedPeople(limit: featuredLimit);
      final recentPeopleResult = await getRecentPeople(limit: recentLimit);
      
      // Check if any failed
      if (featuredSchoolsResult.isFailure) {
        return FailureResult(featuredSchoolsResult.failureOrNull!);
      }
      if (recentSchoolsResult.isFailure) {
        return FailureResult(recentSchoolsResult.failureOrNull!);
      }
      if (featuredPeopleResult.isFailure) {
        return FailureResult(featuredPeopleResult.failureOrNull!);
      }
      if (recentPeopleResult.isFailure) {
        return FailureResult(recentPeopleResult.failureOrNull!);
      }
      
      final dashboardData = DashboardData(
        featuredSchools: featuredSchoolsResult.dataOrNull ?? [],
        recentSchools: recentSchoolsResult.dataOrNull ?? [],
        featuredPeople: featuredPeopleResult.dataOrNull ?? [],
        recentPeople: recentPeopleResult.dataOrNull ?? [],
        totalSchools: (featuredSchoolsResult.dataOrNull?.length ?? 0) + 
                     (recentSchoolsResult.dataOrNull?.length ?? 0),
        totalPeople: (featuredPeopleResult.dataOrNull?.length ?? 0) + 
                    (recentPeopleResult.dataOrNull?.length ?? 0),
        lastUpdated: DateTime.now(),
      );
      
      return Success(dashboardData);
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<List<School>>> getFeaturedSchools({int limit = 5}) async {
    // Get schools ordered by rating/featured
    return await schoolRepository.getSchools(
      page: 1,
      pageSize: limit,
    );
  }
  
  @override
  Future<Result<List<School>>> getRecentSchools({int limit = 10}) async {
    // Get recent schools (ordered by created_at)
    return await schoolRepository.getSchools(
      page: 1,
      pageSize: limit,
    );
  }
  
  @override
  Future<Result<List<Person>>> getFeaturedPeople({int limit = 5}) async {
    return await personRepository.searchPeople(
      '',
      page: 1,
      pageSize: limit,
    );
  }
  
  @override
  Future<Result<List<Person>>> getRecentPeople({int limit = 10}) async {
    return await personRepository.searchPeople(
      '',
      page: 1,
      pageSize: limit,
    );
  }
}

