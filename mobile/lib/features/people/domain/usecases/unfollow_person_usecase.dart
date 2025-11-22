import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/person_repository.dart';

/// Use case: Unfollow a person
class UnfollowPersonUseCase {
  final PersonRepository repository;
  
  UnfollowPersonUseCase(this.repository);
  
  Future<Result<void>> execute({
    required String followId,
  }) async {
    // Validation
    if (followId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Follow ID cannot be empty'),
      );
    }
    
    return await repository.unfollowPerson(followId.trim());
  }
}

