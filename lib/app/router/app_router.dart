import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';

/// Configuración inicial de navegación de Travi CRM Mobile.
///
/// Las rutas protegidas, guards de autenticación y deep links
/// pertenecen a Issues posteriores.
abstract final class AppRouter {
  static const String home = '/';

  static final GoRouter router = GoRouter(
    initialLocation: home,
    routes: [
      GoRoute(path: home, builder: (context, state) => const HomeScreen()),
    ],
  );
}
