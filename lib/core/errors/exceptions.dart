/// ═══════════════════════════════════════════════════════════════
/// 🚨 Core Exceptions
/// ═══════════════════════════════════════════════════════════════
library;

/// Base application exception.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Authentication-related exception.
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Server / network exception.
class ServerException extends AppException {
  const ServerException(super.message);
}
