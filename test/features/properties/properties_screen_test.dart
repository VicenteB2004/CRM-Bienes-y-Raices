import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/app/router/app_router.dart';
import 'package:travi_crm_mobile/app/shell/app_shell.dart';
import 'package:travi_crm_mobile/app/theme/app_colors.dart';
import 'package:travi_crm_mobile/features/properties/data/models/property.dart';
import 'package:travi_crm_mobile/features/properties/data/properties_repository.dart';
import 'package:travi_crm_mobile/features/properties/presentation/screens/properties_screen.dart';
import 'package:travi_crm_mobile/features/properties/presentation/widgets/property_card.dart';
import 'package:travi_crm_mobile/features/properties/presentation/providers/properties_controller.dart';

import 'properties_test_support.dart';

void main() {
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
  ];

  Future<void> pumpPropertiesDirect(
    WidgetTester tester, {
    List<Property>? properties,
    bool isLoading = false,
    String? error,
    String search = '',
    int totalItems = 2,
    int page = 1,
    bool hasMore = false,
    bool settle = true,
  }) async {
    final container = ProviderContainer(
      overrides: [
        propertiesControllerProvider.overrideWith(
          () => _TestPropertiesController(
            testProperties: properties ?? testProperties,
            testIsLoading: isLoading,
            testError: error,
            testSearch: search,
            testTotalItems: totalItems,
            testPage: page,
            testHasMore: hasMore,
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: PropertiesScreen()),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  Future<void> pumpPropertiesWithRouter(
    WidgetTester tester, {
    List<Property>? properties,
    bool isLoading = false,
    String? error,
    String search = '',
    int totalItems = 2,
    int page = 1,
    bool hasMore = false,
    bool settle = true,
  }) async {
    final container = ProviderContainer(
      overrides: [
        propertiesControllerProvider.overrideWith(
          () => _TestPropertiesController(
            testProperties: properties ?? testProperties,
            testIsLoading: isLoading,
            testError: error,
            testSearch: search,
            testTotalItems: totalItems,
            testPage: page,
            testHasMore: hasMore,
          ),
        ),
      ],
    );

    AppRouter.router.go(AppShellDestination.properties.path);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: AppRouter.router),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  void useViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('PropertiesScreen - pruebas directas (sin router)', () {
    testWidgets('muestra encabezado, búsqueda y listado de inmuebles', (
      tester,
    ) async {
      useViewport(tester, const Size(430, 1000));
      await pumpPropertiesDirect(tester);

      expect(find.byType(PropertiesScreen), findsOneWidget);
      expect(find.text('Inmuebles'), findsWidgets);
      expect(find.text('Cartera comercial de propiedades'), findsOneWidget);
      expect(find.byKey(const Key('properties_search_field')), findsOneWidget);
      final searchField = tester.widget<TextField>(
        find.byKey(const Key('properties_search_field')),
      );
      expect(
        searchField.decoration?.hintText,
        'Buscar por código, título o ubicación',
      );
      expect(find.byKey(const Key('properties_add_button')), findsOneWidget);
      expect(find.byKey(const Key('properties_filter_button')), findsOneWidget);
      expect(find.byKey(const Key('properties_sort_button')), findsOneWidget);
      expect(find.byType(PropertyCard), findsAtLeastNWidgets(1));
    });

    testWidgets(
      'el selector visual muestra Lista activa y Mapa deshabilitado',
      (tester) async {
        await pumpPropertiesDirect(tester);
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
      },
    );

    testWidgets('el botón de agregar está activo y filtros deshabilitado', (
      tester,
    ) async {
      await pumpPropertiesDirect(tester);
      await tester.pumpAndSettle();

      final add = tester.widget<FilledButton>(
        find.byKey(const Key('properties_add_button')),
      );
      final filter = tester.widget<TextButton>(
        find.byKey(const Key('properties_filter_button')),
      );

      expect(add.onPressed, isNotNull);
      expect(filter.onPressed, isNull);
    });

    testWidgets('el contador refleja los inmuebles disponibles', (
      tester,
    ) async {
      await pumpPropertiesDirect(tester);
      await tester.pumpAndSettle();

      expect(find.text('Mostrando 2 inmuebles'), findsOneWidget);
    });

    testWidgets('el ordenamiento permanece deshabilitado', (tester) async {
      await pumpPropertiesDirect(tester);
      await tester.pumpAndSettle();

      final sort = tester.widget<PopupMenuButton<String>>(
        find.byKey(const Key('properties_sort_button')),
      );
      expect(sort.enabled, isFalse);

      await tester.tap(find.byKey(const Key('properties_sort_button')));
      await tester.pumpAndSettle();

      expect(find.byType(PopupMenuItem<String>), findsNothing);
    });

    testWidgets('la búsqueda actualiza el término en el controlador', (
      tester,
    ) async {
      await pumpPropertiesDirect(tester);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('properties_search_field')),
        'trv-7310',
      );
      await tester.pump(const Duration(milliseconds: 500));

      final searchField = tester.widget<TextField>(
        find.byKey(const Key('properties_search_field')),
      );
      expect(searchField.controller?.text, 'trv-7310');
    });

    testWidgets('limpiar la búsqueda limpia el campo', (tester) async {
      await pumpPropertiesDirect(tester);
      await tester.pumpAndSettle();

      // Establecer texto directamente en el controlador para evitar problemas con enterText
      await tester.runAsync(() async {
        final state = tester.state(find.byType(PropertiesScreen));
        final searchField = tester.widget<TextField>(
          find.byKey(const Key('properties_search_field')),
        );
        searchField.controller?.text = 'urdesa';
        // Forzar reconstrucción para que aparezca el botón limpiar
        (state as dynamic).setState(() {});
      });
      await tester.pump();

      await tester.tap(find.byKey(const Key('properties_search_clear')));
      await tester.pumpAndSettle();

      final searchField = tester.widget<TextField>(
        find.byKey(const Key('properties_search_field')),
      );
      expect(searchField.controller?.text, '');
    });

    testWidgets('estado de carga muestra indicador', (tester) async {
      await pumpPropertiesDirect(tester, isLoading: true, settle: false);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('estado de error muestra mensaje y botón de reintento', (
      tester,
    ) async {
      await pumpPropertiesDirect(tester, error: 'Error de conexión');
      await tester.pumpAndSettle();

      expect(find.text('No se pudieron cargar los inmuebles'), findsOneWidget);
      expect(find.text('Error de conexión'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('lista vacía muestra estado vacío', (tester) async {
      await pumpPropertiesDirect(tester, properties: [], totalItems: 0);
      await tester.pumpAndSettle();

      expect(find.text('No se encontraron inmuebles'), findsOneWidget);
      expect(
        find.text('Prueba con otro código, título o ubicación.'),
        findsOneWidget,
      );
      expect(find.text('Mostrando 0 inmuebles'), findsOneWidget);
      expect(find.byType(PropertyCard), findsNothing);
    });

    testWidgets('las tarjetas del listado son pulsables', (tester) async {
      await pumpPropertiesDirect(tester);
      await tester.pumpAndSettle();

      final card = find.byKey(const Key('property_card_p-1'));
      expect(card, findsOneWidget);

      expect(
        find.descendant(of: card, matching: find.byType(InkWell)),
        findsOneWidget,
      );

      expect(find.text('Ver detalles →'), findsWidgets);
    });

    testWidgets('el listado se desplaza sin errores ni desbordes', (
      tester,
    ) async {
      useViewport(tester, const Size(390, 844));
      await pumpPropertiesDirect(tester);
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

    testWidgets('la búsqueda espera el debounce antes de consultar', (
      tester,
    ) async {
      final repository = FakePropertiesRepository(
        onGetProperties: (search, page) async {
          return const PropertyListPage(
            items: [],
            page: 1,
            pageSize: 10,
            totalItems: 0,
            totalPages: 0,
          );
        },
      );

      final container = ProviderContainer(
        overrides: [propertiesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: PropertiesScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final afterLoad = repository.getPropertiesCalls;
      expect(afterLoad, 1);

      await tester.enterText(
        find.byKey(const Key('properties_search_field')),
        'casa',
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(repository.getPropertiesCalls, afterLoad);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(repository.getPropertiesCalls, afterLoad + 1);
    });
  });

  group('PropertiesScreen - navegación con router', () {
    testWidgets('Inmuebles queda activa en la navegación inferior', (
      tester,
    ) async {
      useViewport(tester, const Size(430, 1000));
      await pumpPropertiesWithRouter(tester);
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
      await pumpPropertiesWithRouter(tester);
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
  });
}

void useViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Controlador de prueba para simular estados del controlador real.
class _TestPropertiesController extends PropertiesController {
  _TestPropertiesController({
    required this.testProperties,
    required this.testIsLoading,
    required this.testError,
    required this.testSearch,
    required this.testTotalItems,
    required this.testPage,
    required this.testHasMore,
  });

  final List<Property> testProperties;
  final bool testIsLoading;
  final String? testError;
  final String testSearch;
  final int testTotalItems;
  final int testPage;
  final bool testHasMore;

  @override
  PropertiesState build() => PropertiesState(
    properties: testProperties,
    isLoading: testIsLoading,
    error: testError,
    search: testSearch,
    totalItems: testTotalItems,
    page: testPage,
    hasMore: testHasMore,
  );

  @override
  Future<void> load() async {}

  @override
  Future<void> search(String term) async {}

  @override
  Future<void> retry() async {}
}
