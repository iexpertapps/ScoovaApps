import '../../../../core/utils/result.dart';
import '../entities/school.dart';
import '../repositories/school_repository.dart';

/// Use case: Get user's followed schools
class GetFollowedSchoolsUseCase {
  final SchoolRepository repository;
  
  GetFollowedSchoolsUseCase(this.repository);
  
  Future<Result<List<School>>> execute({
    int page = 1,
    int pageSize = 20,
  }) async {
    return await repository.getFollowedSchools(
      page: page,
      pageSize: pageSize,
    );
  }
}

