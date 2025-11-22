import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/person.dart';
import '../repositories/person_repository.dart';

/// Use case: Get person detail by ID
class GetPersonDetailUseCase {
  final PersonRepository repository;
  
  GetPersonDetailUseCase(this.repository);
  
  Future<Result<Person>> execute(String personId) async {
    if (personId.isEmpty) {
      return const FailureResult(
        ValidationFailure('Person ID cannot be empty'),
      );
    }
    
    return await repository.getPersonById(personId);
  }
}

