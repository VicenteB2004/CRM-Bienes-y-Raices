import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/auth_repository.dart';
import '../../data/auth_session.dart';

/// Estado del flujo de autenticación.
class AuthState {
  const AuthState({
    this.isLoading = false,
    this.session,
    this.error,
  });

  /// `true` mientras hay una solicitud de login en curso.
  final bool isLoading;

  /// Sesión activa cuando el login fue exitoso.
  final AuthSession? session;

  /// Error de la última operación, cuando existe.
  final Object? error;

  bool get hasSession => session != null;
}

/// Controlador del flujo de login de la aplicación.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  /// Inicia sesión. Ignora la llamada si ya hay una solicitud en curso.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (state.isLoading) {
      return;
    }
    state = const AuthState(isLoading: true);
    try {
      final session = await ref
          .read(authRepositoryProvider)
          .login(email: email.trim(), password: password);
      state = AuthState(session: session);
    } catch (error) {
      state = AuthState(error: error);
    }
  }

  /// Restablece el controlador a su estado inicial.
  void reset() => state = const AuthState();
}

/// Provee el [AuthController] de la aplicación.
final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Convierte un error de autenticación en un mensaje legible.
///
/// Las excepciones técnicas nunca se muestran directamente al usuario.
String authErrorMessage(Object error) {
  if (error is ApiException) {
    switch (error.type) {
      case ApiExceptionType.http:
        if (error.statusCode == 401) {
          return 'Credenciales inválidas. Verifica tu correo y contraseña.';
        }
        return 'No se pudo completar la solicitud. Inténtalo nuevamente.';
      case ApiExceptionType.connection:
        return 'No se pudo comunicar con el servidor. '
            'Verifica tu conexión e inténtalo nuevamente.';
      case ApiExceptionType.invalidResponse:
        return 'La respuesta del servidor no fue válida. Inténtalo nuevamente.';
    }
  }
  return 'Ocurrió un error inesperado. Inténtalo nuevamente.';
}