import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/app/app.dart';
import 'package:travi_crm_mobile/app/router/app_router.dart';
import 'package:travi_crm_mobile/app/shell/app_shell.dart';
import 'package:travi_crm_mobile/app/theme/app_colors.dart';
import 'package:travi_crm_mobile/core/widgets/feature_placeholder.dart';
import 'package:travi_crm_mobile/features/home/presentation/home_screen.dart';

void main() {
  Future<void> pumpShell(WidgetTester tester) async {
    AppRouter.router.go(AppRouter.home);
    await tester.pumpWidget(const ProviderScope(child: TraviApp()));
    await tester.pumpAndSettle();
  }

  Finder barLabel(WidgetTester tester, String label) => find.descendant(
        of: find.byType(MainBottomNavigationBar),
        matching: find.text(label),
      );

  Color labelColor(WidgetTester tester, String label) {
    final text = tester.widget<Text>(barLabel(tester, label));
    return text.style!.color!;
  }

  int currentIndex(WidgetTester tester) =>
      tester
          .widget<MainShell>(find.byType(MainShell))
          .navigationShell
          .currentIndex;

  group('MainShell', () {
    testWidgets('renderiza el shell con la barra de navegación inferior', (
      tester,
    ) async {
      await pumpShell(tester);

      expect(find.byType(MainShell), findsOneWidget);
      expect(find.byType(MainBottomNavigationBar), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Home es la sección inicial', (tester) async {
      await pumpShell(tester);

      expect(currentIndex(tester), 0);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Bienvenido a Travi'), findsOneWidget);
    });

    testWidgets('las seis opciones de navegación están presentes', (
      tester,
    ) async {
      await pumpShell(tester);

      for (final destination in AppShellDestination.all) {
        expect(
          barLabel(tester, destination.label),
          findsOneWidget,
          reason: 'Falta la opción "${destination.label}" en la barra.',
        );
      }
    });

    testWidgets('la sección activa usa el color corporativo', (tester) async {
      await pumpShell(tester);

      expect(labelColor(tester, AppShellDestination.home.label),
          AppColors.primary);
      expect(
        labelColor(tester, AppShellDestination.agenda.label),
        AppColors.textSecondary,
      );
    });

    testWidgets('permite navegar a cada sección mostrando su pantalla', (
      tester,
    ) async {
      await pumpShell(tester);

      for (var index = 1; index < AppShellDestination.all.length; index++) {
        final destination = AppShellDestination.all[index];

        await tester.tap(barLabel(tester, destination.label));
        await tester.pumpAndSettle();

        expect(currentIndex(tester), index);
        expect(
          labelColor(tester, destination.label),
          AppColors.primary,
          reason: 'La sección "${destination.label}" debería estar activa.',
        );
      }
    });

    testWidgets('la barra permanece visible al cambiar de sección', (
      tester,
    ) async {
      await pumpShell(tester);

      await tester.tap(barLabel(tester, AppShellDestination.agenda.label));
      await tester.pumpAndSettle();

      expect(find.byType(MainShell), findsOneWidget);
      expect(find.byType(MainBottomNavigationBar), findsOneWidget);
    });

    testWidgets('el Home conserva la pantalla existente', (tester) async {
      await pumpShell(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Tu sesión se inició correctamente.'), findsOneWidget);
    });

    testWidgets('cada sección no implementada muestra su placeholder', (
      tester,
    ) async {
      await pumpShell(tester);

      expect(find.byType(FeaturePlaceholder), findsNothing);

      final notImplemented = AppShellDestination.all.where(
        (destination) =>
            destination != AppShellDestination.clients &&
            destination != AppShellDestination.home &&
            destination != AppShellDestination.properties,
      );

      for (final destination in notImplemented) {
        await tester.tap(barLabel(tester, destination.label));
        await tester.pumpAndSettle();

        final placeholders = tester.widgetList<FeaturePlaceholder>(
          find.byType(FeaturePlaceholder),
        );
        expect(
          placeholders.any((placeholder) => placeholder.title == destination.label),
          isTrue,
          reason: 'La sección "${destination.label}" debería mostrar su placeholder.',
        );
      }
    });

    testWidgets('la barra se distribuye bien en 390 px sin desbordamiento', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpShell(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(MainBottomNavigationBar), findsOneWidget);
      for (final destination in AppShellDestination.all) {
        expect(barLabel(tester, destination.label), findsOneWidget);
      }
    });
  });
}