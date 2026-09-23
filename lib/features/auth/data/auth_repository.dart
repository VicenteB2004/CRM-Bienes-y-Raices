import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_session.dart';

/// Acceso a la autenticación contra la API de Travi.
///
/// Realiza la solicitud HTTP, procesa el JWT y persiste la sesión
/// en el almacenamiento seguro.
class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _apiClient = apiClient,
        _tokenStorage = tokenStorage;

  static const String _loginPath = '/api/auth/login';

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      _loginPath,
      body: {'email': email, 'password': password},
    );

    final token = response is Map<String, dynamic> ? response['token'] : null;
    if (token is! String || token.isEmpty) {
      throw ApiException.invalidResponse(
        'Respuesta de autenticación inválida.',
      );
    }

    final expiresAtRaw = response is Map<String, dynamic>
        ? response['expiresAt']
        : null;
    DateTime? expiresAt;
    if (expiresAtRaw is String) {
      expiresAt = DateTime.tryParse(expiresAtRaw);
    }

    final session = AuthSession(token: token, expiresAt: expiresAt);
    await _tokenStorage.saveSession(token: token, expiresAt: expiresAt);

    return session;
  }
}

/// Provee el [AuthRepository] de la aplicación.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiClient: ref.watch(apiClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});