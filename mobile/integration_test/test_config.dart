/// Test Configuration for Integration Tests
/// 
/// Production credentials for integration testing
class TestConfig {
  // Production user credentials for login tests
  static const String testEmail = 'iamsyedzia@gmail.com';
  static const String testPassword = 'Sadaat@81';
  
  // Admin credentials for admin-specific tests
  static const String adminEmail = 'admin@scoovapro.com';
  static const String adminPassword = 'admin123';
  
  // Invalid credentials for error testing
  static const String invalidEmail = 'invalid@example.com';
  static const String invalidPassword = 'WrongPassword123!';
  
  // Test school data for review tests
  static const String testSchoolName = 'Test International School';
  static const String testSchoolId = ''; // Will be populated from API response
  
  // Test survey data
  static const String testSurveyId = ''; // Will be populated from API response
  static const String testSurveyToken = ''; // Will be populated from deep link
  
  // Device ID for anonymous reviews (will be generated dynamically)
  static String get deviceId => 'test_device_${DateTime.now().millisecondsSinceEpoch}';
  
  // API Configuration (Production)
  static const String apiBaseUrl = 'https://scoovapro-production.up.railway.app/api/v1';
  static const String backendUrl = 'https://scoovapro-production.up.railway.app';
  static const String frontendUrl = 'https://scoova-pro.vercel.app';
  static const String devApiBaseUrl = 'http://localhost:8000/api/v1';
  
  // Database Configuration (Backend only - DO NOT use in mobile tests)
  // DATABASE_PUBLIC_URL=postgresql://postgres:aJpNmtCLmpZsaHFCOmRBtuXyKNzeoQIn@yamabiko.proxy.rlwy.net:26544/railway
  
  // Test timeout durations
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration uiTimeout = Duration(seconds: 10);
}

