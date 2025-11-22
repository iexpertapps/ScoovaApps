import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/tokens/token_manager.dart';

/// Manual implementation for person creation with image upload
/// This endpoint is implemented manually because Retrofit has issues
/// with MultipartFile serialization in code generation
class PeopleAPIManual {
  final TokenManager _tokenManager;
  
  PeopleAPIManual(this._tokenManager);
  
  /// Create person (for school admin to add staff)
  /// This is a manual implementation to avoid Retrofit code generation issues
  /// with MultipartFile in Retrofit
  Future<Map<String, dynamic>> createPerson({
    required String name,
    required String schoolId,
    String? title,
    String? bio,
    File? imageFile,
  }) async {
    // Create FormData for multipart upload
    final formData = FormData.fromMap({
      'name': name,
      'school': schoolId,
      if (title != null) 'position': title,
      if (bio != null) 'bio': bio,
      if (imageFile != null) 'image': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
      ),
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
      '/people/',
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );
    
    return response.data as Map<String, dynamic>;
  }
}

