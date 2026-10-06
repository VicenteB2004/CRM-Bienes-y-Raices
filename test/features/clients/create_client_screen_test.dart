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
import 'package:travi_crm_mobile/features/clients/presentation/screens/clients_screen.dart';
import 'package:travi_crm_mobile/features/clients/presentation/screens/create_client_screen.dart';

import '../auth/helpers/fake_token_storage.dart';

void main() {
  final config = ApiConfig(baseUri: Uri.parse('http://localhost:5131'));

  Map<String, dynamic> item({
    String id = 'c1',
    String firstName = 'Ana',
    String lastName = 'Torres',
  }) =>
      <String, dynamic>{
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'clientType': 'Comprador',
        'status': 'Nuevo',
        'funnel': 'Clientes',
        'phone': '0991112233',
        'email': 'correo@travi.com',
        'allowEmail': true,
        'address': 'Quito, Av. Amazonas',
        'managerUserId': 'u1',
        'createdAt': '2026-09-20T10:30:00Z',
      };

  Map<String, dynamic> pageJson(List<Map<String, dynamic>> items) =>
      <String, dynamic>{
        'items': items,
        'page': 1,
        'pageSize': 20,
        'totalItems': items.length,
        'totalPages': 1,
      };

  Map<String, dynamic> createdJson() => <String, dynamic>{
        'id': 'c9',
        'firstName': 'Nueva',
        'lastName': 'Cliente',
        'status': 'EnProceso',
        'funnel': 'Clientes',
        'allowEmail': true,
        'managerUserId': 'u1',
        'createdAt': '2026-09-24T10:00:00Z',
      };

  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  const firstNameField = Key('create_client_first_name');
  const lastNameField = Key('create_client_last_name');
  const submitButton = Key('create_client_submit');

  Future<void> pumpCreateClient(
    WidgetTester tester,
    MockClient client, {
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
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.byType(ClientCreateScreen), findsOneWidget);
  }

  MockClient clientWithCreate({bool fail = false}) {
    final items = [item()];
    return MockClient((request) async {
      if (request.method == 'POST' && request.url.path == '/api/clients') {
        if (fail) {
          return http.Response('{"message":"Datos inválidos"}', 400);
        }
        items.add(item(id: 'c9', firstName: 'Nueva', lastName: 'Cliente'));
        return http.Response(jsonEncode(createdJson()), 201);
      }
      if (request.url.path == '/api/clients') {
        return http.Response(jsonEncode(pageJson(items)), 200);
      }
      return http.Response('No encontrado', 404);
    });
  }

  group('ClientCreateScreen', () {
    testWidgets('muestra encabezado, secciones y botón de guardado', (
      tester,
    ) async {
      useTallView(tester);
      await pumpCreateClient(tester, clientWithCreate());

      expect(find.text('Nuevo Cliente'), findsOneWidget);
      expect(find.text('Registro ágil de contacto'), findsOneWidget);
      expect(find.text('Información personal'), findsOneWidget);
      expect(find.text('Contacto'), findsOneWidget);
      expect(find.text('Gestión Comercial & CRM'), findsOneWidget);
      expect(find.text('Ubicación'), findsOneWidget);
      expect(find.text('Detalles'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Guardar Cliente'),
        findsOneWidget,
      );

      expect(find.text('Usuario autenticado'), findsOneWidget);
      expect(find.text('NingunMedio'), findsOneWidget);
      expect(find.text('Sin especificar'), findsOneWidget);
    });

    testWidgets('sin nombres ni apellidos no envía y muestra los errores', (
      tester,
    ) async {
      useTallView(tester);
      var posts = 0;
      final client = MockClient((request) async {
        if (request.method == 'POST') {
          posts++;
        }
        return http.Response('', 200);
      });

      await pumpCreateClient(tester, client);

      await tester.tap(find.byKey(submitButton));
      await tester.pump();

      expect(posts, 0);
      expect(find.text('Ingresa los nombres'), findsOneWidget);
      expect(find.text('Ingresa los apellidos'), findsOneWidget);
      expect(find.byType(ClientCreateScreen), findsOneWidget);
    });

    testWidgets('rechaza un correo con formato inválido y no envía', (
      tester,
    ) async {
      useTallView(tester);
      var posts = 0;
      final client = MockClient((request) async {
        if (request.method == 'POST') {
          posts++;
        }
        return http.Response('', 200);
      });

      await pumpCreateClient(tester, client);

      await tester.enterText(find.byKey(firstNameField), 'Ana');
      await tester.enterText(find.byKey(lastNameField), 'Torres');
      await tester.enterText(
        find.byKey(const Key('create_client_email')),
        'correo-invalido',
      );

      await tester.tap(find.byKey(submitButton));
      await tester.pump();

      expect(posts, 0);
      expect(find.text('Ingresa un correo válido'), findsOneWidget);
    });

    testWidgets('el selector de fecha permite elegir y formatea el campo', (
      tester,
    ) async {
      useTallView(tester);
      await pumpCreateClient(tester, clientWithCreate());

      await tester.tap(find.byKey(const Key('create_client_birth_date')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      final field = tester.widget<TextFormField>(
        find.byKey(const Key('create_client_birth_date')),
      );
      expect(
        field.controller!.text,
        matches(RegExp(r'^\d{2}/\d{2}/\d{4}$')),
      );
    });

    testWidgets('envía el formulario completo a POST /api/clients y regresa', (
      tester,
    ) async {
      useTallView(tester);
      final items = [item()];
      Map<String, dynamic>? payload;
      final client = MockClient((request) async {
        if (request.method == 'POST' && request.url.path == '/api/clients') {
          payload = jsonDecode(request.body) as Map<String, dynamic>;
          items.add(item(id: 'c9', firstName: 'Nueva', lastName: 'Cliente'));
          return http.Response(jsonEncode(createdJson()), 201);
        }
        if (request.url.path == '/api/clients') {
          return http.Response(jsonEncode(pageJson(items)), 200);
        }
        return http.Response('No encontrado', 404);
      });

      await pumpCreateClient(tester, client);

      await tester.enterText(find.byKey(firstNameField), 'Nueva');
      await tester.enterText(find.byKey(lastNameField), 'Cliente');
      await tester.enterText(
        find.byKey(const Key('create_client_identity_document')),
        '1712345678',
      );
      await tester.enterText(
        find.byKey(const Key('create_client_phone')),
        '0995558877',
      );
      await tester.enterText(
        find.byKey(const Key('create_client_landline_phone')),
        '022345678',
      );
      await tester.enterText(
        find.byKey(const Key('create_client_email')),
        'nueva@travi.com',
      );
      await tester.enterText(
        find.byKey(const Key('create_client_referred_by')),
        'Referente',
      );
      await tester.enterText(
        find.byKey(const Key('create_client_city')),
        'Quito',
      );
      await tester.enterText(
        find.byKey(const Key('create_client_address')),
        'Av. Amazonas y Patria',
      );
      await tester.enterText(
        find.byKey(const Key('create_client_observations')),
        'Creado desde la app',
      );

      await tester.tap(find.byKey(const Key('create_client_client_type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comprador').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('create_client_status')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EnProceso').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(submitButton));
      await tester.pumpAndSettle();

      expect(payload, isNotNull);
      final body = payload!;
      expect(body['firstName'], 'Nueva');
      expect(body['lastName'], 'Cliente');
      expect(body['identityDocument'], '1712345678');
      expect(body['phone'], '0995558877');
      expect(body['landlinePhone'], '022345678');
      expect(body['email'], 'nueva@travi.com');
      expect(body['allowEmail'], isTrue);
      expect(body['clientType'], 'Comprador');
      expect(body['funnel'], 'Clientes');
      expect(body['status'], 'EnProceso');
      expect(body['sourcingChannel'], 'NingunMedio');
      expect(body['referredBy'], 'Referente');
      expect(body['city'], 'Quito');
      expect(body['address'], 'Av. Amazonas y Patria');
      expect(body['observations'], 'Creado desde la app');

      expect(find.byType(ClientCreateScreen), findsNothing);
      expect(find.byType(ClientsScreen), findsOneWidget);
      expect(find.text('Total: 2 clientes'), findsOneWidget);
      expect(find.text('Nueva Cliente'), findsOneWidget);
    });

    testWidgets('desactivar permisos de correo envía allowEmail false', (
      tester,
    ) async {
      useTallView(tester);
      Map<String, dynamic>? payload;
      void capture(http.BaseRequest request) {
        if (request is http.Request &&
            request.method == 'POST' &&
            request.url.path == '/api/clients') {
          payload = jsonDecode(request.body) as Map<String, dynamic>;
        }
      }

      final client = MockClient((request) async {
        capture(request);
        if (request.method == 'POST') {
          return http.Response(jsonEncode(createdJson()), 201);
        }
        return http.Response(jsonEncode(pageJson([item()])), 200);
      });

      await pumpCreateClient(tester, client);

      await tester.enterText(find.byKey(firstNameField), 'Ana');
      await tester.enterText(find.byKey(lastNameField), 'Torres');
      await tester.tap(find.byKey(const Key('create_client_allow_email')));
      await tester.pump();

      await tester.tap(find.byKey(submitButton));
      await tester.pumpAndSettle();

      expect(payload!['allowEmail'], isFalse);
    });

    testWidgets('muestra indicador y deshabilita el botón mientras guarda', (
      tester,
    ) async {
      useTallView(tester);
      final client = MockClient((request) async {
        if (request.method == 'POST') {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          return http.Response(jsonEncode(createdJson()), 201);
        }
        return http.Response(jsonEncode(pageJson([item()])), 200);
      });

      await pumpCreateClient(tester, client);

      await tester.enterText(find.byKey(firstNameField), 'Ana');
      await tester.enterText(find.byKey(lastNameField), 'Torres');

      await tester.tap(find.byKey(submitButton));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(submitButton))
            .onPressed,
        isNull,
      );

      await tester.pumpAndSettle();

      expect(find.byType(ClientsScreen), findsOneWidget);
      expect(find.byType(ClientCreateScreen), findsNothing);
    });

    testWidgets('un error 400 conserva los datos y muestra el mensaje', (
      tester,
    ) async {
      useTallView(tester);
      await pumpCreateClient(tester, clientWithCreate(fail: true));

      await tester.enterText(find.byKey(firstNameField), 'Ana');
      await tester.enterText(find.byKey(lastNameField), 'Torres');
      await tester.enterText(
        find.byKey(const Key('create_client_email')),
        'ana@travi.com',
      );

      await tester.tap(find.byKey(submitButton));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No se pudo guardar el cliente. Verifica los datos del formulario.',
        ),
        findsOneWidget,
      );
      expect(find.byType(ClientCreateScreen), findsOneWidget);
      expect(
        tester.widget<TextFormField>(find.byKey(firstNameField)).controller!.text,
        'Ana',
      );
      expect(
        tester.widget<TextFormField>(find.byKey(lastNameField)).controller!.text,
        'Torres',
      );
    });

    testWidgets('un error 401 muestra el mensaje de sesión', (tester) async {
      useTallView(tester);
      final client = MockClient((request) async {
        if (request.method == 'POST') {
          return http.Response('', 401);
        }
        return http.Response(jsonEncode(pageJson([item()])), 200);
      });

      await pumpCreateClient(tester, client);

      await tester.enterText(find.byKey(firstNameField), 'Ana');
      await tester.enterText(find.byKey(lastNameField), 'Torres');

      await tester.tap(find.byKey(submitButton));
      await tester.pumpAndSettle();

      expect(
        find.text('Tu sesión expiró. Vuelve a iniciar sesión.'),
        findsOneWidget,
      );
      expect(find.byType(ClientCreateScreen), findsOneWidget);
    });

    testWidgets('un error de conexión muestra su mensaje y permite reintentar', (
      tester,
    ) async {
      useTallView(tester);
      var failing = true;
      final items = [item()];
      final client = MockClient((request) async {
        if (request.method == 'POST') {
          if (failing) {
            throw http.ClientException('sin red');
          }
          items.add(item(id: 'c9', firstName: 'Nueva', lastName: 'Cliente'));
          return http.Response(jsonEncode(createdJson()), 201);
        }
        return http.Response(jsonEncode(pageJson(items)), 200);
      });

      await pumpCreateClient(tester, client);

      await tester.enterText(find.byKey(firstNameField), 'Ana');
      await tester.enterText(find.byKey(lastNameField), 'Torres');

      await tester.tap(find.byKey(submitButton));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No se pudo comunicar con el servidor. '
          'Verifica tu conexión e inténtalo nuevamente.',
        ),
        findsOneWidget,
      );
      expect(find.byType(ClientCreateScreen), findsOneWidget);

      failing = false;
      await tester.tap(find.byKey(submitButton));
      await tester.pumpAndSettle();

      expect(find.byType(ClientCreateScreen), findsNothing);
      expect(find.byType(ClientsScreen), findsOneWidget);
      expect(find.text('Nueva Cliente'), findsOneWidget);
    });

    testWidgets('el botón de retroceso vuelve a la lista de Clientes', (
      tester,
    ) async {
      useTallView(tester);
      await pumpCreateClient(tester, clientWithCreate());

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(ClientCreateScreen), findsNothing);
      expect(find.byType(ClientsScreen), findsOneWidget);
    });
  });
}