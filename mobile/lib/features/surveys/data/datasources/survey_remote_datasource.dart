import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/survey_api_service.dart';
import '../../../../data/api_services/survey_api_service_manual.dart';
import '../models/survey_dto.dart';

/// Remote data source for surveys
abstract class SurveyRemoteDataSource {
  Future<List<SurveyDTO>> getSurveys({
    required String schoolId,
    int page = 1,
    int pageSize = 20,
  });
  Future<SurveyDTO> getSurveyById(String surveyId);
  Future<SurveyDTO> createSurvey(Map<String, dynamic> data);
  Future<SurveyDTO> updateSurvey(String surveyId, Map<String, dynamic> data);
  Future<void> deleteSurvey(String surveyId);
  Future<SurveyResponseDTO> submitResponse(Map<String, dynamic> data);
  Future<Map<String, dynamic>> uploadCSV(String surveyId, File csvFile);
  Future<Map<String, dynamic>> sendInvitations({
    required String surveyId,
    required List<String> emailList,
    String? subject,
    String? message,
  });
  Future<List<SurveyResponseDTO>> getSurveyResponses(String surveyId);
}

class SurveyRemoteDataSourceImpl implements SurveyRemoteDataSource {
  final SurveyAPI api;
  final SurveyAPIManual apiManual;

  SurveyRemoteDataSourceImpl(this.api, this.apiManual);

  @override
  Future<List<SurveyDTO>> getSurveys({
    required String schoolId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'school_id': schoolId,
        'page': page,
        'page_size': pageSize,
      };

      final response = await api.list(queryParams);

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => SurveyDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to load surveys: ${e.toString()}');
    }
  }

  @override
  Future<SurveyDTO> getSurveyById(String surveyId) async {
    try {
      final surveyModel = await api.detail(surveyId);
      // Convert SurveyModel to SurveyDTO via JSON
      return SurveyDTO.fromJson(surveyModel.toJson());
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load survey: ${e.toString()}');
    }
  }

  @override
  Future<SurveyDTO> createSurvey(Map<String, dynamic> data) async {
    try {
      final surveyModel = await api.create(data);
      // Convert SurveyModel to SurveyDTO via JSON
      return SurveyDTO.fromJson(surveyModel.toJson());
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to create survey: ${e.toString()}');
    }
  }

  @override
  Future<SurveyDTO> updateSurvey(
      String surveyId, Map<String, dynamic> data) async {
    try {
      // Update survey is not available in API
      throw const ServerFailure('Update survey not available in API');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to update survey: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteSurvey(String surveyId) async {
    try {
      // Delete survey is not available in API
      throw const ServerFailure('Delete survey not available in API');
    } catch (e) {
      throw ServerFailure('Failed to delete survey: ${e.toString()}');
    }
  }

  @override
  Future<SurveyResponseDTO> submitResponse(Map<String, dynamic> data) async {
    try {
      // Submit response endpoint doesn't exist in SurveyAPI
      // This might need to be added or handled differently
      throw const ServerFailure('Submit response not available in API');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to submit response: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> uploadCSV(String surveyId, File csvFile) async {
    try {
      // Convert File to MultipartFile
      final fileName = csvFile.path.split('/').last;
      final multipartFile = await MultipartFile.fromFile(
        csvFile.path,
        filename: fileName,
      );

      // Use manual API for file upload
      final response = await apiManual.sendCsv(surveyId, multipartFile);
      return response;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to upload CSV: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> sendInvitations({
    required String surveyId,
    required List<String> emailList,
    String? subject,
    String? message,
  }) async {
    try {
      final data = {
        'email_list': emailList,
        if (subject != null) 'subject': subject,
        if (message != null) 'message': message,
      };

      final response = await api.sendInvitations(surveyId, data);
      return response;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to send invitations: ${e.toString()}');
    }
  }

  @override
  Future<List<SurveyResponseDTO>> getSurveyResponses(String surveyId) async {
    try {
      final response = await api.listResponses(surveyId);

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) =>
                SurveyResponseDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get survey responses: ${e.toString()}');
    }
  }
}
