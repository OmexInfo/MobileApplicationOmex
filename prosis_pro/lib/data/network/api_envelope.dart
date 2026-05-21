import 'dart:convert';

/// ProsisPro-style JSON envelope: `{ success, message, errorCode, data }`.
abstract final class ApiEnvelope {
  /// Treats `true`, `1`, or `"true"` as success (some servers vary).
  static bool isSuccess(Map<String, dynamic> json) {
    final s = json['success'];
    return s == true || s == 1 || s == 'true';
  }

  /// Normalizes Dio [response.data] when the server returns JSON as a [String]
  /// (common for some `.ashx` handlers) or a [Map].
  static Map<String, dynamic>? decodeToMap(dynamic data) {
    if (data == null) return null;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.isEmpty) return null;
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {}
    }
    return null;
  }

  static String? message(Map<String, dynamic> json) {
    final m = json['message'];
    if (m is String && m.trim().isNotEmpty) return m.trim();
    return null;
  }

  static Map<String, dynamic>? dataAsMap(Map<String, dynamic> json) {
    final raw = json['data'];
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  /// When [isSuccess] is false, prefer API [message]; otherwise a generic line.
  static String failureMessage(Map<String, dynamic> json) {
    return message(json) ?? 'Request failed.';
  }
}
