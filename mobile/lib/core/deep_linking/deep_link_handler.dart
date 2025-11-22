import 'package:go_router/go_router.dart';
import 'package:uni_links/uni_links.dart';
import 'dart:async';
import '../../data/api_services/deep_link_api_service.dart';
import '../di/injection.dart' show getIt;
import '../utils/device_info_helper.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

/// Deep link handler service
/// Handles incoming deep links and navigates to appropriate screens
class DeepLinkHandler {
  final DeepLinkAPI _deepLinkAPI;
  final GoRouter _router;
  StreamSubscription<String?>? _linkSubscription;
  StreamSubscription<Uri?>? _uriSubscription;

  DeepLinkHandler(this._router) : _deepLinkAPI = getIt<DeepLinkAPI>();

  /// Initialize deep link listening
  Future<void> initialize() async {
    try {
      // Listen for initial link (app opened from link)
      final initialLink = await getInitialLink();
      if (initialLink != null) {
        _handleDeepLink(initialLink);
      }

      // Listen for links while app is running
      _linkSubscription = linkStream.listen(
        (String? link) {
          if (link != null) {
            _handleDeepLink(link);
          }
        },
        onError: (err) {
          _logger.e('Deep link error: $err');
        },
      );

      // Listen for URI links (universal links)
      _uriSubscription = uriLinkStream.listen(
        (Uri? uri) {
          if (uri != null) {
            _handleDeepLink(uri.toString());
          }
        },
        onError: (err) {
          _logger.e('URI link error: $err');
        },
      );
    } catch (e) {
      _logger.e('Failed to initialize deep linking: $e');
    }
  }

  /// Handle a deep link
  Future<void> _handleDeepLink(String link) async {
    try {
      _logger.i('Processing deep link: $link');

      // Validate the deep link with backend
      final validationResult = await _deepLinkAPI.validate({'link': link});

      if (validationResult['valid'] != true) {
        _logger.w('Invalid deep link: ${validationResult['error']}');
        return;
      }

      final type = validationResult['type'] as String?;
      final resourceId = validationResult['resource_id'] as String?;
      final requiresAuth = validationResult['requires_auth'] as bool? ?? false;
      final metadata =
          validationResult['metadata'] as Map<String, dynamic>? ?? {};

      if (type == null || resourceId == null) {
        _logger.w('Deep link missing type or resource_id');
        return;
      }

      // Process the deep link
      final processResult = await _deepLinkAPI.process({
        'link': link,
        'device_id': await _getDeviceId(),
        'platform': await _getPlatform(),
        'app_version': await _getAppVersion(),
      });

      // Navigate based on type
      await _navigateToResource(
        type: type,
        resourceId: resourceId,
        metadata: metadata,
        requiresAuth: requiresAuth,
        processResult: processResult,
      );
    } catch (e) {
      _logger.e('Error handling deep link: $e');
    }
  }

  /// Navigate to the appropriate screen based on deep link type
  Future<void> _navigateToResource({
    required String type,
    required String resourceId,
    required Map<String, dynamic> metadata,
    required bool requiresAuth,
    required Map<String, dynamic> processResult,
  }) async {
    try {
      switch (type) {
        case 'school':
          _router.push('/schools/$resourceId');
          break;

        case 'person':
          _router.push('/people/$resourceId');
          break;

        case 'review':
          // Navigate to review detail if route exists
          // For now, navigate to school reviews
          if (processResult['resource'] != null) {
            final resource = processResult['resource'] as Map<String, dynamic>;
            final schoolId = resource['school_id'] as String?;
            if (schoolId != null) {
              _router.push('/schools/$schoolId/reviews');
            }
          }
          break;

        case 'survey':
          final token = metadata['token'] as String?;
          if (token != null) {
            _router.go('/surveys/$resourceId?token=$token');
          } else {
            _router.go('/surveys/$resourceId');
          }
          break;

        case 'claim':
          _router.push('/schools/$resourceId/claim');
          break;

        case 'auth':
          final authType = metadata['type'] as String?;
          if (authType == 'reset_password') {
            final token = metadata['token'] as String?;
            if (token != null) {
              _router.go('/reset-password?token=$token');
            }
          }
          break;

        default:
          _logger.w('Unknown deep link type: $type');
      }
    } catch (e) {
      _logger.e('Error navigating from deep link: $e');
    }
  }

  /// Get device ID using DeviceInfoHelper
  Future<String> _getDeviceId() async {
    try {
      return await DeviceInfoHelper.getDeviceId();
    } catch (e) {
      _logger.w('Failed to get device ID: $e');
      return 'unknown';
    }
  }

  /// Get platform using DeviceInfoHelper
  Future<String> _getPlatform() async {
    try {
      return DeviceInfoHelper.getPlatform();
    } catch (e) {
      _logger.w('Failed to get platform: $e');
      return 'unknown';
    }
  }

  /// Get app version using DeviceInfoHelper
  Future<String> _getAppVersion() async {
    try {
      final version = await DeviceInfoHelper.getAppVersion();
      return version ?? '1.0.0';
    } catch (e) {
      _logger.w('Failed to get app version: $e');
      return '1.0.0';
    }
  }

  /// Dispose resources
  void dispose() {
    _linkSubscription?.cancel();
    _uriSubscription?.cancel();
  }
}
