import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/tokens/token_manager.dart';

/// Manual implementation for school image upload
/// This endpoint is implemented manually because Retrofit has issues
/// with MultipartFile serialization in code generation
class SchoolAPIManual {
  final TokenManager _tokenManager;

  SchoolAPIManual(this._tokenManager);

  /// Upload image for a school
  /// This is a manual implementation to avoid Retrofit code generation issues
  /// with MultipartFile in Retrofit
  Future<Map<String, dynamic>> uploadImage(
    String schoolId,
    File imageFile, {
    String? caption,
    int? order,
  }) async {
    // Convert File to MultipartFile
    final fileName = imageFile.path.split('/').last;
    final multipartFile = await MultipartFile.fromFile(
      imageFile.path,
      filename: fileName,
    );

    // Create FormData for multipart upload
    final formData = FormData.fromMap({
      'image': multipartFile,
      if (caption != null) 'caption': caption,
      if (order != null) 'order': order,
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
      '/schools/$schoolId/upload-image/',
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );

    return response.data as Map<String, dynamic>;
  }

  /// Get school gallery images
  Future<Map<String, dynamic>> getGallery(String schoolId) async {
    final token = await _tokenManager.getAccessToken();

    final dio = Dio(BaseOptions(
      baseUrl: 'https://api.scoovapro.com/api/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ));

    final response = await dio.get('/schools/$schoolId/gallery/');
    return response.data as Map<String, dynamic>;
  }

  /// Remove school image
  Future<Map<String, dynamic>> removeImage(
    String schoolId,
    String imageId,
  ) async {
    final token = await _tokenManager.getAccessToken();

    final dio = Dio(BaseOptions(
      baseUrl: 'https://api.scoovapro.com/api/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ));

    final response =
        await dio.delete('/schools/$schoolId/remove-image/$imageId/');
    return response.data as Map<String, dynamic>;
  }
}
