import '../../../../core/utils/result.dart';
import '../entities/user.dart';

/// Auth repository interface (Domain layer)
abstract class AuthRepository {
  /// Login with email and password
  Future<Result<User>> login({
    required String email,
    required String password,
    Map<String, dynamic>? deviceInfo,
  });
  
  /// Register new user
  Future<Result<User>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    Map<String, dynamic>? deviceInfo,
  });
  
  /// Login with Google
  Future<Result<User>> loginWithGoogle();
  
  /// Login with Apple
  Future<Result<User>> loginWithApple();
  
  /// Logout
  Future<Result<void>> logout();
  
  /// Get current user
  Future<Result<User?>> getCurrentUser();
  
  /// Check if user is authenticated
  Future<Result<bool>> isAuthenticated();
  
  /// Verify email
  Future<Result<void>> verifyEmail(String token);
  
  /// Refresh access token
  Future<Result<void>> refreshToken();
  
  /// Forgot password
  Future<Result<void>> forgotPassword({required String email});
  
  /// Reset password
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
    required String newPassword2,
  });
}

