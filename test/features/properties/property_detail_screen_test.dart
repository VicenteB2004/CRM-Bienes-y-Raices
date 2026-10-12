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
    Size size = const Size(600, 2400),
  }) async {
    tester.view.physicalSize = size;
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

  Finder tab(String label) {
    return find.descendant(
      of: find.byType(TabBar),
      matching: find.text(label),
    );
  }

  const sections = <String, String>{
    'Detalles': 'property_section_multimedia',
    'Clientes': 'property_section_clientes',
    'Documentos': 'property_section_documentos',
    'Historial': 'property_section_historial',
    'Publicaciones': 'property_section_publicaciones',
    'Notas': 'property_section_notas',
  };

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

  testWidgets('muestra las seis pestañas', (tester) async {
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async => sampleProperty(),
    );

    await pumpDetail(tester, repository);
    await tester.pumpAndSettle();

    for (final label in sections.keys) {
      expect(tab(label), findsOneWidget, reason: label);
    }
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

  testWidgets('permite cambiar entre pestañas', (tester) async {
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async => sampleProperty(),
    );

    await pumpDetail(tester, repository, size: const Size(1000, 2400));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('property_section_multimedia')), findsOneWidget);

    await tester.tap(tab('Clientes'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('property_section_clientes')), findsOneWidget);
    expect(find.byKey(const Key('property_section_multimedia')), findsNothing);

    await tester.tap(tab('Detalles'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('property_section_multimedia')), findsOneWidget);
  });

  testWidgets('multimedia aparece en Detalles con su estado vacío', (
    tester,
  ) async {
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async => sampleProperty(),
    );

    await pumpDetail(tester, repository);
    await tester.pumpAndSettle();

    expect(find.text('Multimedia'), findsOneWidget);
    expect(find.byKey(const Key('property_section_multimedia')), findsOneWidget);
    expect(find.text('Sin imágenes'), findsOneWidget);
  });

  testWidgets('las cinco secciones pendientes muestran estados vacíos', (
    tester,
  ) async {
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async => sampleProperty(),
    );

    await pumpDetail(tester, repository, size: const Size(1000, 2400));
    await tester.pumpAndSettle();

    const pending = <String, String>{
      'Clientes': 'property_section_clientes',
      'Documentos': 'property_section_documentos',
      'Historial': 'property_section_historial',
      'Publicaciones': 'property_section_publicaciones',
      'Notas': 'property_section_notas',
    };

    for (final entry in pending.entries) {
      await tester.tap(tab(entry.key));
      await tester.pumpAndSettle();
      expect(find.byKey(Key(entry.value)), findsOneWidget, reason: entry.key);
      expect(find.textContaining('soporte en el backend'), findsOneWidget);
    }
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
    var calls = 0;
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async {
        calls++;
        throw ApiException.connection('sin red');
      },
    );

    await pumpDetail(tester, repository);
    await tester.pumpAndSettle();

    expect(find.textContaining('No se pudo comunicar con el servidor'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No se pudo comunicar con el servidor'), findsOneWidget);
    expect(calls, greaterThanOrEqualTo(2));
  });

  testWidgets('no produce desbordamientos en pantalla pequeña', (tester) async {
    final repository = FakePropertiesRepository(
      onGetProperty: (_) async => sampleProperty(),
    );

    await pumpDetail(tester, repository, size: const Size(360, 640));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.tap(tab('Clientes'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
