/// Estado de difusión del inmueble en portales.
///
/// La definición definitiva de estas reglas pertenece al backend.
/// Este valor solo describe cómo se muestra el inmueble en la tarjeta.
enum PropertyDiffusionStatus {
  /// El inmueble está publicado en portales.
  activo,

  /// El inmueble no está publicado en portales.
  inactivo,
}

/// Inmueble de la lista de Travi.
///
/// Representa únicamente la información resumida que necesita la tarjeta
/// del listado. No es el modelo definitivo del backend: la integración real
/// llegará en un Issue posterior junto con la fuente de datos definitiva.
class Property {
  const Property({
    required this.id,
    required this.title,
    required this.code,
    required this.photos,
    required this.price,
    this.pricePeriod,
    required this.diffusionStatus,
    required this.shortDescription,
    required this.sector,
    required this.city,
    required this.country,
    required this.advisorName,
    required this.advisorPhone,
    required this.bedrooms,
    required this.bathrooms,
    required this.garageSpaces,
    required this.areaMeters,
  });

  final String id;

  /// Título comercial del inmueble.
  final String title;

  /// Código interno, por ejemplo `TRV-8492`.
  final String code;

  /// Fotografías del inmueble. La primera es la principal.
  final List<String> photos;

  /// Valor comercial sin formato.
  final double price;

  /// Periodicidad del valor, por ejemplo `mes`. Nulo para ventas.
  final String? pricePeriod;

  final PropertyDiffusionStatus diffusionStatus;

  /// Extracto breve de la descripción.
  final String shortDescription;

  final String sector;
  final String city;
  final String country;

  /// Asesor encargado del inmueble.
  final String advisorName;

  /// Teléfono del asesor. Se muestra, pero no se marca en este Issue.
  final String advisorPhone;

  final int bedrooms;
  final int bathrooms;
  final int garageSpaces;

  /// Superficie en metros cuadrados.
  final double areaMeters;

  /// Ubicación resumida mostrada en la tarjeta.
  String get locationLabel => '$sector, $city, $country';

  /// Texto del estado de difusión.
  String get diffusionLabel {
    return diffusionStatus == PropertyDiffusionStatus.activo
        ? 'Activo en portales'
        : 'Inactivo para difusión';
  }
}