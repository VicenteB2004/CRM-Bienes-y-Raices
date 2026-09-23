import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/app/app.dart';
import 'package:travi_crm_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:travi_crm_mobile/features/auth/presentation/screens/splash_screen.dart';

void main() {
  testWidgets('Splash muestra el isotipo y el nombre de la marca', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: TraviApp()));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('TRAVI'), findsOneWidget);

    final logo = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/icon/logoTravi.png',
    );
    expect(logo, findsOneWidget);
  });

  testWidgets('Splash navega automáticamente a Login', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TraviApp()));

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}