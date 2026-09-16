import 'package:flutter/material.dart';

/// Configuración inicial del tema de Travi CRM Mobile.
///
/// Centralizará posteriormente colores, tipografías y estilos.
/// No reproduce todavía el diseño visual definitivo.
abstract final class AppTheme {
  static const Color _seedColor = Color(0xFF1E88E5);

  static ThemeData get light {
    return ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _seedColor));
  }
}
