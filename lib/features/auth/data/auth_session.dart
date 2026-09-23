/// Sesión de autenticación obtenida del backend.
class AuthSession {
  const AuthSession({required this.token, this.expiresAt});

  /// JWT emitido por la API.
  final String token;

  /// Fecha de expiración del token, cuando el backend la indique.
  final DateTime? expiresAt;
}