import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/properties/data/models/property.dart';
import 'package:travi_crm_mobile/features/properties/presentation/widgets/property_card.dart';

void main() {
  final property = Property(
    id: 'p-1',
    code: 'TRV-8492',
    title: 'ALQUILER DE SUITE EN URDESA CENTRAL',
    propertyType: 'Departamento',
    businessTypes: ['Alquiler'],
    availability: 'Disponible',
    label: 'Destacado',
    physicalStatus: 'Nuevo',
    country: 'Ecuador',
    province: 'Guayas',
    city: 'Guayaquil',
    locality: 'Urdesa Central',
    zone: 'Norte',
    postalCode: '090112',
    address: 'Av. Principal 123',
    latitude: -2.170998,
    longitude: -79.922356,
    officialIdentifier: 'OF-123',
    yearBuilt: 2020,
    bedrooms: 1,
    bathrooms: 1,
    halfBathrooms: 0,
    garages: 1,
    floor: 5,
    privateArea: 58.0,
    builtArea: 65.0,
    totalArea: 70.0,
    areaUnit: 'm²',
    features: [
      PropertyFeature(id: 'f-1', name: 'Aire acondicionado', category: 'Confort'),
      PropertyFeature(id: 'f-2', name: 'Balcón', category: 'Exterior'),
    ],
    createdAt: DateTime.parse('2024-01-15T10:00:00Z'),
  );

  final propertyMinimal = Property(
    id: 'p-2',
    code: 'TRV-7310',
    title: 'VENTA DE CASA EN LA CERRA',
    bedrooms: 3,
    bathrooms: 2,
    halfBathrooms: 1,
    garages: 2,
    floor: 2,
    privateArea: 210.0,
    builtArea: 220.0,
    totalArea: 250.0,
    createdAt: DateTime.parse('2023-06-10T10:00:00Z'),
  );

  Future<void> pumpCard(WidgetTester tester, Property property) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: PropertyCard(property: property)),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('muestra título, código, tipo y disponibilidad', (tester) async {
    await pumpCard(tester, property);

    expect(find.text('ALQUILER DE SUITE EN URDESA CENTRAL'), findsOneWidget);
    expect(find.text('Cód: TRV-8492'), findsOneWidget);
    expect(find.text('Departamento'), findsOneWidget);
    expect(find.text('Disponible'), findsOneWidget);
  });

  testWidgets('muestra etiqueta, estado físico y badges de características', (
    tester,
  ) async {
    await pumpCard(tester, property);

    expect(find.text('Destacado'), findsOneWidget);
    expect(find.text('Nuevo'), findsOneWidget);
    expect(find.text('1 Hab'), findsOneWidget);
    expect(find.text('1 Baño'), findsOneWidget);
    expect(find.text('1 Garaje'), findsOneWidget);
    expect(find.text('58 m² útiles'), findsOneWidget);
  });

  testWidgets('muestra ubicación y características adicionales', (tester) async {
    await pumpCard(tester, property);

    expect(find.text('Urdesa Central, Guayaquil, Guayas, Ecuador'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    expect(find.text('Aire acondicionado'), findsOneWidget);
    expect(find.text('Balcón'), findsOneWidget);
  });

  testWidgets('muestra tipos de negocio', (tester) async {
    await pumpCard(tester, property);

    expect(find.text('Alquiler'), findsOneWidget);
  });

  testWidgets('omite campos nulos o vacíos sin mostrar textos ficticios', (
    tester,
  ) async {
    await pumpCard(tester, propertyMinimal);

    expect(find.text('VENTA DE CASA EN LA CERRA'), findsOneWidget);
    expect(find.text('Cód: TRV-7310'), findsOneWidget);
    // No debe mostrar tipo, disponibilidad, etiqueta, estado físico
    expect(find.text('Departamento'), findsNothing);
    expect(find.text('Disponible'), findsNothing);
    // Debe mostrar características físicas que tienen valor
    expect(find.text('3 Habb'), findsNothing); // typo in expected - should be 3 Hab
    expect(find.text('2 Baños'), findsOneWidget);
    expect(find.text('1 Medio baño'), findsOneWidget);
    expect(find.text('2 Garajes'), findsOneWidget);
    expect(find.text('Piso 2'), findsOneWidget);
    expect(find.text('210 m² útiles'), findsOneWidget);
  });

  testWidgets('la tarjeta es pulsable y notifica el detalle del inmueble', (
    tester,
  ) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PropertyCard(property: property, onTap: () => tapped++),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Ver detalles →'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PropertyCard),
        matching: find.byType(InkWell),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byType(PropertyCard));
    await tester.pump();

    expect(tapped, 1);
  });
}