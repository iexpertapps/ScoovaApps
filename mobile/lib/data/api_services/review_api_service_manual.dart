import 'package:dio/dio.dart';
import '../../core/tokens/token_manager.dart';

/// Manual implementation for review image upload
/// This endpoint is implemented manually because Retrofit has issues
/// with MultipartFile serialization in code generation
class ReviewAPIManual {
  final TokenManager _tokenManager;
  
  ReviewAPIManual(this._tokenManager);
  
  /// Upload image for a review
  /// This is a manual implementation to avoid Retrofit code generation issues
  /// with MultipartFile in Retrofit
  Future<Map<String, dynamic>> uploadImage(
    String reviewId,
    MultipartFile image, {
    String? caption,
    int? order,
  }) async {
    // Create FormData for multipart upload
    final formData = FormData.fromMap({
      'image': image,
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
      '/reviews/$reviewId/images/',
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );
    
    return response.data as Map<String, dynamic>;
  }
}

