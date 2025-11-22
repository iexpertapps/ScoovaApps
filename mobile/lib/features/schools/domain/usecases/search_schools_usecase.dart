import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/school.dart';
import '../repositories/school_repository.dart';

/// Use case: Search schools by query
class SearchSchoolsUseCase {
  final SchoolRepository repository;
  
  SearchSchoolsUseCase(this.repository);
  
  Future<Result<List<School>>> execute(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    if (query.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Search query cannot be empty'),
      );
    }
    
    if (query.trim().length < 2) {
      return const FailureResult(
        ValidationFailure('Search query must be at least 2 characters'),
      );
    }
    
    return await repository.searchSchools(
      query.trim(),
      page: page,
      pageSize: pageSize,
    );
  }
}

