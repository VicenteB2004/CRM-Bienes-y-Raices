/// Tipo de error producido por la capa de red.
enum ApiExceptionType {
  /// El servidor respondió con un código de error HTTP.
  http,

  /// Error de conexión: red no disponible, timeout o servidor inaccesible.
  connection,

  /// Se recibió una respuesta con un contenido inesperado o inválido.
  invalidResponse,
}

/// Excepción lanzada por la capa de red cuando una solicitud falla.
class ApiException implements Exception {
  ApiException.http(int this.statusCode, [String? message])
    : type = ApiExceptionType.http,
      message = message ?? 'HTTP error $statusCode';

  ApiException.connection([String? message])
    : type = ApiExceptionType.connection,
      message = message ?? 'Connection error',
      statusCode = null;

  ApiException.invalidResponse([String? message])
    : type = ApiExceptionType.invalidResponse,
      message = message ?? 'Invalid response',
      statusCode = null;

  final ApiExceptionType type;
  final int? statusCode;
  final String message;

  @override
  String toString() {
    final code = statusCode == null ? '' : ' [$statusCode]';
    return 'ApiException$code: $message';
  }
}
