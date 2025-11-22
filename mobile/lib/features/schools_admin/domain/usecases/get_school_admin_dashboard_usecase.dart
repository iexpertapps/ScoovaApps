import '../../../../core/utils/result.dart';
import '../entities/school_admin_dashboard_data.dart';
import '../repositories/school_admin_repository.dart';

/// Use case: Get school admin dashboard data
class GetSchoolAdminDashboardUseCase {
  final SchoolAdminRepository repository;
  
  GetSchoolAdminDashboardUseCase(this.repository);
  
  Future<Result<SchoolAdminDashboardData>> execute({
    String? schoolId,
  }) async {
    return await repository.getDashboardData(schoolId: schoolId);
  }
}

