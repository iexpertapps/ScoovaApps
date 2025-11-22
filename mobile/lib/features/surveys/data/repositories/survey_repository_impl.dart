import 'dart:io';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/survey.dart';
import '../../domain/repositories/survey_repository.dart';
import '../datasources/survey_remote_datasource.dart';

/// Survey repository implementation
class SurveyRepositoryImpl implements SurveyRepository {
  final SurveyRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  SurveyRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Result<List<Survey>>> getSurveys({
    required String schoolId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getSurveys(
            schoolId: schoolId,
            page: page,
            pageSize: pageSize,
          );

          final surveys = dtos.map((dto) => dto.toEntity()).toList();
          return Success(surveys);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load surveys: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Survey>> getSurveyById(String surveyId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getSurveyById(surveyId);
          final survey = dto.toEntity();
          return Success(survey);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load survey: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Survey>> createSurvey({
    required String schoolId,
    required String title,
    String? description,
    required List<SurveyField> fields,
    DateTime? expiresAt,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = {
            'school_id': schoolId,
            'title': title,
            if (description != null) 'description': description,
            'fields': fields
                .map((f) => {
                      'id': f.id,
                      'type': f.type,
                      'label': f.label,
                      if (f.placeholder != null) 'placeholder': f.placeholder,
                      'required': f.required,
                      if (f.options != null) 'options': f.options,
                      if (f.order != null) 'order': f.order,
                    })
                .toList(),
            if (expiresAt != null) 'expires_at': expiresAt.toIso8601String(),
          };

          final dto = await remoteDataSource.createSurvey(data);
          final survey = dto.toEntity();
          return Success(survey);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to create survey: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Survey>> updateSurvey({
    required String surveyId,
    String? title,
    String? description,
    List<SurveyField>? fields,
    bool? isActive,
    DateTime? expiresAt,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = <String, dynamic>{};
          if (title != null) data['title'] = title;
          if (description != null) data['description'] = description;
          if (fields != null) {
            data['fields'] = fields
                .map((f) => {
                      'id': f.id,
                      'type': f.type,
                      'label': f.label,
                      if (f.placeholder != null) 'placeholder': f.placeholder,
                      'required': f.required,
                      if (f.options != null) 'options': f.options,
                      if (f.order != null) 'order': f.order,
                    })
                .toList();
          }
          if (isActive != null) data['is_active'] = isActive;
          if (expiresAt != null) {
            data['expires_at'] = expiresAt.toIso8601String();
          }

          final dto = await remoteDataSource.updateSurvey(surveyId, data);
          final survey = dto.toEntity();
          return Success(survey);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to update survey: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> deleteSurvey(String surveyId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.deleteSurvey(surveyId);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to delete survey: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<SurveyResponse>> submitResponse({
    required String surveyId,
    required Map<String, dynamic> responses,
    String? email,
    String? token,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = {
            'survey_id': surveyId,
            'responses': responses,
            if (email != null) 'email': email,
            if (token != null) 'token': token,
          };

          final dto = await remoteDataSource.submitResponse(data);
          final response = dto.toEntity();
          return Success(response);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to submit response: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> uploadCSV({
    required String surveyId,
    required File csvFile,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final result = await remoteDataSource.uploadCSV(surveyId, csvFile);
          return Success(result);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to upload CSV: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> sendInvitations({
    required String surveyId,
    required List<String> emailList,
    String? subject,
    String? message,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final result = await remoteDataSource.sendInvitations(
            surveyId: surveyId,
            emailList: emailList,
            subject: subject,
            message: message,
          );
          return Success(result);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to send invitations: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SurveyResponse>>> getSurveyResponses(
      String surveyId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getSurveyResponses(surveyId);
          final responses = dtos.map((dto) => dto.toEntity()).toList();
          return Success(responses);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load responses: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}
