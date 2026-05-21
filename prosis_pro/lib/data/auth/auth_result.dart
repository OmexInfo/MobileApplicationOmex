class AuthResult {
  final bool isSuccess;
  final String? errorMessage;

  /// Server message on success (e.g. forgot-password confirmation).
  final String? successMessage;

  const AuthResult.success([this.successMessage]) : isSuccess = true, errorMessage = null;

  const AuthResult.failure(String message) : isSuccess = false, errorMessage = message, successMessage = null;
}
