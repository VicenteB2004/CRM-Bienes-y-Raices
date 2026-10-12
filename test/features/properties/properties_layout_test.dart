import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/properties/data/models/property.dart';
import 'package:travi_crm_mobile/features/properties/presentation/screens/properties_screen.dart';
import 'package:travi_crm_mobile/features/properties/presentation/providers/properties_controller.dart';

/// El Issue exige que el listado se adapte a distintos tamaños de pantalla
/// sin overflows ni elementos fuera de la vista.
void main() {
  const smallScreen = Size(320, 640);
  const referenceScreen = Size(390, 844);
  const tabletScreen = Size(768, 1024);

  final testProperties = [
    Property(
      id: 'p-1',
      code: 'TRV-8492',
      title: 'ALQUILER DE SUITE EN URDESA CENTRAL',
      propertyType: 'Departamento',
      businessTypes: ['Alquiler'],
      availability: 'Disponible',
      country: 'Ecuador',
      province: 'Guayas',
      city: 'Guayaquil',
      locality: 'Urdesa Central',
      bedrooms: 1,
      bathrooms: 1,
      garages: 1,
      privateArea: 58.0,
      createdAt: DateTime.parse('2024-01-15T10:00:00Z'),
    ),
    Property(
      id: 'p-2',
      code: 'TRV-7310',
      title: 'VENTA DE CASA EN LA CERRA',
      propertyType: 'Casa',
      businessTypes: ['Venta'],
      availability: 'Disponible',
      country: 'Ecuador',
      province: 'Guayas',
      city: 'Guayaquil',
      locality: 'La Cerra',
      bedrooms: 3,
      bathrooms: 2,
      garages: 2,
      privateArea: 210.0,
      createdAt: DateTime.parse('2023-06-10T10:00:00Z'),
    ),
    Property(
      id: 'p-3',
      code: 'TRV-6554',
      title: 'ALQUILER DE DEPARTAMENTO EN GARCÍA MORENO',
      propertyType: 'Departamento',
      businessTypes: ['Alquiler'],
      availability: 'Disponible',
      country: 'Ecuador',
      province: 'Guayas',
      city: 'Guayaquil',
      locality: 'García Moreno',
      bedrooms: 2,
      bathrooms: 2,
      garages: 1,
      privateArea: 88.0,
      createdAt: DateTime.parse('2024-02-20T10:00:00Z'),
    ),
    Property(
      id: 'p-4',
      code: 'TRV-9021',
      title: 'VENTA DE PENTHOUSE EN EL CORDOVILLA',
      propertyType: 'Penthouse',
      businessTypes: ['Venta'],
      availability: 'Disponible',
      country: 'Ecuador',
      province: 'Guayas',
      city: 'Guayaquil',
      locality: 'El Cordovilla',
      bedrooms: 3,
      bathrooms: 3,
      garages: 2,
      privateArea: 245.0,
      createdAt: DateTime.parse('2023-11-05T10:00:00Z'),
    ),
    Property(
      id: 'p-5',
      code: 'TRV-1180',
      title: 'ALQUILER DE OFICINA EN EDIFICIO COMERCIAL',
      propertyType: 'Oficina',
      businessTypes: ['Alquiler'],
      availability: 'Disponible',
      country: 'Ecuador',
      province: 'Guayas',
      city: 'Guayaquil',
      locality: 'Kennedy Norte',
      bedrooms: 0,
      bathrooms: 2,
      garages: 1,
      privateArea: 150.0,
      createdAt: DateTime.parse('2024-03-01T10:00:00Z'),
    ),
    Property(
      id: 'p-6',
      code: 'TRV-2277',
      title: 'VENTA DE FINCA EN VALLE DE LOS COTOS',
      propertyType: 'Finca',
      businessTypes: ['Venta'],
      availability: 'Disponible',
      country: 'Ecuador',
      province: 'Guayas',
      city: 'Samborondón',
      locality: 'Valle de Los Cotos',
      bedrooms: 4,
      bathrooms: 4,
      garages: 3,
      privateArea: 420.0,
      createdAt: DateTime.parse('2023-09-15T10:00:00Z'),
    ),
  ];

  Future<void> pumpList(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        propertiesControllerProvider.overrideWith(
          () => _TestLayoutPropertiesController(testProperties),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: PropertiesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollList(WidgetTester tester, {int times = 4}) async {
    for (var index = 0; index < times; index++) {
      await tester.drag(
        find.byKey(const Key('properties_list')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Se produjo una excepción al desplazarse en el paso $index.',
      );
    }
  }

  testWidgets('el listado se adapta a una pantalla pequeña sin overflow', (
    tester,
  ) async {
    await pumpList(tester, smallScreen);

    expect(find.byKey(const Key('properties_list')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await scrollList(tester);
  });

  testWidgets('el listado se adapta a la pantalla de referencia', (
    tester,
  ) async {
    await pumpList(tester, referenceScreen);

    expect(find.byKey(const Key('properties_list')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await scrollList(tester);
  });

  testWidgets('el listado se adapta a una pantalla de tableta', (
    tester,
  ) async {
    await pumpList(tester, tabletScreen);

    expect(find.byKey(const Key('properties_list')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await scrollList(tester, times: 2);
  });
}

/// Controlador de prueba para los tests de layout.
class _TestLayoutPropertiesController extends PropertiesController {
  _TestLayoutPropertiesController(this.testProperties);

  final List<Property> testProperties;

  @override
  PropertiesState build() => PropertiesState(
    properties: testProperties,
    isLoading: false,
    error: null,
    search: '',
    totalItems: testProperties.length,
    page: 1,
    hasMore: false,
  );

  @override
  Future<void> load() async {}

  @override
  Future<void> search(String term) async {}

  @override
  Future<void> retry() async {}
}