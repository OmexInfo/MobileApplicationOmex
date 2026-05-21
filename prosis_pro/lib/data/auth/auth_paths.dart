/// Paths under [AppConfig] base URL (e.g. `http://host/ProsisPro_API`).
abstract final class AuthPaths {
  static const login = '/api/user/v1/login.ashx';
  static const forgotPassword = '/api/user/v1/forgot-password.ashx';
  static const profile = '/api/user/v1/settings/profile.ashx';
}
