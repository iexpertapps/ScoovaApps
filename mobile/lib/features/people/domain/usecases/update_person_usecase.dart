import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/person.dart';
import '../repositories/person_repository.dart';

/// Use case: Update person
class UpdatePersonUseCase {
  final PersonRepository repository;
  
  UpdatePersonUseCase(this.repository);
  
  Future<Result<Person>> execute({
    required String personId,
    String? name,
    String? title,
    String? bio,
    File? imageFile,
  }) async {
    if (personId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Person ID cannot be empty'),
      );
    }
    
    return await repository.updatePerson(
      personId: personId.trim(),
      name: name,
      title: title,
      bio: bio,
      imageFile: imageFile,
    );
  }
}

