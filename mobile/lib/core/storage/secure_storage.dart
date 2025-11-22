import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure storage for sensitive data (tokens only)
/// 
/// GDPR Compliance Note:
/// - Only stores authentication tokens locally
/// - No user data is stored on device
/// - All user data is stored in UK-based backend servers
/// - Tokens are encrypted at rest using platform secure storage
abstract class SecureStorage {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
  Future<void> clear();
}

class SecureStorageImpl implements SecureStorage {
  final FlutterSecureStorage _storage;
  
  SecureStorageImpl(this._storage);
  
  @override
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }
  
  @override
  Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }
  
  @override
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }
  
  @override
  Future<void> clear() async {
    await _storage.deleteAll();
  }
}

