import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/tokens/token_manager.dart';
import '../../../../core/utils/device_info_helper.dart';
import '../../../../core/config/app_config.dart';
import '../../../../data/api_services/auth_api_service.dart';
import '../../../../data/api_services/profile_api_service.dart';
import '../models/user_dto.dart';

/// Remote data source for authentication
abstract class AuthRemoteDataSource {
  Future<UserDTO> login(Map<String, dynamic> data);
  Future<UserDTO> register(Map<String, dynamic> data);
  Future<UserDTO> loginWithGoogle();
  Future<UserDTO> loginWithApple();
  Future<void> logout();
  Future<UserDTO?> getCurrentUser();
  Future<bool> isAuthenticated();
  Future<void> verifyEmail(String token);
  Future<void> refreshToken();
  Future<void> forgotPassword({required String email});
  Future<void> resetPassword({
    required String token,
    required String newPassword,
    required String newPassword2,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final AuthAPI api;
  final ProfileAPI profileApi;
  final TokenManager tokenManager;

  AuthRemoteDataSourceImpl(this.api, this.profileApi, this.tokenManager);

  @override
  Future<UserDTO> login(Map<String, dynamic> data) async {
    try {
      final response = await api.login(data);

      // Debug: Log the response structure
      debugPrint('Login API Response: $response');

      // API response format: { "success": true, "data": { "user": {...}, "access": "...", "refresh": "..." } }
      // Or direct format: { "user": {...}, "access_token": "...", "refresh_token": "..." }

      Map<String, dynamic>? userData;
      String? accessToken;
      String? refreshToken;

      // Check for nested data structure (new API format)
      if (response['data'] != null &&
          response['data'] is Map<String, dynamic>) {
        final dataMap = response['data'] as Map<String, dynamic>;
        debugPrint('Found nested data structure');
        final userValue = dataMap['user'];
        if (userValue is Map<String, dynamic>) {
          userData = userValue;
        }

        // Tokens can be in different locations:
        // 1. Nested in tokens object: data['tokens']['access'] and data['tokens']['refresh']
        // 2. Directly in data: data['access'] and data['refresh']
        if (dataMap['tokens'] != null &&
            dataMap['tokens'] is Map<String, dynamic>) {
          final tokensMap = dataMap['tokens'] as Map<String, dynamic>;
          accessToken = tokensMap['access']?.toString();
          refreshToken = tokensMap['refresh']?.toString();
          debugPrint(
              'Tokens from nested tokens object: access=$accessToken, refresh=$refreshToken');
        } else {
          // Fallback to direct access in data
          accessToken = dataMap['access']?.toString();
          refreshToken = dataMap['refresh']?.toString();
          debugPrint(
              'Tokens from direct data: access=$accessToken, refresh=$refreshToken');
        }
      }
      // Check for direct structure (legacy format)
      else if (response['user'] != null) {
        debugPrint('Found direct structure');
        final userValue = response['user'];
        if (userValue is Map<String, dynamic>) {
          userData = userValue;
        }
        accessToken = response['access_token']?.toString() ??
            response['access']?.toString();
        refreshToken = response['refresh_token']?.toString() ??
            response['refresh']?.toString();
        debugPrint(
            'Tokens from direct: access=$accessToken, refresh=$refreshToken');
      }

      if (userData != null && userData.isNotEmpty) {
        final user = UserDTO.fromJson(userData);

        // Store tokens - ensure they're not empty
        if (accessToken != null && accessToken.isNotEmpty) {
          debugPrint(
              'Saving access token: ${accessToken.substring(0, accessToken.length > 20 ? 20 : accessToken.length)}...');
          await tokenManager.saveAccessToken(accessToken);

          // Verify token was saved
          final savedToken = await tokenManager.getAccessToken();
          debugPrint(
              'Token saved verification: ${savedToken != null && savedToken.isNotEmpty}');
        } else {
          debugPrint('WARNING: Access token is null or empty!');
        }

        if (refreshToken != null && refreshToken.isNotEmpty) {
          debugPrint('Saving refresh token');
          await tokenManager.saveRefreshToken(refreshToken);
        } else {
          debugPrint('WARNING: Refresh token is null or empty!');
        }

        return user;
      }
      throw const ServerFailure('Login failed: Invalid response from server');
    } on DioException catch (e) {
      // Extract error message from DioException
      String errorMessage = 'Login failed';

      if (e.response != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          // Try to extract error message from response
          errorMessage = responseData['message'] ??
              responseData['error'] ??
              responseData['detail'] ??
              responseData['non_field_errors']?.toString() ??
              'Login failed';

          // Handle non_field_errors array
          if (responseData['non_field_errors'] is List) {
            final errors = responseData['non_field_errors'] as List;
            if (errors.isNotEmpty) {
              errorMessage = errors.first.toString();
            }
          }
        } else if (responseData is String) {
          errorMessage = responseData;
        }
      } else if (e.message != null) {
        errorMessage = e.message!;
      }

      throw ServerFailure(errorMessage);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<UserDTO> register(Map<String, dynamic> data) async {
    try {
      final response = await api.register(data);

      // API returns Map<String, dynamic> directly
      if (response['user'] != null) {
        final user = UserDTO.fromJson(response['user'] as Map<String, dynamic>);

        // Store tokens
        if (response['access_token'] != null) {
          await tokenManager
              .saveAccessToken(response['access_token'] as String);
        }
        if (response['refresh_token'] != null) {
          await tokenManager
              .saveRefreshToken(response['refresh_token'] as String);
        }

        return user;
      }
      throw const ServerFailure('Registration failed');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<UserDTO> loginWithGoogle() async {
    try {
      // Initialize Google Sign In
      final googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
        clientId: AppConfig.googleClientId.isNotEmpty
            ? AppConfig.googleClientId
            : null,
      );

      // Sign in with Google
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw const ServerFailure('Google sign in cancelled');
      }

      // Get authentication details
      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;

      if (accessToken == null) {
        throw const ServerFailure('Failed to get Google access token');
      }

      // Get device info
      final deviceInfo = await DeviceInfoHelper.getDeviceInfoMap();

      // Prepare request body
      final requestBody = {
        'access_token': accessToken,
        ...deviceInfo,
      };

      // Call API
      final response = await api.oauthGoogle(requestBody);

      // API returns Map<String, dynamic> directly
      if (response['user'] != null || response['data']?['user'] != null) {
        final userData = response['user'] ?? response['data']?['user'];
        final user = UserDTO.fromJson(userData as Map<String, dynamic>);

        // Store tokens
        if (response['access_token'] != null ||
            response['data']?['access'] != null) {
          final token = response['access_token'] ?? response['data']?['access'];
          await tokenManager.saveAccessToken(token as String);
        }
        if (response['refresh_token'] != null ||
            response['data']?['refresh'] != null) {
          final refreshToken =
              response['refresh_token'] ?? response['data']?['refresh'];
          await tokenManager.saveRefreshToken(refreshToken as String);
        }

        return user;
      }
      throw const ServerFailure('Google login failed');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Google login failed: ${e.toString()}');
    }
  }

  @override
  Future<UserDTO> loginWithApple() async {
    try {
      // Check if Apple Sign In is available
      if (!Platform.isIOS && !Platform.isMacOS) {
        throw const ServerFailure(
            'Apple Sign In is only available on iOS and macOS');
      }

      // Request Apple ID credential
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // Get device info
      final deviceInfo = await DeviceInfoHelper.getDeviceInfoMap();

      // Prepare request body
      final requestBody = {
        'identity_token': appleCredential.identityToken,
        'authorization_code': appleCredential.authorizationCode,
        ...deviceInfo,
      };

      // Call API
      final response = await api.oauthApple(requestBody);

      // API returns Map<String, dynamic> directly
      if (response['user'] != null || response['data']?['user'] != null) {
        final userData = response['user'] ?? response['data']?['user'];
        final user = UserDTO.fromJson(userData as Map<String, dynamic>);

        // Store tokens
        if (response['access_token'] != null ||
            response['data']?['access'] != null) {
          final token = response['access_token'] ?? response['data']?['access'];
          await tokenManager.saveAccessToken(token as String);
        }
        if (response['refresh_token'] != null ||
            response['data']?['refresh'] != null) {
          final refreshToken =
              response['refresh_token'] ?? response['data']?['refresh'];
          await tokenManager.saveRefreshToken(refreshToken as String);
        }

        return user;
      }
      throw const ServerFailure('Apple login failed');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Apple login failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      // API requires a body (can be empty)
      await api.logout(<String, dynamic>{});
      await tokenManager.clearTokens();
    } catch (e) {
      // Clear tokens even if API call fails
      await tokenManager.clearTokens();
      throw ServerFailure('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<UserDTO?> getCurrentUser() async {
    try {
      final userModel = await api.getCurrentUser();
      // Convert UserModel to UserDTO via JSON
      return UserDTO.fromJson(userModel.toJson());
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await tokenManager.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> verifyEmail(String token) async {
    try {
      // Email verification endpoint doesn't exist in AuthAPI
      // This would need to be added to the API service or handled differently
      // For now, throw unimplemented error
      throw const ServerFailure('Email verification not implemented in API');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Email verification failed: ${e.toString()}');
    }
  }

  @override
  Future<void> refreshToken() async {
    try {
      final refreshToken = await tokenManager.getRefreshToken();
      if (refreshToken == null) {
        throw const AuthFailure('No refresh token available');
      }

      final response = await api.refreshToken({'refresh': refreshToken});
      if (response['access_token'] != null) {
        await tokenManager.saveAccessToken(response['access_token'] as String);
      }
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw ServerFailure('Token refresh failed: ${e.toString()}');
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      final response = await profileApi.forgotPassword({'email': email});
      if (response['success'] != true && response['message'] == null) {
        throw const ServerFailure('Forgot password request failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Forgot password failed: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
    required String newPassword2,
  }) async {
    try {
      final response = await profileApi.resetPassword({
        'token': token,
        'new_password': newPassword,
        'new_password2': newPassword2,
      });
      if (response['success'] != true && response['message'] == null) {
        throw const ServerFailure('Reset password failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Reset password failed: ${e.toString()}');
    }
  }
}
