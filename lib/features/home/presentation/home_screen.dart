import 'package:flutter/material.dart';

/// Home provisional de Travi CRM Mobile.
///
/// Se muestra después del login. Contiene únicamente información
/// mínima de bienvenida hasta que existan los Issues de las
/// funcionalidades reales del CRM.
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
            Text('Bienvenido a Travi', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('Tu sesión se inició correctamente.'),
          ],
        ),
      ),
    );
  }
}
