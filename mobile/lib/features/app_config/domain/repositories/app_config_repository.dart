import '../../../../core/utils/result.dart';
import '../entities/app_config.dart';

/// Repository interface for app configuration
abstract class AppConfigRepository {
  Future<Result<AppConfig>> getAppConfig({
    String? platform,
    String? etag,
    String? lastModified,
  });
}

