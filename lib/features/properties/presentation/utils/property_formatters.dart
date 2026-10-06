import 'package:intl/intl.dart';

import '../../data/models/property.dart';

/// Formateadores visuales del listado de Inmuebles.
///
/// Solo adapte la información del modelo a texto legible. No aplican
/// reglas comerciales: no redondean, no ajustan moneda ni interpretan
/// valores; esa responsabilidad corresponde al backend.
abstract final class PropertyFormatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: 0,
  );

  /// Precio con su periodicidad, por ejemplo `$650 / mes`.
  ///
  /// Cuando el inmueble no tiene periodicidad (ventas) devuelve solo
  /// el valor, por ejemplo `$189,000`.
  static String price(Property property) {
    final amount = _currency.format(property.price);
    final period = property.pricePeriod;
    return period == null || period.isEmpty ? amount : '$amount / $period';
  }

  /// Código del inmueble, por ejemplo `Cód: TRV-8492`.
  static String code(String value) => 'Cód: $value';

  /// Superficie, por ejemplo `58 m²`.
  static String area(double squareMeters) {
    final value = squareMeters == squareMeters.roundToDouble()
        ? squareMeters.round().toString()
        : squareMeters.toStringAsFixed(2);
    return '$value m²';
  }

  /// Badges de características del inmueble.
  ///
  /// Solo incluye las características con valor: por ejemplo, un inmueble
  /// sin garaje no muestra el badge correspondiente.
  static List<String> features(Property property) {
    return <String>[
      if (property.bedrooms > 0) '${property.bedrooms} Hab',
      if (property.bathrooms > 0) '${property.bathrooms} Baño'
          '${property.bathrooms == 1 ? '' : 's'}',
      if (property.garageSpaces > 0)
        '${property.garageSpaces} Garaje'
            '${property.garageSpaces == 1 ? '' : 's'}',
      area(property.areaMeters),
    ];
  }
}