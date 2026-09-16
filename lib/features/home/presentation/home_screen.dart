import 'package:flutter/material.dart';

/// Pantalla inicial de Travi CRM Mobile.
///
/// Demuestra que la aplicación base funciona correctamente:
/// Flutter inicia, GoRouter navega, la estructura app/ opera.
/// No representa todavía la pantalla final del CRM.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Travi CRM Mobile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text('Travi CRM', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('La aplicación base está funcionando.'),
          ],
        ),
      ),
    );
  }
}
