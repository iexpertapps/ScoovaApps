import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/school_api_service.dart';
import '../../../../data/api_services/review_api_service.dart';
import '../../../../data/api_services/survey_api_service.dart';
import '../models/school_admin_dashboard_dto.dart';

/// Remote data source for school admin
abstract class SchoolAdminRemoteDataSource {
  Future<SchoolAdminDashboardDTO> getDashboardData({String? schoolId});
  Future<List<Map<String, dynamic>>> getMySchools({
    int page = 1,
    int pageSize = 20,
  });
}

class SchoolAdminRemoteDataSourceImpl implements SchoolAdminRemoteDataSource {
  final SchoolAPI schoolApi;
  final ReviewAPI reviewApi;
  final SurveyAPI surveyApi;
  
  SchoolAdminRemoteDataSourceImpl({
    required this.schoolApi,
    required this.reviewApi,
    required this.surveyApi,
  });
  
  @override
  Future<SchoolAdminDashboardDTO> getDashboardData({String? schoolId}) async {
    try {
      // Get my schools first to determine schoolId if not provided
      String? targetSchoolId = schoolId;
      if (targetSchoolId == null) {
        final mySchools = await getMySchools(page: 1, pageSize: 1);
        if (mySchools.isNotEmpty) {
          targetSchoolId = mySchools.first['id'] as String?;
        }
      }
      
      if (targetSchoolId == null) {
        throw const ServerFailure('No school found for this user');
      }
      
      // Fetch school details
      final schoolModel = await schoolApi.detail(targetSchoolId);
      
      // Fetch reviews for the school
      final reviewsResponse = await reviewApi.list({
        'school_id': targetSchoolId,
        'page': 1,
        'page_size': 5,
      });
      
      // Fetch surveys for the school
      final surveysResponse = await surveyApi.list({
        'school_id': targetSchoolId,
        'page': 1,
        'page_size': 10,
      });
      
      // Build dashboard DTO
      final reviews = reviewsResponse['results'] as List? ?? [];
      final surveys = surveysResponse['results'] as List? ?? [];
      
      return SchoolAdminDashboardDTO.fromApiResponse(
        school: schoolModel,
        reviews: reviews,
        surveys: surveys,
      );
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load dashboard data: ${e.toString()}');
    }
  }
  
  @override
  Future<List<Map<String, dynamic>>> getMySchools({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await schoolApi.list({
        'my_schools': true,
        'page': page,
        'page_size': pageSize,
      });
      
      // Try alternative endpoint if available
      // Note: The API might use /schools/my-schools/ endpoint
      // For now, we'll use the list endpoint with a filter
      
      if (response['results'] != null) {
        return (response['results'] as List)
            .map((e) => e as Map<String, dynamic>)
            .toList();
      }
      
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load my schools: ${e.toString()}');
    }
  }
}

