import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../data/api_services/app_config_api_service.dart';
import '../models/app_config_dto.dart';

/// Remote data source for app configuration
abstract class AppConfigRemoteDataSource {
  Future<AppConfigDTO> getAppConfig({
    String? platform,
    String? etag,
    String? lastModified,
  });
}

class AppConfigRemoteDataSourceImpl implements AppConfigRemoteDataSource {
  final AppConfigAPI api;
  final NetworkInfo networkInfo;

  AppConfigRemoteDataSourceImpl({
    required this.api,
    required this.networkInfo,
  });

  @override
  Future<AppConfigDTO> getAppConfig({
    String? platform,
    String? etag,
    String? lastModified,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkFailure('No internet connection');
    }

    try {
      final response = await api.getAppConfig(
        platform: platform,
        etag: etag,
        lastModified: lastModified,
      );
      return AppConfigDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load app configuration: ${e.toString()}');
    }
  }
}

