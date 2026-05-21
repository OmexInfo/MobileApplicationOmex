import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _kAccessToken = 'access_token';
const _kUserProfile = 'user_profile_json';

/// Persists auth secrets in the platform keychain / encrypted storage.
class AuthTokenStore {
  AuthTokenStore({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() => _storage.read(key: _kAccessToken);

  Future<void> saveAccessToken(String token) => _storage.write(key: _kAccessToken, value: token);

  /// Optional profile from login `data.user` (JSON object).
  Future<void> saveUserProfileJson(Map<String, dynamic> user) async {
    await _storage.write(key: _kUserProfile, value: jsonEncode(user));
  }

  Future<Map<String, dynamic>?> readUserProfile() async {
    final raw = await _storage.read(key: _kUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return null;
  }

  Future<void> clear() async {
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kUserProfile);
  }

  Future<bool> hasSession() async {
    final t = await readAccessToken();
    return t != null && t.isNotEmpty;
  }
}
