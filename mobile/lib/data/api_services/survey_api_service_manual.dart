import 'package:dio/dio.dart';
import '../../core/tokens/token_manager.dart';

/// Manual implementation for CSV file upload
/// This endpoint is implemented manually because Retrofit has issues
/// with MultipartFile serialization in code generation
class SurveyAPIManual {
  final TokenManager _tokenManager;
  
  SurveyAPIManual(this._tokenManager);
  
  /// Upload CSV file for survey email recipients
  /// This is a manual implementation to avoid Retrofit code generation issues
  /// with MultipartFile in Retrofit
  Future<Map<String, dynamic>> sendCsv(
    String surveyId,
    MultipartFile csvFile,
  ) async {
    // Create FormData for multipart upload
    final formData = FormData.fromMap({
      'csv_file': csvFile,
    });
    
    // Get auth token
    final token = await _tokenManager.getAccessToken();
    
    // Use Dio directly for multipart uploads
    final dio = Dio(BaseOptions(
      baseUrl: 'https://api.scoovapro.com/api/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ));
    
    final response = await dio.post(
      '/surveys/$surveyId/upload-emails/',
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );
    
    return response.data as Map<String, dynamic>;
  }
}

