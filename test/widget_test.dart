import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/app/app.dart';
import 'package:travi_crm_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:travi_crm_mobile/features/auth/presentation/screens/splash_screen.dart';

void main() {
  testWidgets('TraviApp arranca en el Splash y fluye hacia el Login', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: TraviApp()));

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}