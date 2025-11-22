import 'package:package_info_plus/package_info_plus.dart';

class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://scoovapro-production.up.railway.app/api/v1',
  );
  
  static const String devApiBaseUrl = 'http://localhost:8000/api/v1';
  
  static const String appName = 'Scoova';
  static const String appScheme = 'scoova';
  static const String universalLinkDomain = 'app.scoovapro.com';
  
  // Firebase
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: '',
  );
  
  // Stripe
  static const String stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue: '',
  );
  
  // OAuth
  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );
  
  static const String appleClientId = String.fromEnvironment(
    'APPLE_CLIENT_ID',
    defaultValue: '',
  );
  
  static bool get isProduction => apiBaseUrl.contains('api.scoovapro.com');
  static bool get isDevelopment => !isProduction;
  
  static Future<PackageInfo> getPackageInfo() async {
    return await PackageInfo.fromPlatform();
  }
  
  static Future<String> getAppVersion() async {
    final packageInfo = await getPackageInfo();
    return '${packageInfo.version}+${packageInfo.buildNumber}';
  }
}

