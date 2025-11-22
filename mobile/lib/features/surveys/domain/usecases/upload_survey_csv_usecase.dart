import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/survey_repository.dart';

/// Use case: Upload CSV file for survey distribution
class UploadSurveyCsvUseCase {
  final SurveyRepository repository;
  
  UploadSurveyCsvUseCase(this.repository);
  
  Future<Result<Map<String, dynamic>>> execute({
    required String surveyId,
    required File csvFile,
  }) async {
    if (surveyId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Survey ID cannot be empty'),
      );
    }
    
    // Validate file exists
    if (!await csvFile.exists()) {
      return const FailureResult(
        ValidationFailure('CSV file does not exist'),
      );
    }
    
    // Validate file extension
    final fileName = csvFile.path.toLowerCase();
    if (!fileName.endsWith('.csv')) {
      return const FailureResult(
        ValidationFailure('File must be a CSV file'),
      );
    }
    
    // Validate file size (max 10MB)
    final fileSize = await csvFile.length();
    const maxSize = 10 * 1024 * 1024; // 10MB
    if (fileSize > maxSize) {
      return const FailureResult(
        ValidationFailure('CSV file size must be less than 10MB'),
      );
    }
    
    return await repository.uploadCSV(
      surveyId: surveyId.trim(),
      csvFile: csvFile,
    );
  }
}

