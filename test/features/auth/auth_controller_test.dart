import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/core/network/api_exception.dart';
import 'package:travi_crm_mobile/core/storage/token_storage.dart';
import 'package:travi_crm_mobile/features/auth/data/auth_repository.dart';
import 'package:travi_crm_mobile/features/auth/presentation/providers/auth_controller.dart';

import 'helpers/fake_token_storage.dart';

void main() {
  final config = ApiConfig(baseUri: Uri.parse('http://localhost:5131'));

  ProviderContainer containerWith(
    ApiClient apiClient,
    FakeTokenStorage storage,
  ) {
    return ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(apiClient),
        tokenStorageProvider.overrideWithValue(storage),
      ],
    );
  }

  group('AuthController.login', () {
    test('autentica contra /api/auth/login y persiste el JWT', () async {
      final storage = FakeTokenStorage();
      final container = containerWith(
        ApiClient(
          client: MockClient((request) async {
            expect(request.method, 'POST');
            expect(request.url, Uri.parse('http://localhost:5131/api/auth/login'));
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['email'], 'ana@travi.com');
            expect(body['password'], 'clave-segura');
            return http.Response(
              jsonEncode({
                'token': 'jwt-correcto',
                'expiresAt': '2026-09-24T10:00:00Z',
              }),
              200,
            );
          }),
          config: config,
        ),
        storage,
      );
      addTearDown(container.dispose);

      final controller = container.read(authControllerProvider.notifier);
      await controller.login(email: ' ana@travi.com ', password: 'clave-segura');

      final state = container.read(authControllerProvider);
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
      expect(state.session?.token, 'jwt-correcto');
      expect(
        state.session?.expiresAt,
        DateTime.parse('2026-09-24T10:00:00Z'),
      );
      expect(storage.saveCount, 1);
      expect(storage.store['auth_token'], 'jwt-correcto');
      expect(
        DateTime.parse(storage.store['auth_expires_at']!),
        DateTime.parse('2026-09-24T10:00:00Z'),
      );
    });

    test('persiste la sesión aunque el backend omita expiresAt', () async {
      final storage = FakeTokenStorage();
      final container = containerWith(
        ApiClient(
          client: MockClient((request) async {
            return http.Response(jsonEncode({'token': 'jwt-corto'}), 200);
          }),
          config: config,
        ),
        storage,
      );
      addTearDown(container.dispose);

      final controller = container.read(authControllerProvider.notifier);
      await controller.login(email: 'ana@travi.com', password: 'clave-segura');

      final state = container.read(authControllerProvider);
      expect(state.session?.token, 'jwt-corto');
      expect(state.session?.expiresAt, isNull);
      expect(storage.store['auth_token'], 'jwt-corto');
      expect(storage.store['auth_expires_at'], isNull);
    });

    test('captura un 401 como error de credenciales', () async {
      final storage = FakeTokenStorage();
      final container = containerWith(
        ApiClient(
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'Credenciales inválidas.'}),
              401,
            );
          }),
          config: config,
        ),
        storage,
      );
      addTearDown(container.dispose);

      final controller = container.read(authControllerProvider.notifier);
      await controller.login(
        email: 'ana@travi.com',
        password: 'contrasena-errada',
      );

      final state = container.read(authControllerProvider);
      expect(state.hasSession, isFalse);
      expect(state.isLoading, isFalse);
      expect(
        state.error,
        isA<ApiException>()
            .having((e) => e.type, 'type', ApiExceptionType.http)
            .having((e) => e.statusCode, 'statusCode', 401),
      );
      expect(authErrorMessage(state.error!), contains('Credenciales'));
      expect(storage.saveCount, 0);
    });

    test('captura errores de conexión', () async {
      final storage = FakeTokenStorage();
      final container = containerWith(
        ApiClient(
          client: MockClient((request) async {
            throw http.ClientException('Connection refused');
          }),
          config: config,
        ),
        storage,
      );
      addTearDown(container.dispose);

      final controller = container.read(authControllerProvider.notifier);
      await controller.login(email: 'ana@travi.com', password: 'clave-segura');

      final state = container.read(authControllerProvider);
      expect(
        state.error,
        isA<ApiException>()
            .having((e) => e.type, 'type', ApiExceptionType.connection),
      );
      expect(authErrorMessage(state.error!), contains('servidor'));
      expect(storage.saveCount, 0);
    });

    test('ignora solicitudes simultáneas', () async {
      var calls = 0;
      final completer = Completer<http.Response>();
      final storage = FakeTokenStorage();
      final container = containerWith(
        ApiClient(
          client: MockClient((request) {
            calls++;
            return completer.future;
          }),
          config: config,
        ),
        storage,
      );
      addTearDown(container.dispose);

      final controller = container.read(authControllerProvider.notifier);
      final first = controller.login(email: 'ana@travi.com', password: 'x');
      final second = controller.login(email: 'ana@travi.com', password: 'x');

      expect(container.read(authControllerProvider).isLoading, isTrue);

      completer.complete(
        http.Response(
          jsonEncode({'token': 'jwt-unico'}),
          200,
        ),
      );
      await Future.wait([first, second]);

      expect(calls, 1);
      expect(container.read(authControllerProvider).session?.token, 'jwt-unico');
    });
  });

  group('AuthRepository.login', () {
    test('lanza invalidResponse si el token no es válido', () async {
      final storage = FakeTokenStorage();
      final repository = AuthRepository(
        apiClient: ApiClient(
          client: MockClient((request) async {
            return http.Response(jsonEncode({'message': 'sin token'}), 200);
          }),
          config: config,
        ),
        tokenStorage: storage,
      );

      expect(
        repository.login(email: 'ana@travi.com', password: 'clave-segura'),
        throwsA(
          isA<ApiException>()
              .having(
                (e) => e.type,
                'type',
                ApiExceptionType.invalidResponse,
              ),
        ),
      );
      expect(storage.saveCount, 0);
    });
  });
}