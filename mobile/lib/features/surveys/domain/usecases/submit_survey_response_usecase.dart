import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/survey.dart';
import '../repositories/survey_repository.dart';

/// Use case: Submit survey response
class SubmitSurveyResponseUseCase {
  final SurveyRepository repository;
  
  SubmitSurveyResponseUseCase(this.repository);
  
  Future<Result<SurveyResponse>> execute({
    required String surveyId,
    required Map<String, dynamic> responses,
    String? email,
    String? token,
  }) async {
    if (surveyId.isEmpty) {
      return const FailureResult(
        ValidationFailure('Survey ID cannot be empty'),
      );
    }
    
    if (responses.isEmpty) {
      return const FailureResult(
        ValidationFailure('Responses cannot be empty'),
      );
    }
    
    if (email != null && email.isNotEmpty) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(email)) {
        return const FailureResult(
          ValidationFailure('Invalid email format'),
        );
      }
    }
    
    return await repository.submitResponse(
      surveyId: surveyId,
      responses: responses,
      email: email,
      token: token,
    );
  }
}

