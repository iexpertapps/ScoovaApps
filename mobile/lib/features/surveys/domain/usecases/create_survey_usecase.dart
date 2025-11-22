import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/survey.dart';
import '../repositories/survey_repository.dart';

/// Use case: Create survey
class CreateSurveyUseCase {
  final SurveyRepository repository;
  
  CreateSurveyUseCase(this.repository);
  
  Future<Result<Survey>> execute({
    required String schoolId,
    required String title,
    String? description,
    required List<SurveyField> fields,
    DateTime? expiresAt,
  }) async {
    if (schoolId.isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    if (title.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Title cannot be empty'),
      );
    }
    
    if (fields.isEmpty) {
      return const FailureResult(
        ValidationFailure('Survey must have at least one field'),
      );
    }
    
    if (expiresAt != null && expiresAt.isBefore(DateTime.now())) {
      return const FailureResult(
        ValidationFailure('Expiration date cannot be in the past'),
      );
    }
    
    return await repository.createSurvey(
      schoolId: schoolId,
      title: title.trim(),
      description: description?.trim(),
      fields: fields,
      expiresAt: expiresAt,
    );
  }
}

