import 'dart:io';
import '../../../../core/utils/result.dart';
import '../entities/survey.dart';

/// Survey repository interface (Domain layer)
abstract class SurveyRepository {
  /// Get surveys for a school
  Future<Result<List<Survey>>> getSurveys({
    required String schoolId,
    int page = 1,
    int pageSize = 20,
  });

  /// Get survey by ID
  Future<Result<Survey>> getSurveyById(String surveyId);

  /// Create survey
  Future<Result<Survey>> createSurvey({
    required String schoolId,
    required String title,
    String? description,
    required List<SurveyField> fields,
    DateTime? expiresAt,
  });

  /// Update survey
  Future<Result<Survey>> updateSurvey({
    required String surveyId,
    String? title,
    String? description,
    List<SurveyField>? fields,
    bool? isActive,
    DateTime? expiresAt,
  });

  /// Delete survey
  Future<Result<void>> deleteSurvey(String surveyId);

  /// Submit survey response
  Future<Result<SurveyResponse>> submitResponse({
    required String surveyId,
    required Map<String, dynamic> responses,
    String? email,
    String? token,
  });

  /// Upload CSV for survey invitations
  Future<Result<Map<String, dynamic>>> uploadCSV({
    required String surveyId,
    required File csvFile,
  });

  /// Send survey invitations
  Future<Result<Map<String, dynamic>>> sendInvitations({
    required String surveyId,
    required List<String> emailList,
    String? subject,
    String? message,
  });

  /// Get survey responses
  Future<Result<List<SurveyResponse>>> getSurveyResponses(String surveyId);
}
