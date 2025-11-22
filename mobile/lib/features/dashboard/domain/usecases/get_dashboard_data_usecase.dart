import '../../../../core/utils/result.dart';
import '../entities/dashboard_data.dart';
import '../repositories/dashboard_repository.dart';

/// Use case: Get dashboard data
class GetDashboardDataUseCase {
  final DashboardRepository repository;
  
  GetDashboardDataUseCase(this.repository);
  
  Future<Result<DashboardData>> execute({
    int featuredLimit = 5,
    int recentLimit = 10,
  }) async {
    return await repository.getDashboardData(
      featuredLimit: featuredLimit,
      recentLimit: recentLimit,
    );
  }
}

