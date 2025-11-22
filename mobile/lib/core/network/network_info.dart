import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Network information service
abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected async {
    try {
      final result = await connectivity.checkConnectivity();
      final hasConnection = result != ConnectivityResult.none;

      if (kDebugMode) {
        debugPrint(
            'NetworkInfo: Connectivity result: $result, hasConnection: $hasConnection');
      }

      // Return true if we have any network connection
      // Let the actual API calls handle real connectivity issues
      // This prevents false negatives when connectivity check is too strict
      return hasConnection;
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
            'NetworkInfo: Connectivity check failed: $e, assuming connected');
      }
      // If connectivity check fails, assume connected
      // Let Dio handle the actual network errors with proper error messages
      return true;
    }
  }
}
