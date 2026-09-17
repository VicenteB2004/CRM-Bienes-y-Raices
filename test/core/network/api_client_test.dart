import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/core/network/api_exception.dart';

void main() {
  final config = ApiConfig(baseUri: Uri.parse('http://localhost:5131'));

  ApiClient clientWith(
    MockClient mock, {
    Duration timeout = const Duration(seconds: 15),
  }) {
    return ApiClient(config: config, client: mock, timeout: timeout);
  }

  group('ApiClient.get', () {
    test('devuelve el JSON decodificado en una solicitud exitosa', () async {
      final client = clientWith(
        MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url, Uri.parse('http://localhost:5131/health'));
          return http.Response('{"ok": true}', 200);
        }),
      );

      final result = await client.get('/health');

      expect(result, {'ok': true});
    });

    test(
      'lanza ApiException.http cuando el servidor responde con error',
      () async {
        final client = clientWith(
          MockClient((request) async {
            return http.Response('{"message": "Not found"}', 404);
          }),
        );

        expect(
          client.get('/missing'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.type, 'type', ApiExceptionType.http)
                .having((e) => e.statusCode, 'statusCode', 404),
          ),
        );
      },
    );

    test('lanza ApiException.connection ante un error de conexión', () async {
      final client = clientWith(
        MockClient((request) async {
          throw http.ClientException('Connection refused');
        }),
      );

      expect(
        client.get('/api/users'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiExceptionType.connection,
          ),
        ),
      );
    });

    test('lanza ApiException.connection cuando la solicitud expira', () async {
      final client = clientWith(
        MockClient((request) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return http.Response('{"ok": true}', 200);
        }),
        timeout: const Duration(milliseconds: 50),
      );

      expect(
        client.get('/health'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiExceptionType.connection,
          ),
        ),
      );
    });

    test('lanza ApiException.invalidResponse ante contenido no JSON', () async {
      final client = clientWith(
        MockClient((request) async {
          return http.Response('<html>not json</html>', 200);
        }),
      );

      expect(
        client.get('/page'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiExceptionType.invalidResponse,
          ),
        ),
      );
    });
  });

  group('ApiClient.post', () {
    test('envía un cuerpo JSON y devuelve la respuesta decodificada', () async {
      final client = clientWith(
        MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.headers['content-type'], contains('application/json'));
          expect(jsonDecode(request.body), {'name': 'Test'});
          return http.Response('{"id": 1}', 201);
        }),
      );

      final result = await client.post('/api/users', body: {'name': 'Test'});

      expect(result, {'id': 1});
    });

    test('lanza ApiException.http ante un error del servidor', () async {
      final client = clientWith(
        MockClient((request) async {
          return http.Response('Internal error', 500);
        }),
      );

      expect(
        client.post('/api/users', body: {}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiExceptionType.http)
              .having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });
  });
}
