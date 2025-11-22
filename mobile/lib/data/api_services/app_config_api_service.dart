import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'app_config_api_service.g.dart';

/// App Configuration API Service
/// Provides dynamic configuration for Flutter mobile apps including:
/// - Brand colors from SCOOVA Design System
/// - Feature flags
/// - Third-party service configurations (Stripe, Apple, Google, Firebase)
/// - App versioning
/// - URLs (privacy policy, terms, help center)
@RestApi()
abstract class AppConfigAPI {
  factory AppConfigAPI(Dio dio, {String baseUrl}) = _AppConfigAPI;
  
  /// Get app configuration
  /// 
  /// [platform] - Platform type: `ios`, `android`, `web`, or `all` (default: `all`)
  /// 
  /// Supports HTTP caching with ETag and Last-Modified headers
  @GET('/app-config/')
  Future<Map<String, dynamic>> getAppConfig({
    @Query('platform') String? platform,
    @Header('If-None-Match') String? etag,
    @Header('If-Modified-Since') String? lastModified,
  });
}

