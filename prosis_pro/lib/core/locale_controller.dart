import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted app UI language. `null` [localeOverride] means follow system locale.
final class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();

  static const _prefKey = 'app_locale';

  Locale? _localeOverride;

  static const Set<String> _supportedLanguageCodes = <String>{
    'en',
    'es',
    'fr',
    'nl',
    'da',
    'de',
    'it',
    'sv',
  };

  /// Non-null when user chose a specific app language; null when following system.
  Locale? get localeOverride => _localeOverride;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw == null || raw == 'system') {
      _localeOverride = null;
    } else if (_supportedLanguageCodes.contains(raw)) {
      _localeOverride = Locale(raw);
    } else {
      _localeOverride = null;
    }
    notifyListeners();
  }

  /// Selection code for language sheet (`system` or a supported language code).
  String get selectionCode {
    if (_localeOverride == null) return 'system';
    return _localeOverride!.languageCode;
  }

  Future<void> setSelectionCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    if (_supportedLanguageCodes.contains(code)) {
      _localeOverride = Locale(code);
      await prefs.setString(_prefKey, code);
    } else {
      _localeOverride = null;
      await prefs.setString(_prefKey, 'system');
    }
    notifyListeners();
  }
}
