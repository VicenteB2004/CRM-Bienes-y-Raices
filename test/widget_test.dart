import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/app/app.dart';

void main() {
  testWidgets('TraviApp builds the initial route', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TraviApp()));

    expect(find.text('Travi CRM Mobile'), findsOneWidget);
    expect(find.text('La aplicación base está funcionando.'), findsOneWidget);
  });
}
