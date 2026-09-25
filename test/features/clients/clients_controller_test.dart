import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/features/clients/data/clients_repository.dart';
import 'package:travi_crm_mobile/features/clients/presentation/providers/clients_controller.dart';

void main() {
  final config = ApiConfig(baseUri: Uri.parse('http://localhost:5131'));

  Map<String, dynamic> clientJson(String id, String firstName, String lastName) =>
      <String, dynamic>{
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'clientType': 'Comprador',
        'status': 'Nuevo',
        'funnel': 'Clientes',
        'phone': '0991112233',
        'email': '$firstName@travi.com',
        'allowEmail': true,
        'managerUserId': 'u1',
        'createdAt': '2026-09-20T10:30:00Z',
      };

  Map<String, dynamic> pageJson({
    required int page,
    required int totalItems,
    required int totalPages,
    required int itemsCount,
  }) =>
      <String, dynamic>{
        'items': [
          for (var i = 0; i < itemsCount; i++)
            clientJson('c${page}_$i', 'Nombre$i', 'Apellido$i'),
        ],
        'page': page,
        'pageSize': 20,
        'totalItems': totalItems,
        'totalPages': totalPages,
      };

  ({
    ProviderContainer container,
    List<Map<String, String>> queries,
  }) setupContainer(
    FutureOr<http.Response> Function(http.Request request) respond,
  ) {
    final queries = <Map<String, String>>[];
    final client = MockClient((request) async {
      queries.add(request.url.queryParameters);
      return await respond(request);
    });
    final container = ProviderContainer(
      overrides: [
        clientsRepositoryProvider.overrideWithValue(
          ClientsRepository(
            apiClient: ApiClient(
              client: client,
              config: config,
              tokenProvider: () async => 'jwt-de-prueba',
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return (container: container, queries: queries);
  }

  ClientsController controller(ProviderContainer container) =>
      container.read(clientsControllerProvider.notifier);

  int pageOf(http.Request request) =>
      int.parse(request.url.queryParameters['page'] ?? '1');

  test('carga la primera página con el estado correcto', () async {
    final setup = setupContainer(
      (request) => http.Response(
        jsonEncode(pageJson(page: 1, totalItems: 3, totalPages: 1, itemsCount: 3)),
        200,
      ),
    );

    await controller(setup.container).load();
    final state = setup.container.read(clientsControllerProvider);

    expect(state.clients, hasLength(3));
    expect(state.totalItems, 3);
    expect(state.page, 1);
    expect(state.hasMore, isFalse);
    expect(state.isLoading, isFalse);
    expect(state.error, isNull);
    expect(state.isEmpty, isFalse);
    expect(state.clients.first.fullName, 'Nombre0 Apellido0');
  });

  test('isLoading es true mientras la petición está en curso', () async {
    final setup = setupContainer((request) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return http.Response(
        jsonEncode(pageJson(page: 1, totalItems: 1, totalPages: 1, itemsCount: 1)),
        200,
      );
    });

    final future = controller(setup.container).load();

    expect(setup.container.read(clientsControllerProvider).isLoading, isTrue);
    await future;
    expect(setup.container.read(clientsControllerProvider).isLoading, isFalse);
  });

  test('un error de servidor queda en el estado con mensaje legible', () async {
    final setup = setupContainer((_) => http.Response('Se rompió', 500));

    await controller(setup.container).load();
    final state = setup.container.read(clientsControllerProvider);

    expect(state.error, 'No se pudieron cargar los clientes. Inténtalo nuevamente.');
    expect(state.isLoading, isFalse);
    expect(state.isEmpty, isFalse);
  });

  test('401 se traduce a mensaje de sesión expirada', () async {
    final setup = setupContainer((_) => http.Response('', 401));

    await controller(setup.container).load();

    expect(
      setup.container.read(clientsControllerProvider).error,
      'Tu sesión expiró. Vuelve a iniciar sesión.',
    );
  });

  test('un reintento exitoso limpia el error anterior', () async {
    var failing = true;
    final setup = setupContainer(
      (request) => failing
          ? http.Response('', 500)
          : http.Response(
              jsonEncode(pageJson(page: 1, totalItems: 1, totalPages: 1, itemsCount: 1)),
              200,
            ),
    );

    await controller(setup.container).load();
    expect(setup.container.read(clientsControllerProvider).error, isNotNull);

    failing = false;
    await controller(setup.container).load();
    final state = setup.container.read(clientsControllerProvider);

    expect(state.error, isNull);
    expect(state.clients, hasLength(1));
  });

  test('search recorta el término y lo reenvía al backend', () async {
    final setup = setupContainer(
      (request) => http.Response(
        jsonEncode(pageJson(page: 1, totalItems: 1, totalPages: 1, itemsCount: 1)),
        200,
      ),
    );

    await controller(setup.container).search('  ana  ');
    final state = setup.container.read(clientsControllerProvider);

    expect(setup.queries.last['search'], 'ana');
    expect(state.search, 'ana');
  });

  test('buscar vacío no envía el parámetro de búsqueda', () async {
    final setup = setupContainer(
      (request) => http.Response(
        jsonEncode(pageJson(page: 1, totalItems: 0, totalPages: 1, itemsCount: 0)),
        200,
      ),
    );

    await controller(setup.container).search('');

    expect(setup.queries.last.containsKey('search'), isFalse);
    expect(setup.container.read(clientsControllerProvider).search, '');
  });

  test('search con el mismo resultado mantiene la lista vacía', () async {
    final setup = setupContainer(
      (request) => http.Response(
        jsonEncode(pageJson(page: 1, totalItems: 0, totalPages: 1, itemsCount: 0)),
        200,
      ),
    );

    await controller(setup.container).search('sin-resultados');

    expect(setup.container.read(clientsControllerProvider).isEmpty, isTrue);
  });

  test('loadMore acumula páginas mientras existan más', () async {
    final setup = setupContainer(
      (request) => http.Response(
        jsonEncode(
          pageJson(
            page: pageOf(request),
            totalItems: 4,
            totalPages: 2,
            itemsCount: 2,
          ),
        ),
        200,
      ),
    );

    await controller(setup.container).load();
    expect(setup.container.read(clientsControllerProvider).clients, hasLength(2));
    expect(setup.container.read(clientsControllerProvider).hasMore, isTrue);

    await controller(setup.container).loadMore();
    final state = setup.container.read(clientsControllerProvider);

    expect(state.clients, hasLength(4));
    expect(state.page, 2);
    expect(state.hasMore, isFalse);
    expect(setup.queries.map((q) => q['page']), ['1', '2']);
  });

  test('loadMore no consulta cuando no hay más páginas', () async {
    final setup = setupContainer(
      (request) => http.Response(
        jsonEncode(pageJson(page: 1, totalItems: 2, totalPages: 1, itemsCount: 2)),
        200,
      ),
    );

    await controller(setup.container).load();
    await controller(setup.container).loadMore();

    expect(
      setup.container.read(clientsControllerProvider).hasMore,
      isFalse,
    );
    expect(setup.queries, hasLength(1));
  });

  test('applyFilters reenvía los filtros y descarta los vacíos', () async {
    final setup = setupContainer(
      (request) => http.Response(
        jsonEncode(pageJson(page: 1, totalItems: 1, totalPages: 1, itemsCount: 1)),
        200,
      ),
    );

    await controller(setup.container).applyFilters(
      status: 'Nuevo',
      clientType: '   ',
      funnel: 'EmbudoVentas',
    );
    final state = setup.container.read(clientsControllerProvider);

    expect(setup.queries.last, <String, String>{
      'page': '1',
      'pageSize': '20',
      'status': 'Nuevo',
      'funnel': 'EmbudoVentas',
    });
    expect(state.status, 'Nuevo');
    expect(state.clientType, isNull);
    expect(state.funnel, 'EmbudoVentas');
  });

  test('applyFilters con todos nulos deja la consulta sin filtros', () async {
    final setup = setupContainer(
      (request) => http.Response(
        jsonEncode(pageJson(page: 1, totalItems: 1, totalPages: 1, itemsCount: 1)),
        200,
      ),
    );

    await controller(setup.container).applyFilters();
    final state = setup.container.read(clientsControllerProvider);

    expect(setup.queries.last.containsKey('status'), isFalse);
    expect(state.status, isNull);
  });
}