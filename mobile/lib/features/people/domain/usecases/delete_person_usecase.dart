import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/person_repository.dart';

/// Use case: Delete person
class DeletePersonUseCase {
  final PersonRepository repository;
  
  DeletePersonUseCase(this.repository);
  
  Future<Result<void>> execute(String personId) async {
    if (personId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Person ID cannot be empty'),
      );
    }
    
    return await repository.deletePerson(personId.trim());
  }
}

