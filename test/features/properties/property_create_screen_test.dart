import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:travi_crm_mobile/core/network/api_exception.dart';
import 'package:travi_crm_mobile/features/properties/data/properties_repository.dart';
import 'package:travi_crm_mobile/features/properties/presentation/screens/property_create_screen.dart';

import 'properties_test_support.dart';

void main() {
  Future<void> pumpCreate(
    WidgetTester tester,
    FakePropertiesRepository repository, {
    bool withRouter = false,
  }) async {
    tester.view.physicalSize = const Size(600, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('lista')),
        ),
        GoRoute(
          path: '/new',
          builder: (context, state) => const PropertyCreateScreen(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [propertiesRepositoryProvider.overrideWithValue(repository)],
        child: withRouter
            ? MaterialApp.router(routerConfig: router)
            : const MaterialApp(home: PropertyCreateScreen()),
      ),
    );

    if (withRouter) {
      router.push('/new');
    }
    await tester.pumpAndSettle();
  }

  Future<void> fillValidForm(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('create_property_title')),
      'Mi casa',
    );

    await tester.tap(find.byKey(const Key('create_property_type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Casa').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('create_property_physical_status')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuevo').last);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('create_property_business_vender')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('valida los campos obligatorios antes de enviar', (tester) async {
    final repository = FakePropertiesRepository();
    await pumpCreate(tester, repository);

    await tester.ensureVisible(find.byKey(const Key('create_property_submit')));
    await tester.tap(find.byKey(const Key('create_property_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa el título'), findsOneWidget);
    expect(find.text('Selecciona el tipo de inmueble'), findsOneWidget);
    expect(find.text('Selecciona el estado físico'), findsOneWidget);
    expect(
      find.text('Selecciona al menos un tipo de negocio'),
      findsOneWidget,
    );
    expect(repository.createCalls, 0);
  });

  testWidgets('envía el formulario y vuelve al listado tras crear', (
    tester,
  ) async {
    final repository = FakePropertiesRepository(
      onCreateProperty: (_) async => sampleProperty(code: '555555'),
    );
    await pumpCreate(tester, repository, withRouter: true);

    await fillValidForm(tester);
    await tester.ensureVisible(find.byKey(const Key('create_property_submit')));
    await tester.tap(find.byKey(const Key('create_property_submit')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(repository.createCalls, 1);
    expect(repository.lastCreateRequest?.title, 'Mi casa');
    expect(repository.lastCreateRequest?.propertyType, 'Casa');
    expect(repository.lastCreateRequest?.physicalStatus, 'Nuevo');
    expect(repository.lastCreateRequest?.businessTypes, ['Vender']);

    expect(find.text('lista'), findsOneWidget);
    expect(repository.getPropertiesCalls, greaterThan(0));
  });

  testWidgets('no incluye campos de latitud ni longitud', (tester) async {
    final repository = FakePropertiesRepository();
    await pumpCreate(tester, repository);

    expect(find.byKey(const Key('create_property_latitude')), findsNothing);
    expect(find.byKey(const Key('create_property_longitude')), findsNothing);
    expect(find.text('Latitud'), findsNothing);
    expect(find.text('Longitud'), findsNothing);
  });

  testWidgets('muestra el error del servidor y conserva el formulario', (
    tester,
  ) async {
    final repository = FakePropertiesRepository(
      onCreateProperty: (_) async => throw ApiException.http(400, 'bad'),
    );
    await pumpCreate(tester, repository);

    await fillValidForm(tester);
    await tester.ensureVisible(find.byKey(const Key('create_property_submit')));
    await tester.tap(find.byKey(const Key('create_property_submit')));
    await tester.pumpAndSettle();

    expect(
      find.text('No se pudo guardar el inmueble. Verifica los datos del formulario.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('create_property_submit')), findsOneWidget);
    expect(repository.createCalls, 1);
  });
}
