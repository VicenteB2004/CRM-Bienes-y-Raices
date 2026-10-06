import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

/// Destino de la navegación principal de Travi CRM.
///
/// Define la ruta, la etiqueta y los iconos (activo/inactivo) de cada
/// sección del shell.
class AppShellDestination {
  const AppShellDestination({
    required this.path,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  /// Ruta única dentro del shell.
  final String path;

  /// Etiqueta visible en la barra de navegación.
  final String label;

  /// Icono en estado inactivo.
  final IconData icon;

  /// Icono en estado activo.
  final IconData activeIcon;

  /// Sección inicial: pantalla Home ya existente.
  static const AppShellDestination home = AppShellDestination(
    path: '/app/home',
    label: 'Home',
    icon: Icons.space_dashboard_outlined,
    activeIcon: Icons.space_dashboard,
  );

  static const AppShellDestination agenda = AppShellDestination(
    path: '/app/agenda',
    label: 'Agenda',
    icon: Icons.event_note_outlined,
    activeIcon: Icons.event_note,
  );

  static const AppShellDestination properties = AppShellDestination(
    path: '/app/properties',
    label: 'Inmuebles',
    icon: Icons.villa_outlined,
    activeIcon: Icons.villa,
  );

  static const AppShellDestination clients = AppShellDestination(
    path: '/app/clients',
    label: 'Clientes',
    icon: Icons.people_alt_outlined,
    activeIcon: Icons.people_alt,
  );

  static const AppShellDestination notifications = AppShellDestination(
    path: '/app/notifications',
    label: 'Notificaciones',
    icon: Icons.notifications_active_outlined,
    activeIcon: Icons.notifications_active,
  );

  static const AppShellDestination menu = AppShellDestination(
    path: '/app/menu',
    label: 'Menú',
    icon: Icons.widgets_outlined,
    activeIcon: Icons.widgets,
  );

  /// Orden visual de las seis secciones en la barra.
  static const List<AppShellDestination> all = [
    home,
    agenda,
    properties,
    clients,
    notifications,
    menu,
  ];
}

/// Shell principal de Travi CRM.
///
/// Mantiene visible la barra de navegación inferior mientras el usuario
/// cambia entre las seis secciones, sin duplicarla dentro de cada pantalla.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: MainBottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onDestinationSelected: _selectBranch,
      ),
    );
  }

  void _selectBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

/// Barra de navegación inferior de seis secciones.
///
/// Implementación propia para garantizar una distribución equilibrada en
/// pantallas de aproximadamente 390 px sin recortar etiquetas largas.
class MainBottomNavigationBar extends StatelessWidget {
  const MainBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final destinations = AppShellDestination.all;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Material(
            type: MaterialType.transparency,
            child: Row(
              children: [
                for (var index = 0; index < destinations.length; index++)
                  Expanded(
                    child: _BottomNavigationItem(
                      destination: destinations[index],
                      selected: index == currentIndex,
                      onTap: () => onDestinationSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavigationItem extends StatelessWidget {
  const _BottomNavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            selected ? destination.activeIcon : destination.icon,
            size: 24,
            color: color,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              destination.label,
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}