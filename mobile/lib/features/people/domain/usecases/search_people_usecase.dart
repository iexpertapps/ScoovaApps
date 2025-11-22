import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/person.dart';
import '../repositories/person_repository.dart';

/// Use case: Search people by query
class SearchPeopleUseCase {
  final PersonRepository repository;
  
  SearchPeopleUseCase(this.repository);
  
  Future<Result<List<Person>>> execute(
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
    
    return await repository.searchPeople(
      query.trim(),
      page: page,
      pageSize: pageSize,
    );
  }
}

