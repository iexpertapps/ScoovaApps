import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/school_admin_dashboard_data.dart';
import '../../domain/repositories/school_admin_repository.dart';
import '../datasources/school_admin_remote_datasource.dart';

/// School Admin Repository implementation
class SchoolAdminRepositoryImpl implements SchoolAdminRepository {
  final SchoolAdminRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  
  SchoolAdminRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<Result<SchoolAdminDashboardData>> getDashboardData({
    String? schoolId,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getDashboardData(schoolId: schoolId);
          final data = dto.toEntity();
          return Success(data);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to load dashboard: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<List<Map<String, dynamic>>>> getMySchools({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final schools = await remoteDataSource.getMySchools(
            page: page,
            pageSize: pageSize,
          );
          return Success(schools);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to load my schools: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}

