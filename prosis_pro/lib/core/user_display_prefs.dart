import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight copy of user display fields for fast drawer/sidebar paint.
/// Backed by [SharedPreferences]; secure profile JSON remains in [AuthTokenStore].
class UserDisplayPrefs {
  static const _kFirst = 'dash_user_first_name';
  static const _kLast = 'dash_user_last_name';
  static const _kEmail = 'dash_user_email';
  static const _kUserName = 'dash_user_username';

  static String _str(dynamic v) => v?.toString().trim() ?? '';

  /// Persists first name, last name, email (and username when present) for UI.
  static Future<void> writeFromProfile(Map<String, dynamic> p) async {
    final first = _str(p['firstName'] ?? p['strFirstName'] ?? p['fname']);
    final last = _str(p['lastName'] ?? p['strLastName'] ?? p['lname']);
    final email = _str(p['email'] ?? p['strEmail']);
    final userName = _str(p['userName'] ?? p['strUserName'] ?? p['username']);
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kFirst, first);
    await sp.setString(_kLast, last);
    await sp.setString(_kEmail, email);
    await sp.setString(_kUserName, userName);
  }

  /// Map suitable for existing `_profileDisplayName` / `_profileEmail` helpers.
  static Future<Map<String, dynamic>?> readAsProfileMap() async {
    final sp = await SharedPreferences.getInstance();
    final first = sp.getString(_kFirst) ?? '';
    final last = sp.getString(_kLast) ?? '';
    final email = sp.getString(_kEmail) ?? '';
    final userName = sp.getString(_kUserName) ?? '';
    if (first.isEmpty &&
        last.isEmpty &&
        email.isEmpty &&
        userName.isEmpty) {
      return null;
    }
    return <String, dynamic>{
      'firstName': first,
      'lastName': last,
      'email': email,
      if (userName.isNotEmpty) 'userName': userName,
    };
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kFirst);
    await sp.remove(_kLast);
    await sp.remove(_kEmail);
    await sp.remove(_kUserName);
  }
}
