import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/repositories/app_config_repository.dart';
import '../datasources/app_config_remote_datasource.dart';

class AppConfigRepositoryImpl implements AppConfigRepository {
  final AppConfigRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AppConfigRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Result<AppConfig>> getAppConfig({
    String? platform,
    String? etag,
    String? lastModified,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final dto = await remoteDataSource.getAppConfig(
          platform: platform,
          etag: etag,
          lastModified: lastModified,
        );
        return Success(dto.toEntity());
      } catch (e) {
        if (e is Failure) {
          return FailureResult(e);
        }
        return FailureResult(UnknownFailure(e.toString()));
      }
    } else {
      return const FailureResult(
        NetworkFailure('No internet connection'),
      );
    }
  }
}

