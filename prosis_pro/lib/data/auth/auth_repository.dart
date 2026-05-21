import 'package:dio/dio.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/core/user_display_prefs.dart';
import 'package:prosis_pro/core/input_validators.dart';
import 'package:prosis_pro/data/auth/auth_paths.dart';
import 'package:prosis_pro/data/auth/auth_result.dart';
import 'package:prosis_pro/data/auth/auth_token_store.dart';
import 'package:prosis_pro/data/network/api_client.dart';
import 'package:prosis_pro/data/network/api_envelope.dart';
import 'package:prosis_pro/data/network/api_exception.dart';

class AuthRepository {
  AuthRepository({required AuthTokenStore tokenStore, ApiClient? apiClient})
    : _tokenStore = tokenStore,
      _apiClient = apiClient;

  final AuthTokenStore _tokenStore;
  final ApiClient? _apiClient;

  Future<bool> hasSession() => _tokenStore.hasSession();

  Future<void> logout() async {
    await _tokenStore.clear();
    await UserDisplayPrefs.clear();
  }

  Future<Map<String, dynamic>?> fetchProfile() async {
    final cached = await _tokenStore.readUserProfile();
    if (cached != null) {
      await UserDisplayPrefs.writeFromProfile(cached);
    }
    if (!AppConfig.hasBackend) {
      return cached;
    }
    final client = _apiClient;
    if (client == null) return cached;
    try {
      final response = await client.dio.get<dynamic>(AuthPaths.profile);
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null || !ApiEnvelope.isSuccess(root)) return cached;
      final data = ApiEnvelope.dataAsMap(root);
      final profileList = data?['profile'];
      if (profileList is! List || profileList.isEmpty) return cached;
      final first = profileList.first;
      if (first is! Map) return cached;
      final raw = first.map((k, v) => MapEntry(k.toString(), v));
      final normalized = <String, dynamic>{
        ...raw,
        'firstName': raw['strFirstName'] ?? raw['firstName'],
        'lastName': raw['strLastName'] ?? raw['lastName'],
        'email': raw['strEmail'] ?? raw['email'],
        'userName': raw['strUserName'] ?? raw['userName'],
      };
      await _tokenStore.saveUserProfileJson(normalized);
      await UserDisplayPrefs.writeFromProfile(normalized);
      return normalized;
    } on DioException {
      return cached;
    } catch (_) {
      return cached;
    }
  }

  /// ProsisPro: `POST /api/user/v1/login.ashx` with `{ username, password }`.
  /// Parses envelope `success` / `message` / `data.accessToken` and `data.user`.
  ///
  /// Local stub when no `API_BASE_URL`.
  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final user = username.trim();
    if (!InputValidators.isValidEmail(user)) {
      return const AuthResult.failure('Enter a valid email address.');
    }
    if (password.isEmpty || password.length < 6) {
      return const AuthResult.failure(
        'Password must be at least 6 characters.',
      );
    }

    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await _tokenStore.saveAccessToken(
        'local_${DateTime.now().millisecondsSinceEpoch}',
      );
      final localProfile = <String, dynamic>{
        'id': 0,
        'firstName': 'Local',
        'lastName': 'User',
        'email': user,
        'userName': user,
        'role': 'user',
      };
      await _tokenStore.saveUserProfileJson(localProfile);
      await UserDisplayPrefs.writeFromProfile(localProfile);
      return const AuthResult.success();
    }

    final client = _apiClient;
    if (client == null) {
      return const AuthResult.failure('API client is not configured.');
    }

    try {
      final response = await client.dio.post<dynamic>(
        AuthPaths.login,
        data: {'username': user, 'password': password},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) {
        return const AuthResult.failure('Invalid response from server.');
      }
      if (!ApiEnvelope.isSuccess(root)) {
        return AuthResult.failure(ApiEnvelope.failureMessage(root));
      }
      final data = ApiEnvelope.dataAsMap(root);
      final token =
          data?['accessToken'] as String? ??
          data?['access_token'] as String? ??
          data?['token'] as String?;
      if (token == null || token.isEmpty) {
        return const AuthResult.failure('Invalid response from server.');
      }
      await _tokenStore.saveAccessToken(token);
      final userRaw = data?['user'];
      if (userRaw is Map) {
        final userMap = userRaw.map((k, v) => MapEntry(k.toString(), v));
        await _tokenStore.saveUserProfileJson(userMap);
        await UserDisplayPrefs.writeFromProfile(userMap);
      }
      return AuthResult.success(ApiEnvelope.message(root));
    } on DioException catch (e) {
      return AuthResult.failure(ApiException.fromDio(e).message);
    } catch (e) {
      return AuthResult.failure(e.toString());
    }
  }

  /// ProsisPro: `POST /api/user/v1/forgot-password.ashx` with `{ username, email }`.
  Future<AuthResult> requestForgotPassword({
    required String username,
    required String email,
  }) async {
    final u = username.trim();
    final em = email.trim();
    if (!InputValidators.isValidEmail(u)) {
      return const AuthResult.failure('Enter a valid username email.');
    }
    if (!InputValidators.isValidEmail(em)) {
      return const AuthResult.failure('Enter a valid email address.');
    }

    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return AuthResult.success(
        'Account found. Please complete reset via your configured support flow.',
      );
    }

    final client = _apiClient;
    if (client == null) {
      return const AuthResult.failure('API client is not configured.');
    }

    try {
      final response = await client.dio.post<dynamic>(
        AuthPaths.forgotPassword,
        data: {'username': u, 'email': em},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) {
        return const AuthResult.failure('Invalid response from server.');
      }
      if (!ApiEnvelope.isSuccess(root)) {
        return AuthResult.failure(ApiEnvelope.failureMessage(root));
      }
      final msg = ApiEnvelope.message(root);
      return AuthResult.success(msg);
    } on DioException catch (e) {
      return AuthResult.failure(ApiException.fromDio(e).message);
    } catch (e) {
      return AuthResult.failure(e.toString());
    }
  }
}
