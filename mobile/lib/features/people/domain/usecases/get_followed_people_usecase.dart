import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/person.dart';
import '../repositories/person_repository.dart';

/// Use case: Get user's followed people
class GetFollowedPeopleUseCase {
  final PersonRepository repository;

  GetFollowedPeopleUseCase(this.repository);

  Future<Result<List<Person>>> execute({
    int page = 1,
    int pageSize = 20,
  }) async {
    // Validation
    if (page < 1) {
      return const FailureResult(
        ValidationFailure('Page must be greater than 0'),
      );
    }
    
    if (pageSize < 1 || pageSize > 100) {
      return const FailureResult(
        ValidationFailure('Page size must be between 1 and 100'),
      );
    }
    
    return await repository.getFollowedPeople(
      page: page,
      pageSize: pageSize,
    );
  }
}
