import 'package:dio/dio.dart';
import '../tokens/token_manager.dart';
import '../error_handling/error_handler.dart';

abstract class ApiClient {
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  });
  
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Options? options,
  });
  
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Options? options,
  });
  
  Future<Response<T>> delete<T>(
    String path, {
    Options? options,
  });
}

class ApiClientImpl implements ApiClient {
  final TokenManager _tokenManager;
  late final Dio _dio;
  
  // Production backend URL
  static const String baseUrl = 'https://scoovapro-production.up.railway.app/api/v1';
  static const String devBaseUrl = 'http://localhost:8000/api/v1';
  
  ApiClientImpl(this._tokenManager) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token if available
          final token = await _tokenManager.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // Handle token refresh on 401
          if (error.response?.statusCode == 401) {
            final refreshed = await _tokenManager.refreshAccessToken();
            if (refreshed) {
              // Retry request with new token
              final token = await _tokenManager.getAccessToken();
              error.requestOptions.headers['Authorization'] = 'Bearer $token';
              final response = await _dio.fetch(error.requestOptions);
              return handler.resolve(response);
            }
          }
          
          // Map to app error
          final appError = ErrorHandler.handle(error);
          return handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: error.type,
              error: appError,
            ),
          );
        },
      ),
    );
  }
  
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
  
  @override
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        options: options,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
  
  @override
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        options: options,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
  
  @override
  Future<Response<T>> delete<T>(
    String path, {
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        options: options,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}

