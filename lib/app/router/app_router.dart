import 'package:go_router/go_router.dart';

import '../../core/widgets/feature_placeholder.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/clients/presentation/screens/client_detail_screen.dart';
import '../../features/clients/presentation/screens/clients_screen.dart';
import '../../features/clients/presentation/screens/create_client_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/properties/presentation/screens/properties_screen.dart';
import '../../features/properties/presentation/screens/property_create_screen.dart';
import '../../features/properties/presentation/screens/property_detail_screen.dart';
import '../shell/app_shell.dart';

/// Configuración inicial de navegación de Travi CRM Mobile.
///
/// Las rutas protegidas, guards de autenticación y deep links
/// pertenecen a Issues posteriores.
abstract final class AppRouter {
  /// Pantalla inicial.
  static const String splash = '/';

  /// Inicio de sesión.
  static const String login = '/login';

  /// Ruta raíz de la sección inicial del shell principal (Home).
  static String get home => AppShellDestination.home.path;

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: login, builder: (context, state) => const LoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppShellDestination.home.path,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppShellDestination.agenda.path,
                builder: (context, state) => FeaturePlaceholder(
                  title: AppShellDestination.agenda.label,
                  icon: AppShellDestination.agenda.icon,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppShellDestination.properties.path,
                builder: (context, state) => const PropertiesScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const PropertyCreateScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => PropertyDetailScreen(
                      propertyId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppShellDestination.clients.path,
                builder: (context, state) => const ClientsScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const ClientCreateScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ClientDetailScreen(
                      clientId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppShellDestination.notifications.path,
                builder: (context, state) => FeaturePlaceholder(
                  title: AppShellDestination.notifications.label,
                  icon: AppShellDestination.notifications.icon,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppShellDestination.menu.path,
                builder: (context, state) => FeaturePlaceholder(
                  title: AppShellDestination.menu.label,
                  icon: AppShellDestination.menu.icon,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
