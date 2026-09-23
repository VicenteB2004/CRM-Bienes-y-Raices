import 'package:flutter/material.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Aplicación principal de Travi CRM Mobile.
///
/// Configura MaterialApp.router con tema y navegación.
class TraviApp extends StatelessWidget {
  const TraviApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Travi CRM Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: AppRouter.router,
    );
  }
}
