import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/app/app.dart';
import 'package:travi_crm_mobile/app/router/app_router.dart';
import 'package:travi_crm_mobile/app/theme/app_colors.dart';
import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/core/storage/token_storage.dart';
import 'package:travi_crm_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:travi_crm_mobile/features/home/presentation/home_screen.dart';

import 'helpers/fake_token_storage.dart';

void main() {
  final config = ApiConfig(baseUri: Uri.parse('http://localhost:5131'));

  http.Response successResponse() => http.Response(
        jsonEncode({
          'token': 'jwt-de-prueba',
          'expiresAt': '2026-09-24T10:00:00Z',
        }),
        200,
      );

  MockClient successClient() => MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/auth/login');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['email'], 'ana@travi.com');
        expect(body['password'], 'clave-segura');
        return successResponse();
      });

  Future<void> pumpApp(
    WidgetTester tester, {
    ApiClient? apiClient,
    FakeTokenStorage? storage,
  }) async {
    AppRouter.router.go(AppRouter.splash);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(
            apiClient ?? ApiClient(client: successClient(), config: config),
          ),
          tokenStorageProvider.overrideWithValue(
            storage ?? FakeTokenStorage(),
          ),
        ],
        child: const TraviApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  }

  group('LoginScreen', () {
    testWidgets('muestra los campos, el encabezado y el botón', (tester) async {
      await pumpApp(tester);

      expect(find.text('TRAVI'), findsOneWidget);
      expect(find.text('CRM'), findsOneWidget);
      expect(
        find.text('Plataforma Inteligente para Asesores Inmobiliarios'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('login_email_field')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('login_password_field')),
        findsOneWidget,
      );
      expect(
        find.text('¿Olvidaste tu contraseña?'),
        findsOneWidget,
      );
      expect(find.text('Mantener sesión activa'), findsOneWidget);
      expect(find.text('30 días'), findsOneWidget);
      expect(find.text('Ingresar a Travi'), findsOneWidget);
    });

    testWidgets('valida el formato del correo y la contraseña', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('El correo es obligatorio.'), findsOneWidget);
      expect(find.text('La contraseña es obligatoria.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'correo-invalido',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Ingresa un correo válido.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'ana@travi.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'clave-segura',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('muestra y oculta la contraseña', (tester) async {
      await pumpApp(tester);

      TextField textField() => tester.widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('login_password_field')),
              matching: find.byType(TextField),
            ),
          );

      expect(textField().obscureText, isTrue);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      expect(textField().obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('activa y desactiva el control de sesión activa', (
      tester,
    ) async {
      await pumpApp(tester);

      Checkbox checkbox() => tester.widget(find.byType(Checkbox));
      expect(checkbox().value, isFalse);

      await tester.tap(find.text('Mantener sesión activa'));
      await tester.pump();
      expect(checkbox().value, isTrue);

      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(checkbox().value, isFalse);
    });

    testWidgets('inicia sesión y navega al Home guardando el JWT', (
      tester,
    ) async {
      final storage = FakeTokenStorage();
      await pumpApp(
        tester,
        apiClient: ApiClient(client: successClient(), config: config),
        storage: storage,
      );

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'ana@travi.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'clave-segura',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Bienvenido a Travi'), findsOneWidget);
      expect(storage.saveCount, 1);
      expect(storage.store['auth_token'], 'jwt-de-prueba');
      expect(
        DateTime.parse(storage.store['auth_expires_at']!),
        DateTime.parse('2026-09-24T10:00:00Z'),
      );
    });

    testWidgets('muestra estado de carga mientras autentica', (tester) async {
      final storage = FakeTokenStorage();
      await pumpApp(
        tester,
        apiClient: ApiClient(
          client: MockClient((request) async {
            await Future<void>.delayed(const Duration(seconds: 1));
            return successResponse();
          }),
          config: config,
        ),
        storage: storage,
      );

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'ana@travi.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'clave-segura',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Ingresar a Travi'), findsNothing);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('muestra mensaje amigable ante credenciales inválidas', (
      tester,
    ) async {
      final storage = FakeTokenStorage();
      await pumpApp(
        tester,
        apiClient: ApiClient(
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'Credenciales inválidas.'}),
              401,
            );
          }),
          config: config,
        ),
        storage: storage,
      );

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'ana@travi.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'contrasena-errada',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Credenciales inválidas. Verifica tu correo y contraseña.',
        ),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(storage.saveCount, 0);
    });

    testWidgets('muestra mensaje amigable ante error de conexión', (
      tester,
    ) async {
      await pumpApp(
        tester,
        apiClient: ApiClient(
          client: MockClient((request) async {
            throw http.ClientException('Connection refused');
          }),
          config: config,
        ),
      );

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'ana@travi.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'clave-segura',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('No se pudo comunicar con el servidor.'),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('no muestra excepciones técnicas al usuario', (tester) async {
      await pumpApp(
        tester,
        apiClient: ApiClient(
          client: MockClient((request) async {
            return http.Response('<html>no json</html>', 200);
          }),
          config: config,
        ),
      );

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'ana@travi.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'clave-segura',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('La respuesta del servidor no fue válida. Inténtalo nuevamente.'),
        findsOneWidget,
      );
      expect(find.textContaining('ApiException'), findsNothing);
      expect(find.textContaining('SyncError'), findsNothing);
    });

    testWidgets('usa el color corporativo en el botón principal', (
      tester,
    ) async {
      await pumpApp(tester);

      final context = tester.element(
        find.byKey(const Key('login_submit_button')),
      );
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('login_submit_button')),
      );
      final effectiveStyle =
          button.style ?? Theme.of(context).filledButtonTheme.style;
      final resolved = effectiveStyle?.backgroundColor?.resolve({});
      expect(resolved, AppColors.primary);
    });
  });
}