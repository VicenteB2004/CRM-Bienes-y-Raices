/// Formateadores visuales del listado de Inmuebles.
///
/// Solo adapta la información del modelo a texto legible. No aplican
/// reglas comerciales.
abstract final class PropertyFormatters {
  /// Código del inmueble, por ejemplo `Cód: TRV-8492`.
  static String code(String value) => 'Cód: $value';

  /// Superficie, por ejemplo `58 m²`.
  static String area(double squareMeters) {
    final value = squareMeters == squareMeters.roundToDouble()
        ? squareMeters.round().toString()
        : squareMeters.toStringAsFixed(2);
    return '$value m²';
  }
}