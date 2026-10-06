import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/app/app.dart';
import 'package:travi_crm_mobile/app/router/app_router.dart';
import 'package:travi_crm_mobile/app/shell/app_shell.dart';
import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/core/storage/token_storage.dart';
import 'package:travi_crm_mobile/features/clients/presentation/screens/client_detail_screen.dart';
import 'package:travi_crm_mobile/features/clients/presentation/screens/clients_screen.dart';
import 'package:travi_crm_mobile/features/clients/presentation/screens/create_client_screen.dart';
import 'package:travi_crm_mobile/features/clients/presentation/widgets/client_card.dart';

import '../auth/helpers/fake_token_storage.dart';

void main() {
  final config = ApiConfig(baseUri: Uri.parse('http://localhost:5131'));

  Map<String, dynamic> item({
    required String id,
    required String firstName,
    required String lastName,
    String? clientType = 'Comprador',
    String phone = '0991112233',
    String? email = 'correo@travi.com',
    String? address = 'Quito, Av. Amazonas',
  }) =>
      <String, dynamic>{
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'clientType': clientType,
        'status': 'Nuevo',
        'funnel': 'Clientes',
        'phone': phone,
        'email': email,
        'allowEmail': true,
        'address': address,
        'managerUserId': 'u1',
        'createdAt': '2026-09-20T10:30:00Z',
      };

  Map<String, dynamic> detailJson(String id) => <String, dynamic>{
        ...item(id: id, firstName: 'Ana', lastName: 'Torres'),
        'identityDocument': '1712345678',
        'birthDate': '1990-05-14',
        'sourcingChannel': 'Letrero',
        'city': 'Quito',
        'observations': 'Prefiere horario vespertino',
        'createdByUserId': 'u0',
      };

  Map<String, dynamic> pageJson(List<Map<String, dynamic>> items) =>
      <String, dynamic>{
        'items': items,
        'page': 1,
        'pageSize': 20,
        'totalItems': items.length,
        'totalPages': 1,
      };

  Finder bottomBarLabel(String label) => find.descendant(
        of: find.byType(MainBottomNavigationBar),
        matching: find.text(label),
      );

  Future<void> pumpClients(
    WidgetTester tester,
    MockClient client, {
    bool settle = true,
    FakeTokenStorage? storage,
  }) async {
    final tokenStorage = storage ?? FakeTokenStorage();
    tokenStorage.store['auth_token'] = 'jwt-de-prueba';
    AppRouter.router.go(AppShellDestination.clients.path);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: client,
              config: config,
              tokenProvider: () => tokenStorage.readToken(),
            ),
          ),
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
        child: const TraviApp(),
      ),
    );
    await tester.pump();
    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  MockClient listClient() => MockClient(
        (request) async =>
            http.Response(jsonEncode(pageJson([item(id: 'c1', firstName: 'Ana', lastName: 'Torres')])), 200),
      );

  testWidgets('muestra un indicador mientras carga y luego la lista', (
    tester,
  ) async {
    final client = MockClient((request) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return http.Response(
        jsonEncode(pageJson([item(id: 'c1', firstName: 'Ana', lastName: 'Torres')])),
        200,
      );
    });

    await pumpClients(tester, client, settle: false);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.byType(ClientsScreen), findsOneWidget);
    expect(find.byType(ClientCard), findsOneWidget);
    expect(find.text('Ana Torres'), findsOneWidget);
    expect(find.text('Total: 1 clientes'), findsOneWidget);
  });

  testWidgets('agrupa por inicial de apellido y muestra el total real', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final items = [
      item(id: 'c3', firstName: 'Ana', lastName: 'Castro'),
      item(id: 'c1', firstName: 'Juan', lastName: 'Perez'),
      item(id: 'c2', firstName: 'Pedro', lastName: 'Perez'),
      item(id: 'c4', firstName: 'Luis', lastName: 'Torres'),
    ];
    final client = MockClient(
      (request) async => http.Response(jsonEncode(pageJson(items)), 200),
    );

    await pumpClients(tester, client);

    expect(find.text('Total: 4 clientes'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('P'), findsOneWidget);
    expect(find.text('T'), findsOneWidget);
    expect(find.text('Ana Castro'), findsOneWidget);
    expect(find.text('Juan Perez'), findsOneWidget);
    expect(find.text('Pedro Perez'), findsOneWidget);
    expect(find.text('Luis Torres'), findsOneWidget);
    expect(find.text('Comprador'), findsNWidgets(4));
  });

  testWidgets('la tarjeta solo ofrece llamada y WhatsApp cuando hay teléfono', (
    tester,
  ) async {
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode(
          pageJson([
            item(id: 'c1', firstName: 'Ana', lastName: 'Torres'),
            item(id: 'c2', firstName: 'Luis', lastName: 'Torres', phone: ''),
          ]),
        ),
        200,
      ),
    );

    await pumpClients(tester, client);

    expect(find.byTooltip('Llamar'), findsOneWidget);
    expect(find.byTooltip('WhatsApp'), findsOneWidget);
  });

  testWidgets('abre el detalle desde la tarjeta y conserva la barra inferior', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.url.path == '/api/clients') {
        return http.Response(
          jsonEncode(pageJson([item(id: 'c1', firstName: 'Ana', lastName: 'Torres')])),
          200,
        );
      }
      if (request.url.path == '/api/clients/c1') {
        return http.Response(jsonEncode(detailJson('c1')), 200);
      }
      return http.Response('No encontrado', 404);
    });

    await pumpClients(tester, client);

    await tester.tap(find.text('Ana Torres'));
    await tester.pumpAndSettle();

    expect(find.byType(ClientDetailScreen), findsOneWidget);
    expect(find.text('Documento'), findsOneWidget);
    expect(find.text('1712345678'), findsOneWidget);
    expect(find.text('Permite envíos por correo'), findsOneWidget);
    expect(find.byType(MainBottomNavigationBar), findsOneWidget);

    await tester.tap(bottomBarLabel('Clientes'));
    await tester.pumpAndSettle();

    expect(find.byType(ClientDetailScreen), findsNothing);
    expect(find.byType(ClientsScreen), findsOneWidget);
    expect(find.byType(ClientCard), findsOneWidget);
  });

  testWidgets('la búsqueda envía el término al backend tras el debounce', (
    tester,
  ) async {
    final queries = <Map<String, String>>[];
    final client = MockClient((request) async {
      queries.add(request.url.queryParameters);
      final search = request.url.queryParameters['search'];
      final items = search == 'ana'
          ? [item(id: 'c1', firstName: 'Ana', lastName: 'Lopez')]
          : [
              item(id: 'c1', firstName: 'Ana', lastName: 'Lopez'),
              item(id: 'c2', firstName: 'Luis', lastName: 'Torres'),
            ];
      return http.Response(jsonEncode(pageJson(items)), 200);
    });

    await pumpClients(tester, client);

    await tester.enterText(find.byType(TextField), 'ana');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(queries.last['search'], 'ana');
    expect(find.text('Ana Lopez'), findsOneWidget);
    expect(find.text('Luis Torres'), findsNothing);
  });

  testWidgets('limpiar la búsqueda restaura la lista completa', (tester) async {
    final queries = <Map<String, String>>[];
    final client = MockClient((request) async {
      queries.add(request.url.queryParameters);
      final search = request.url.queryParameters['search'];
      final items = search == 'ana'
          ? [item(id: 'c1', firstName: 'Ana', lastName: 'Lopez')]
          : [
              item(id: 'c1', firstName: 'Ana', lastName: 'Lopez'),
              item(id: 'c2', firstName: 'Luis', lastName: 'Torres'),
            ];
      return http.Response(jsonEncode(pageJson(items)), 200);
    });

    await pumpClients(tester, client);
    await tester.enterText(find.byType(TextField), 'ana');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Luis Torres'), findsNothing);

    await tester.tap(find.byTooltip('Limpiar'));
    await tester.pumpAndSettle();

    expect(queries.last.containsKey('search'), isFalse);
    expect(find.text('Ana Lopez'), findsOneWidget);
    expect(find.text('Luis Torres'), findsOneWidget);
  });

  testWidgets('sin resultados muestra el mensaje correspondiente', (
    tester,
  ) async {
    final client = MockClient((request) async {
      final search = request.url.queryParameters['search'];
      final items = search == 'zzz'
          ? <Map<String, dynamic>>[]
          : [item(id: 'c1', firstName: 'Ana', lastName: 'Torres')];
      return http.Response(jsonEncode(pageJson(items)), 200);
    });

    await pumpClients(tester, client);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('No se encontraron clientes'), findsOneWidget);
  });

  testWidgets('lista vacía muestra el estado sin clientes', (tester) async {
    final client = MockClient(
      (request) async => http.Response(jsonEncode(pageJson([])), 200),
    );

    await pumpClients(tester, client);

    expect(find.text('Aún no hay clientes registrados'), findsOneWidget);
    expect(find.text('Total: 0 clientes'), findsOneWidget);
  });

  testWidgets('un error del servidor ofrece reintentar y se recupera', (
    tester,
  ) async {
    var failing = true;
    final client = MockClient((request) async {
      if (failing) {
        return http.Response('Se rompió', 500);
      }
      return http.Response(
        jsonEncode(pageJson([item(id: 'c1', firstName: 'Ana', lastName: 'Torres')])),
        200,
      );
    });

    await pumpClients(tester, client);

    expect(
      find.text('No se pudieron cargar los clientes. Inténtalo nuevamente.'),
      findsOneWidget,
    );
    expect(find.byType(ClientCard), findsNothing);

    failing = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.byType(ClientCard), findsOneWidget);
    expect(find.text('Ana Torres'), findsOneWidget);
  });

  testWidgets('el botón de nuevo cliente abre la pantalla de creación', (
    tester,
  ) async {
    await pumpClients(tester, listClient());

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.byType(ClientCreateScreen), findsOneWidget);
    expect(find.text('Nuevo Cliente'), findsOneWidget);
    expect(find.text('Registro ágil de contacto'), findsOneWidget);
  });

  testWidgets('la vista Conjunto muestra su placeholder y oculta la búsqueda', (
    tester,
  ) async {
    await pumpClients(tester, listClient());

    await tester.tap(find.text('Conjunto'));
    await tester.pumpAndSettle();

    expect(
      find.text('La vista Conjunto estará disponible próximamente.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('clients_search_field')),
      findsNothing,
    );
  });

  testWidgets('los filtros abren el panel y aplican el estado al backend', (
    tester,
  ) async {
    final queries = <Map<String, String>>[];
    final client = MockClient((request) async {
      queries.add(request.url.queryParameters);
      return http.Response(
        jsonEncode(pageJson([item(id: 'c1', firstName: 'Ana', lastName: 'Torres')])),
        200,
      );
    });

    await pumpClients(tester, client);

    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();

    expect(find.text('Filtrar clientes'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuevo').last);
    await tester.pumpAndSettle();

    expect(queries, hasLength(1));

    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();

    expect(find.text('Filtrar clientes'), findsNothing);
    expect(queries.last['status'], 'Nuevo');
  });

  testWidgets('el scroll al final carga la página siguiente', (tester) async {
    final queries = <Map<String, String>>[];
    List<Map<String, dynamic>> items = [];
    for (var i = 0; i < 25; i++) {
      items.add(item(id: 'c$i', firstName: 'Nombre$i', lastName: 'Apellido'));
    }
    final client = MockClient((request) async {
      queries.add(request.url.queryParameters);
      final page = int.parse(request.url.queryParameters['page'] ?? '1');
      final chunk = items.sublist(
        (page - 1) * 20,
        (page * 20) > items.length ? items.length : page * 20,
      );
      final totalPages = (items.length / 20).ceil();
      return http.Response(
        jsonEncode(<String, dynamic>{
          'items': chunk,
          'page': page,
          'pageSize': 20,
          'totalItems': items.length,
          'totalPages': totalPages,
        }),
        200,
      );
    });

    await pumpClients(tester, client);

    expect(find.text('Total: 25 clientes'), findsOneWidget);
    expect(queries, hasLength(1));

    await tester.fling(
      find.byType(ListView),
      const Offset(0, -2000),
      2000,
    );
    await tester.pumpAndSettle();

    expect(queries.map((q) => q['page']), contains('2'));
    expect(find.text('Total: 25 clientes'), findsOneWidget);
  });
}