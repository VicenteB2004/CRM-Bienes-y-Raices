import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/core/network/api_exception.dart';
import 'package:travi_crm_mobile/features/clients/data/clients_repository.dart';

void main() {
  final config = ApiConfig(baseUri: Uri.parse('http://localhost:5131'));

  Map<String, dynamic> clientJson() => <String, dynamic>{
        'id': 'c1',
        'firstName': 'Ana',
        'lastName': 'Torres',
        'clientType': 'Comprador',
        'status': 'Nuevo',
        'funnel': 'Clientes',
        'phone': '0991112233',
        'email': 'ana@travi.com',
        'allowEmail': true,
        'managerUserId': 'u1',
        'createdAt': '2026-09-20T10:30:00Z',
      };

  Map<String, dynamic> pageJson({
    int page = 1,
    int totalItems = 1,
    List<Map<String, dynamic>>? items,
  }) =>
      <String, dynamic>{
        'items': items ?? [clientJson()],
        'page': page,
        'pageSize': 20,
        'totalItems': totalItems,
        'totalPages': 1,
      };

  ClientsRepository repository(
    MockClient client, {
    Future<String?> Function()? tokenProvider,
  }) =>
      ClientsRepository(
        apiClient: ApiClient(
          client: client,
          config: config,
          tokenProvider: tokenProvider ?? () async => 'jwt-de-prueba',
        ),
      );

  http.Response jsonResponse(Map<String, dynamic> body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  group('getClients', () {
    test('envía query, token y parsea la página', () async {
      Uri? requested;
      String? authorization;

      final repo = repository(
        MockClient((request) async {
          requested = request.url;
          authorization = request.headers['Authorization'];
          return jsonResponse(pageJson(page: 2));
        }),
      );

      final page = await repo.getClients(
        search: 'ana',
        status: 'Nuevo',
        clientType: 'Comprador',
        funnel: 'EmbudoVentas',
        page: 2,
        pageSize: 10,
      );

      expect(requested!.path, '/api/clients');
      expect(requested!.queryParameters, <String, String>{
        'page': '2',
        'pageSize': '10',
        'search': 'ana',
        'status': 'Nuevo',
        'clientType': 'Comprador',
        'funnel': 'EmbudoVentas',
      });
      expect(authorization, 'Bearer jwt-de-prueba');
      expect(page.items, hasLength(1));
      expect(page.items.single.fullName, 'Ana Torres');
      expect(page.page, 2);
      expect(page.totalItems, 1);
      expect(page.hasMore, isFalse);
    });

    test('omite parámetros vacíos y no envía token cuando no existe', () async {
      http.Request? captured;

      final repo = repository(
        MockClient((request) async {
          captured = request;
          return jsonResponse(pageJson());
        }),
        tokenProvider: () async => null,
      );

      await repo.getClients(search: '   ', status: '', clientType: '', funnel: '');

      expect(captured!.url.queryParameters, <String, String>{
        'page': '1',
        'pageSize': '20',
      });
      expect(captured!.headers.containsKey('Authorization'), isFalse);
    });

    test('lanza ApiException.http con el código del servidor', () async {
      final repo = repository(
        MockClient((_) async => http.Response('{"message":"No autorizado"}', 401)),
      );

      await expectLater(
        repo.getClients(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiExceptionType.http)
              .having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('lanza invalidResponse cuando la página es inválida', () async {
      final repo = repository(
        MockClient((_) async => jsonResponse({'page': 1, 'totalItems': 1})),
      );

      await expectLater(
        repo.getClients(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiExceptionType.invalidResponse),
        ),
      );
    });
  });

  group('getClient', () {
    test('parsea el detalle del cliente', () async {
      http.Request? captured;

      final repo = repository(
        MockClient((request) async {
          captured = request;
          return jsonResponse(<String, dynamic>{
            ...clientJson(),
            'identityDocument': '1712345678',
            'birthDate': '1990-05-14',
            'sourcingChannel': 'Letrero',
            'city': 'Quito',
            'observations': 'Prefiere tarde',
            'createdByUserId': 'u0',
          });
        }),
      );

      final detail = await repo.getClient('c1');

      expect(captured!.url.path, '/api/clients/c1');
      expect(captured!.url.hasQuery, isFalse);
      expect(detail.city, 'Quito');
      expect(detail.identityDocument, '1712345678');
      expect(detail.birthDate, DateTime(1990, 5, 14));
      expect(detail.sourcingChannel, 'Letrero');
      expect(detail.fullName, 'Ana Torres');
    });

    test('lanza ApiException.http en 404', () async {
      final repo = repository(
        MockClient((_) async =>
            http.Response('{"message":"No encontrado"}', 404)),
      );

      await expectLater(
        repo.getClient('inexistente'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });

    test('lanza invalidResponse cuando el payload no es un objeto', () async {
      final repo = repository(
        MockClient((_) async => http.Response('[]', 200)),
      );

      await expectLater(
        repo.getClient('c1'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiExceptionType.invalidResponse),
        ),
      );
    });
  });
}