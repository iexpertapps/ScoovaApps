import '../../../../core/utils/result.dart';
import '../entities/school_admin_dashboard_data.dart';

/// School Admin Repository interface (Domain layer)
abstract class SchoolAdminRepository {
  /// Get dashboard data for school admin
  Future<Result<SchoolAdminDashboardData>> getDashboardData({
    String? schoolId,
  });
  
  /// Get my schools (schools owned by the user)
  Future<Result<List<Map<String, dynamic>>>> getMySchools({
    int page = 1,
    int pageSize = 20,
  });
}

