import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Almacenamiento seguro del token de autenticación y su expiración.
///
/// Utiliza el almacenamiento seguro del sistema operativo
/// (Keychain en iOS / Keystore en Android).
class TokenStorage {
  TokenStorage({required FlutterSecureStorage storage}) : _storage = storage;

  static const String _tokenKey = 'auth_token';
  static const String _expiresAtKey = 'auth_expires_at';

  final FlutterSecureStorage _storage;

  Future<void> saveSession({required String token, DateTime? expiresAt}) async {
    await _storage.write(key: _tokenKey, value: token);
    if (expiresAt != null) {
      await _storage.write(key: _expiresAtKey, value: expiresAt.toIso8601String());
    }
  }

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<DateTime?> readExpiresAt() async {
    final raw = await _storage.read(key: _expiresAtKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _expiresAtKey);
  }
}

/// Provee el [TokenStorage] de la aplicación.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(storage: const FlutterSecureStorage());
});