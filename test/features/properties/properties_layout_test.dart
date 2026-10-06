import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/app/app.dart';
import 'package:travi_crm_mobile/app/router/app_router.dart';
import 'package:travi_crm_mobile/app/shell/app_shell.dart';

/// El Issue exige que el listado se adapte a distintos tamaños de pantalla
/// sin overflows ni elementos fuera de la vista.
void main() {
  const smallScreen = Size(320, 640);
  const referenceScreen = Size(390, 844);
  const tabletScreen = Size(768, 1024);

  Future<void> pumpList(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppRouter.router.go(AppShellDestination.properties.path);
    await tester.pumpWidget(const ProviderScope(child: TraviApp()));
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