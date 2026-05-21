/// Compile-time configuration. Example:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.0.27/ProsisPro_API`
/// (no trailing slash required). Auth paths are under `/api/user/v1/`.
///
/// When [hasBackend] is true, login/forgot-password use the network. Dashboard and
/// bulletin still use local stubs unless you also set:
/// `--dart-define=INTEGRATE_DASHBOARD_BULLETIN_API=true`
/// (their HTTP paths are not the ProsisPro `.ashx` API yet).
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.0.27/ProsisPro_API',
  );
  static const String fileBaseUrl = 'http://71.87.5.35/aerastage';

  /// LAN host sometimes embedded in worksheet PDF URLs from the API.
  static const String worksheetPdfLanHost = '192.168.0.27';

  static const bool integrateDashboardBulletinApi = bool.fromEnvironment(
    'INTEGRATE_DASHBOARD_BULLETIN_API',
    defaultValue: false,
  );

  static bool get hasBackend => apiBaseUrl.isNotEmpty;

  static Uri? get apiBaseUri {
    if (!hasBackend) return null;
    return Uri.parse(
      apiBaseUrl.endsWith('/')
          ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
          : apiBaseUrl,
    );
  }

  /// Rewrites `http(s)://192.168.0.27/pdf/...` (etc.) to [fileBaseUrl] + path,
  /// e.g. `http://71.87.5.35/aerastage/pdf/...`.
  static String rewriteWorksheetPdfUrl(String url) {
    final trimmed = url.trim();
    final u = Uri.tryParse(trimmed);
    if (u == null || !u.hasScheme) return trimmed;
    if (u.host.toLowerCase() != worksheetPdfLanHost.toLowerCase()) {
      return trimmed;
    }
    final baseStr = fileBaseUrl.endsWith('/') ? fileBaseUrl : '$fileBaseUrl/';
    final base = Uri.parse(baseStr);
    var relative = u.path.startsWith('/') ? u.path.substring(1) : u.path;
    if (relative.startsWith('aerastage/')) {
      relative = relative.substring('aerastage/'.length);
    } else if (relative == 'aerastage') {
      relative = '';
    }
    var out = base.resolve(relative.isEmpty ? '' : relative);
    if (u.hasQuery) {
      out = out.replace(query: u.query);
    }
    if (u.hasFragment) {
      out = out.replace(fragment: u.fragment);
    }
    return out.toString();
  }

  static String get _fileBaseWithSlash {
    final b = fileBaseUrl.trim();
    return b.endsWith('/') ? b : '$b/';
  }

  /// Engine spec diagram [raw] from API: absolute URL, LAN URL, or relative file/path.
  /// Relative names resolve under [fileBaseUrl]`/Graphics/` (e.g. `.../aerastage/Graphics/HONDA%201.6L.gif`).
  static String resolveEngineDiagramImageUrl(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return t;
    final u = Uri.tryParse(t);
    if (u != null && u.hasScheme && u.host.isNotEmpty) {
      if (u.host.toLowerCase() == worksheetPdfLanHost.toLowerCase()) {
        return rewriteWorksheetPdfUrl(t);
      }
      return t;
    }
    final root = Uri.parse(_fileBaseWithSlash);
    var rel = t.startsWith('/') ? t.substring(1) : t;
    if (rel.toLowerCase().startsWith('graphics/')) {
      return root.resolve(rel).toString();
    }
    return root.resolve('Graphics/$rel').toString();
  }
}
