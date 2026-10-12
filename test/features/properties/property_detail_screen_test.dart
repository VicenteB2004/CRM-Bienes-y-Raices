import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/core/network/api_exception.dart';
import 'package:travi_crm_mobile/features/properties/data/models/property.dart';
import 'package:travi_crm_mobile/features/properties/data/properties_repository.dart';
import 'package:travi_crm_mobile/features/properties/presentation/screens/property_detail_screen.dart';

import 'properties_test_support.dart';

void main() {
  Future<void> pumpDetail(
    WidgetTester tester,
    FakePropertiesRepository repository, {
    String propertyId = 'p-1',
  }) async {
    tester.view.physicalSize = const Size(600, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [propertiesRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: PropertyDetailScreen(propertyId: propertyId),
        ),
      ),
    );
  }

  testWidgets('muestra el indicador de carga mientras obtiene el detalle', (
    tester,
  ) async {
    final completer = Completer<Property>();
    final repository = FakePropertiesRepository(
      onGetProperty: (_) => completer.future,
    );

    await pumpDetail(tester, repository);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(sampleProperty());
    await tester.pumpAndSettle();
  });

  testWidgets('muestra los datos del inmueble por secciones', (tester) async {
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async => sampleProperty(
        code: '987654',
        title: 'Casa campestre',
        physicalStatus: 'Usado',
        city: 'Samborondón',
        locality: 'La Puntilla',
        floor: 2,
        privateArea: 210,
        features: const [
          PropertyFeature(id: 'f1', name: 'Piscina', category: 'Externa'),
        ],
      ),
    );

    await pumpDetail(tester, repository);
    await tester.pumpAndSettle();

    expect(find.text('Casa campestre'), findsOneWidget);
    expect(find.text('Cód: 987654'), findsOneWidget);
    expect(find.text('Ubicación'), findsOneWidget);
    expect(find.text('La Puntilla'), findsOneWidget);
    expect(find.text('Distribución'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('Tipos de negocio'), findsOneWidget);
    expect(find.text('Características'), findsOneWidget);
    expect(find.text('Piscina'), findsOneWidget);
  });

  testWidgets('no muestra latitud ni longitud aunque existan en el dato', (
    tester,
  ) async {
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async =>
          sampleProperty(latitude: -2.170998, longitude: -79.922356),
    );

    await pumpDetail(tester, repository);
    await tester.pumpAndSettle();

    expect(find.text('Coordenadas'), findsNothing);
    expect(find.textContaining('-2.170998'), findsNothing);
    expect(find.textContaining('-79.922356'), findsNothing);
  });

  testWidgets('muestra el error y permite reintentar', (tester) async {
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async => throw ApiException.connection('sin red'),
    );

    await pumpDetail(tester, repository);
    await tester.pumpAndSettle();

    expect(find.textContaining('No se pudo comunicar con el servidor'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
