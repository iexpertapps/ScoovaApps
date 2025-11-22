import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/person_repository.dart';

/// Use case: Follow a person
class FollowPersonUseCase {
  final PersonRepository repository;
  
  FollowPersonUseCase(this.repository);
  
  Future<Result<void>> execute({
    required String personId,
  }) async {
    // Validation
    if (personId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Person ID cannot be empty'),
      );
    }
    
    return await repository.followPerson(personId.trim());
  }
}

