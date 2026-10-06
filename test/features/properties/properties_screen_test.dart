import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/app/app.dart';
import 'package:travi_crm_mobile/app/router/app_router.dart';
import 'package:travi_crm_mobile/app/shell/app_shell.dart';
import 'package:travi_crm_mobile/app/theme/app_colors.dart';
import 'package:travi_crm_mobile/features/properties/data/mock/mock_properties.dart';
import 'package:travi_crm_mobile/features/properties/presentation/screens/properties_screen.dart';
import 'package:travi_crm_mobile/features/properties/presentation/widgets/property_card.dart';

void main() {
  Future<void> pumpProperties(WidgetTester tester) async {
    AppRouter.router.go(AppShellDestination.properties.path);
    await tester.pumpWidget(const ProviderScope(child: TraviApp()));
    await tester.pump();
  }

  void useViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('muestra encabezado, búsqueda y listado de inmuebles', (
    tester,
  ) async {
    useViewport(tester, const Size(430, 1000));

    await pumpProperties(tester);
    await tester.pumpAndSettle();

    expect(find.byType(PropertiesScreen), findsOneWidget);
    expect(find.text('Inmuebles'), findsWidgets);
    expect(find.text('Cartera comercial de propiedades'), findsOneWidget);
    expect(find.byKey(const Key('properties_search_field')), findsOneWidget);
    expect(find.byKey(const Key('properties_add_button')), findsOneWidget);
    expect(find.byKey(const Key('properties_filter_button')), findsOneWidget);
    expect(find.byKey(const Key('properties_sort_button')), findsOneWidget);
    expect(find.byType(PropertyCard), findsAtLeastNWidgets(1));
  });

  testWidgets('el selector visual muestra Lista activa y Mapa deshabilitado', (
    tester,
  ) async {
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    final selector = tester.widget<SegmentedButton<Object?>>(
      find.byKey(const Key('properties_view_selector')),
    );
    final segments = selector.segments;

    List<String?> labelsOf(ButtonSegment<Object?> segment) => [
          (segment.label as Text?)?.data,
          (segment.icon as Icon?)?.icon == null
              ? null
              : (segment.icon as Icon).icon.toString(),
        ];

    expect(selector.selected, hasLength(1));
    expect(
      segments.where((segment) => labelsOf(segment).contains('Lista')),
      hasLength(1),
    );
    expect(
      segments.where((segment) => labelsOf(segment).contains('Mapa')),
      hasLength(1),
    );

    final lista = segments.firstWhere(
      (segment) => labelsOf(segment).contains('Lista'),
    );
    final mapa = segments.firstWhere(
      (segment) => labelsOf(segment).contains('Mapa'),
    );

    expect(lista.enabled, isTrue);
    expect(mapa.enabled, isFalse);
    expect(selector.selected, contains(lista.value));
  });

  testWidgets('el botón de agregar y el de filtros son solo visuales', (
    tester,
  ) async {
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    final add = tester.widget<FilledButton>(
      find.byKey(const Key('properties_add_button')),
    );
    final filter = tester.widget<TextButton>(
      find.byKey(const Key('properties_filter_button')),
    );

    expect(add.onPressed, isNull);
    expect(filter.onPressed, isNull);
  });

  testWidgets('el contador refleja los inmuebles disponibles', (
    tester,
  ) async {
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    expect(
      find.text('Mostrando ${MockProperties.all.length} inmuebles'),
      findsOneWidget,
    );
  });

  testWidgets('el ordenamiento visual ofrece relevancia', (tester) async {
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    expect(find.text('Relevancia'), findsOneWidget);

    await tester.tap(find.byKey(const Key('properties_sort_button')));
    await tester.pumpAndSettle();

    expect(find.byType(PopupMenuItem<String>), findsWidgets);
    expect(find.text('Relevancia'), findsWidgets);
  });

  testWidgets('la búsqueda filtra por título, código y sector', (
    tester,
  ) async {
    useViewport(tester, const Size(430, 1000));
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('properties_search_field')),
      'urdesa',
    );
    await tester.pumpAndSettle();

    expect(find.text('Mostrando 1 inmueble'), findsOneWidget);
    expect(find.byType(PropertyCard), findsOneWidget);
    expect(
      find.text('ALQUILER DE SUITE EN URDESA CENTRAL'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('properties_search_field')),
      'trv-7310',
    );
    await tester.pumpAndSettle();

    expect(find.text('VENTA DE CASA EN LA CERRA'), findsOneWidget);
    expect(
      find.text('ALQUILER DE SUITE EN URDESA CENTRAL'),
      findsNothing,
    );

    await tester.enterText(
      find.byKey(const Key('properties_search_field')),
      'valle de los cotos',
    );
    await tester.pumpAndSettle();

    expect(find.text('VENTA DE FINCA EN VALLE DE LOS COTOS'), findsOneWidget);
  });

  testWidgets('sin coincidencias muestra el estado vacío', (tester) async {
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('properties_search_field')),
      'zzzz',
    );
    await tester.pumpAndSettle();

    expect(find.text('No se encontraron inmuebles'), findsOneWidget);
    expect(find.text('Mostrando 0 inmuebles'), findsOneWidget);
    expect(find.byType(PropertyCard), findsNothing);
  });

  testWidgets('limpiar la búsqueda restaura la cartera completa', (
    tester,
  ) async {
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('properties_search_field')),
      'urdesa',
    );
    await tester.pumpAndSettle();
    expect(find.text('Mostrando 1 inmueble'), findsOneWidget);

    await tester.tap(find.byTooltip('Limpiar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Mostrando ${MockProperties.all.length} inmuebles'),
      findsOneWidget,
    );
  });

  testWidgets('la tarjeta muestra el estado de difusión de cada inmueble', (
    tester,
  ) async {
    useViewport(tester, const Size(430, 6000));
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    expect(find.byType(PropertyCard), findsNWidgets(MockProperties.all.length));
    expect(find.text('Inactivo para difusión'), findsWidgets);
    expect(find.text('Activo en portales'), findsWidgets);
    expect(find.text('Ver detalles →'), findsNWidgets(MockProperties.all.length));
  });

  testWidgets('Inmuebles queda activa en la navegación inferior', (
    tester,
  ) async {
    useViewport(tester, const Size(430, 1000));
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    expect(find.byType(MainBottomNavigationBar), findsOneWidget);
    expect(
      tester
          .widget<MainShell>(find.byType(MainShell))
          .navigationShell
          .currentIndex,
      AppShellDestination.all.indexOf(AppShellDestination.properties),
    );

    final label = tester.widget<Text>(
      find.descendant(
        of: find.byType(MainBottomNavigationBar),
        matching: find.text(AppShellDestination.properties.label),
      ),
    );
    expect(label.style?.color, AppColors.primary);
  });

  testWidgets('la navegación inferior sigue funcionando desde Inmuebles', (
    tester,
  ) async {
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(MainBottomNavigationBar),
        matching: find.text(AppShellDestination.clients.label),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PropertiesScreen), findsNothing);
    expect(
      tester
          .widget<MainShell>(find.byType(MainShell))
          .navigationShell
          .currentIndex,
      AppShellDestination.all.indexOf(AppShellDestination.clients),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(MainBottomNavigationBar),
        matching: find.text(AppShellDestination.properties.label),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PropertiesScreen), findsOneWidget);
  });

  testWidgets('no hay navegación hacia una pantalla de detalle', (
    tester,
  ) async {
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    final card = find.byKey(const Key('property_card_p-8492'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.byType(InkWell)),
      findsNothing,
    );

    expect(find.byType(PropertiesScreen), findsOneWidget);
    expect(find.text('Ver detalles →'), findsWidgets);
  });

  testWidgets('el listado se desplaza sin errores ni desbordes', (
    tester,
  ) async {
    useViewport(tester, const Size(390, 844));
    await pumpProperties(tester);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.fling(
      find.byKey(const Key('properties_list')),
      const Offset(0, -1200),
      1200,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('properties_list')), findsOneWidget);
  });
}