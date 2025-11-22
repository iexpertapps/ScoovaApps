import 'dart:io';
import 'package:dio/dio.dart';
import 'app_error.dart';

class ErrorHandler {
  static AppError handle(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    }
    
    return AppError(
      type: AppErrorType.unknown,
      message: error.toString(),
      originalError: error,
    );
  }
  
  static AppError _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppError(
          type: AppErrorType.network,
          message: 'Connection timeout. Please check your internet connection.',
          originalError: error,
        );
      
      case DioExceptionType.connectionError:
        // This occurs when device has network but can't reach the server
        return AppError(
          type: AppErrorType.network,
          message: 'Cannot connect to server. Please check your internet connection and try again.',
          originalError: error,
        );
        
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = _extractErrorMessage(error.response?.data);
        
        if (statusCode == 401) {
          return AppError(
            type: AppErrorType.authentication,
            message: message ?? 'Authentication failed. Please login again.',
            statusCode: statusCode,
            originalError: error,
          );
        } else if (statusCode == 403) {
          return AppError(
            type: AppErrorType.authorization,
            message: message ?? 'You do not have permission to perform this action.',
            statusCode: statusCode,
            originalError: error,
          );
        } else if (statusCode == 400 || statusCode == 422) {
          return AppError(
            type: AppErrorType.validation,
            message: message ?? 'Invalid request. Please check your input.',
            statusCode: statusCode,
            originalError: error,
          );
        } else if (statusCode != null && statusCode >= 500) {
          return AppError(
            type: AppErrorType.server,
            message: message ?? 'Server error. Please try again later.',
            statusCode: statusCode,
            originalError: error,
          );
        }
        break;
        
      case DioExceptionType.cancel:
        return AppError(
          type: AppErrorType.network,
          message: 'Request cancelled.',
          originalError: error,
        );
        
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return AppError(
            type: AppErrorType.network,
            message: 'No internet connection. Please check your network.',
            originalError: error,
          );
        }
        // Provide more context for unknown errors
        final errorMessage = error.message ?? error.error?.toString() ?? 'Unknown error';
        return AppError(
          type: AppErrorType.network,
          message: 'Network error: $errorMessage',
          originalError: error,
        );
        
      default:
        break;
    }
    
    return AppError(
      type: AppErrorType.unknown,
      message: error.message ?? 'An unexpected error occurred.',
      originalError: error,
    );
  }
  
  static String? _extractErrorMessage(dynamic data) {
    if (data == null) return null;
    
    if (data is Map<String, dynamic>) {
      // Try common error message fields
      if (data.containsKey('message')) {
        return data['message'] as String?;
      }
      if (data.containsKey('error')) {
        return data['error'] as String?;
      }
      if (data.containsKey('detail')) {
        return data['detail'] as String?;
      }
      
      // Try to extract from nested structure
      if (data.containsKey('data') && data['data'] is Map) {
        return _extractErrorMessage(data['data']);
      }
    }
    
    return null;
  }
}
