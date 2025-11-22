import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/survey.dart';
import '../repositories/survey_repository.dart';

/// Use case: Get survey responses
class GetSurveyResponsesUseCase {
  final SurveyRepository repository;
  
  GetSurveyResponsesUseCase(this.repository);
  
  Future<Result<List<SurveyResponse>>> execute(String surveyId) async {
    if (surveyId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Survey ID cannot be empty'),
      );
    }
    
    return await repository.getSurveyResponses(surveyId.trim());
  }
}

