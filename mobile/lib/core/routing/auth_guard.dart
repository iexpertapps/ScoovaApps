import 'package:go_router/go_router.dart';
import '../../core/tokens/token_manager.dart';

/// Authentication guard for protected routes
class AuthGuard {
  static Future<String?> checkAuth(
    GoRouterState state,
    TokenManager tokenManager,
  ) async {
    final token = await tokenManager.getAccessToken();
    final currentPath = state.uri.path;
    
    // If no token and trying to access protected route, redirect to login
    if (token == null && _isProtectedRoute(currentPath)) {
      return '/login';
    }
    
    // If has token and trying to access auth routes, redirect to dashboard
    if (token != null && _isAuthRoute(currentPath)) {
      return '/dashboard';
    }
    
    // If has token and trying to access dashboard, allow it
    if (token != null && currentPath == '/dashboard') {
      return null; // Allow navigation to dashboard
    }
    
    return null; // Allow navigation
  }
  
  static bool _isProtectedRoute(String path) {
    return path.startsWith('/dashboard') ||
           path.startsWith('/profile') ||
           path.startsWith('/subscription') ||
           path.startsWith('/admin') ||
           path.startsWith('/surveys');
  }
  
  static bool _isAuthRoute(String path) {
    return path == '/login' ||
           path == '/register' ||
           path == '/onboarding';
  }
}

