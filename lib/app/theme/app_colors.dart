import 'package:flutter/material.dart';

/// Paleta centralizada del sistema visual de Travi CRM Mobile.
///
/// Los valores provienen de `docs/specs/design-system.md`.
abstract final class AppColors {
  /// Azul Marino Institucional.
  static const Color primary = Color(0xFF001A4D);

  /// Azul Cobalto Activo.
  static const Color secondary = Color(0xFF2563EB);

  /// Acento de la marca.
  static const Color tertiary = Color(0xFFFF8A00);

  /// Ámbar opcional para badges/métricas.
  static const Color amber = Color(0xFFF59E0B);

  /// Fondo neutral.
  static const Color background = Color(0xFFF8FAFC);

  /// Superficies.
  static const Color surface = Color(0xFFFFFFFF);

  /// Bordes.
  static const Color border = Color(0xFFE2E8F0);

  /// Texto principal.
  static const Color textPrimary = Color(0xFF0F172A);

  /// Texto secundario.
  static const Color textSecondary = Color(0xFF64748B);

  /// Error semántico.
  static const Color error = Color(0xFFDC2626);
}