import '../../../../core/utils/result.dart';
import '../entities/app_config.dart';
import '../repositories/app_config_repository.dart';

/// Use case for getting app configuration
class GetAppConfigUseCase {
  final AppConfigRepository repository;

  GetAppConfigUseCase(this.repository);

  Future<Result<AppConfig>> execute({
    String? platform,
    String? etag,
    String? lastModified,
  }) async {
    return await repository.getAppConfig(
      platform: platform,
      etag: etag,
      lastModified: lastModified,
    );
  }
}

