import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/home/presentation/home_screen.dart';

/// Configuración inicial de navegación de Travi CRM Mobile.
///
/// Las rutas protegidas, guards de autenticación y deep links
/// pertenecen a Issues posteriores.
abstract final class AppRouter {
  /// Pantalla inicial.
  static const String splash = '/';

  /// Inicio de sesión.
  static const String login = '/login';

  /// Home provisional posterior al login.
  static const String home = '/home';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: home, builder: (context, state) => const HomeScreen()),
    ],
  );
}