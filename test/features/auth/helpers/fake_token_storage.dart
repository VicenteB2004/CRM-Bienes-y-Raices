import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:travi_crm_mobile/core/storage/token_storage.dart';

/// Implementación en memoria de [TokenStorage] para pruebas.
///
/// No toca canales de plataforma ni el almacenamiento seguro real.
class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage() : super(storage: const FlutterSecureStorage());

  final Map<String, String?> store = {};
  int saveCount = 0;
  int clearCount = 0;

  @override
  Future<void> saveSession({required String token, DateTime? expiresAt}) async {
    saveCount++;
    store['auth_token'] = token;
    if (expiresAt != null) {
      store['auth_expires_at'] = expiresAt.toIso8601String();
    } else {
      store.remove('auth_expires_at');
    }
  }

  @override
  Future<String?> readToken() async => store['auth_token'];

  @override
  Future<DateTime?> readExpiresAt() async {
    final raw = store['auth_expires_at'];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> clear() async {
    clearCount++;
    store.remove('auth_token');
    store.remove('auth_expires_at');
  }
}