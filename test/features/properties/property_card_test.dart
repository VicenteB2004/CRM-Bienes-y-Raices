import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/properties/data/models/property.dart';
import 'package:travi_crm_mobile/features/properties/presentation/widgets/property_card.dart';

void main() {
  final suite = const Property(
    id: 'p-1',
    title: 'ALQUILER DE SUITE EN URDESA CENTRAL',
    code: 'TRV-8492',
    photos: [
      'https://example.test/1.jpg',
      'https://example.test/2.jpg',
      'https://example.test/3.jpg',
      'https://example.test/4.jpg',
      'https://example.test/5.jpg',
      'https://example.test/6.jpg',
    ],
    price: 650,
    pricePeriod: 'mes',
    diffusionStatus: PropertyDiffusionStatus.inactivo,
    shortDescription: 'Suite amplia en edificio de nueva construcción.',
    sector: 'Urdesa Central',
    city: 'Guayaquil',
    country: 'Ecuador',
    advisorName: 'Carlos Arcentales',
    advisorPhone: '0991234567',
    bedrooms: 1,
    bathrooms: 1,
    garageSpaces: 1,
    areaMeters: 58,
  );

  final house = const Property(
    id: 'p-2',
    title: 'VENTA DE CASA EN LA CERRA',
    code: 'TRV-7310',
    photos: ['https://example.test/casa.jpg'],
    price: 189000,
    diffusionStatus: PropertyDiffusionStatus.activo,
    shortDescription: 'Casa de dos plantas con patio posterior.',
    sector: 'La Cerra',
    city: 'Guayaquil',
    country: 'Ecuador',
    advisorName: 'María Fernanda Ríos',
    advisorPhone: '0997654321',
    bedrooms: 3,
    bathrooms: 3,
    garageSpaces: 2,
    areaMeters: 210,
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

  testWidgets('muestra la información comercial y el estado de difusión', (
    tester,
  ) async {
    await pumpCard(tester, suite);

    expect(find.text('ALQUILER DE SUITE EN URDESA CENTRAL'), findsOneWidget);
    expect(find.text(r'$650 / mes'), findsOneWidget);
    expect(find.text('Cód: TRV-8492'), findsOneWidget);
    expect(find.text('Inactivo para difusión'), findsOneWidget);
    expect(find.text('Activo en portales'), findsNothing);
  });

  testWidgets('representa también los inmuebles activos en portales', (
    tester,
  ) async {
    await pumpCard(tester, house);

    expect(find.text('Activo en portales'), findsOneWidget);
    expect(find.text(r'$189,000'), findsOneWidget);
    expect(find.text('Cód: TRV-7310'), findsOneWidget);
  });

  testWidgets('muestra descripción corta, ubicación y encargado', (
    tester,
  ) async {
    await pumpCard(tester, suite);

    expect(
      find.text('Suite amplia en edificio de nueva construcción.'),
      findsOneWidget,
    );
    expect(find.text('Urdesa Central, Guayaquil, Ecuador'), findsOneWidget);
    expect(find.text('Carlos Arcentales'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
  });

  testWidgets('muestra las acciones visuales de llamada y chat', (
    tester,
  ) async {
    await pumpCard(tester, suite);

    expect(find.byIcon(Icons.call_outlined), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
  });

  testWidgets('muestra las características principales', (tester) async {
    await pumpCard(tester, suite);

    expect(find.text('1 Hab'), findsOneWidget);
    expect(find.text('1 Baño'), findsOneWidget);
    expect(find.text('1 Garaje'), findsOneWidget);
    expect(find.text('58 m²'), findsOneWidget);
  });

  testWidgets('el carrusel muestra el indicador y la posición inicial', (
    tester,
  ) async {
    await pumpCard(tester, suite);

    expect(find.byKey(const Key('property_photo_counter')), findsOneWidget);
    expect(find.text('1/6'), findsOneWidget);
    expect(find.text('Etiquetar'), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
    expect(find.byKey(const Key('property_photo_page_view')), findsOneWidget);
  });

  testWidgets('el carrusel cambia de fotografía al deslizar', (tester) async {
    await pumpCard(tester, suite);

    await tester.fling(
      find.byKey(const Key('property_photo_page_view')),
      const Offset(-350, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(find.text('2/6'), findsOneWidget);

    await tester.fling(
      find.byKey(const Key('property_photo_page_view')),
      const Offset(-350, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(find.text('3/6'), findsOneWidget);
  });

  testWidgets('un inmueble de una sola foto no muestra paginación', (
    tester,
  ) async {
    await pumpCard(tester, house);

    expect(find.text('1/1'), findsOneWidget);
    expect(find.byKey(const Key('property_photo_page_view')), findsOneWidget);
  });

  testWidgets('Ver detalles es solo visual y no navega', (tester) async {
    await pumpCard(tester, suite);

    expect(find.text('Ver detalles →'), findsOneWidget);

    final card = find.byType(PropertyCard);
    expect(
      find.descendant(of: card, matching: find.byType(InkWell)),
      findsNothing,
    );
    expect(
      find.descendant(of: card, matching: find.byType(TextButton)),
      findsNothing,
    );
    expect(
      find.descendant(of: card, matching: find.byType(GestureDetector)),
      findsNothing,
    );
  });
}