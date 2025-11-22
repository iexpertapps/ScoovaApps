import 'dart:convert';
import '../storage/secure_storage.dart';
import '../network/api_client.dart';
import 'package:get_it/get_it.dart';

abstract class TokenManager {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens(String access, String refresh);
  Future<void> saveAccessToken(String token);
  Future<void> saveRefreshToken(String token);
  Future<void> clearTokens();
  Future<bool> refreshAccessToken();
  bool isTokenExpired(String token);
}

class TokenManagerImpl implements TokenManager {
  final SecureStorage _storage;
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  
  TokenManagerImpl(this._storage);
  
  @override
  Future<String?> getAccessToken() async {
    return await _storage.read(_accessTokenKey);
  }
  
  @override
  Future<String?> getRefreshToken() async {
    return await _storage.read(_refreshTokenKey);
  }
  
  @override
  Future<void> saveTokens(String access, String refresh) async {
    await _storage.write(_accessTokenKey, access);
    await _storage.write(_refreshTokenKey, refresh);
  }
  
  @override
  Future<void> saveAccessToken(String token) async {
    await _storage.write(_accessTokenKey, token);
  }
  
  @override
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(_refreshTokenKey, token);
  }
  
  @override
  Future<void> clearTokens() async {
    await _storage.delete(_accessTokenKey);
    await _storage.delete(_refreshTokenKey);
  }
  
  @override
  bool isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      
      final payload = parts[1];
      final normalized = base64.normalize(payload);
      final decoded = utf8.decode(base64.decode(normalized));
      final json = jsonDecode(decoded) as Map<String, dynamic>;
      
      final exp = json['exp'] as int?;
      if (exp == null) return true;
      
      final expirationDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expirationDate);
    } catch (e) {
      return true;
    }
  }
  
  @override
  Future<bool> refreshAccessToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) return false;
      
      final apiClient = GetIt.instance<ApiClient>();
      final response = await apiClient.post(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );
      
      if (response.statusCode == 200) {
        final newAccessToken = response.data['access'] as String;
        await _storage.write(_accessTokenKey, newAccessToken);
        return true;
      }
      
      return false;
    } catch (e) {
      return false;
    }
  }
}

