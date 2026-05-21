/// Shared validation for login and account forms.
abstract final class InputValidators {
  static final RegExp _email = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static bool isValidEmail(String value) => _email.hasMatch(value.trim());

  static String? email(String? value, {required String emptyMessage, required String invalidMessage}) {
    if (value == null || value.trim().isEmpty) return emptyMessage;
    if (!isValidEmail(value)) return invalidMessage;
    return null;
  }

  static String? password(String? value, {required String emptyMessage, required String tooShortMessage, int minLength = 6}) {
    if (value == null || value.isEmpty) return emptyMessage;
    if (value.length < minLength) return tooShortMessage;
    if (value.length > 256) return tooShortMessage;
    return null;
  }
}
