/// Valores de enumeración del contrato de Inmuebles.
///
/// Los valores son exactamente los nombres que serializa el backend
/// (`Travi.Domain.Enums`) y nunca deben convertirse a números. Se usan
/// tanto para interpretar la respuesta como para construir el alta.
abstract final class PropertyOptions {
  /// `PropertyType` del backend.
  static const List<String> propertyTypeValues = [
    'Casa',
    'Bodega',
    'Bungalow',
    'Cabana',
    'Campestre',
    'Campos',
    'ChacrasYQuintas',
    'CasaRentera',
    'CasaDePlaya',
    'Chalet',
    'ComplejoTuristico',
    'Condominio',
    'Consultorio',
    'Departamento',
    'Duplex',
    'Edificio',
    'EdificioApartamentos',
    'Finca',
    'FincaHoteles',
    'GalponIndustrial',
    'Garaje',
    'Hostal',
    'Hoteles',
    'Local',
    'LoteTerrenoSolar',
    'LoteComercial',
    'LoteDePlaya',
    'NaveIndustrial',
    'Oficina',
    'Penhouse',
    'Ph',
    'Piso',
    'PropiedadComercial',
    'Terreno',
  ];

  /// `BusinessType` aceptados por `POST /api/properties`.
  static const List<String> businessTypeValues = [
    'Vender',
    'Alquiler',
    'Permutar',
  ];

  /// `PropertyAvailability` del backend.
  static const List<String> availabilityValues = [
    'Disponible',
    'Vendido',
    'Alquilado',
  ];

  /// `PropertyLabel` del backend.
  static const List<String> labelValues = [
    'Ninguno',
    'Alquilado',
    'SalioDeCorretaje',
    'Vendido',
    'NoDisponible',
    'FaltaCA',
    'Reservado',
  ];

  /// `PhysicalStatus` del backend.
  static const List<String> physicalStatusValues = [
    'Nuevo',
    'Usado',
    'Proyecto',
    'EnConstruccion',
  ];

  /// `AreaUnit` del backend.
  static const List<String> areaUnitValues = [
    'M2',
    'Cuadras',
    'Hectareas',
    'Varas',
  ];

  /// Disponibilidad predeterminada del backend cuando no se envía el campo.
  static const String defaultAvailability = 'Disponible';

  /// Etiqueta predeterminada del backend cuando no se envía el campo.
  static const String defaultLabel = 'Ninguno';

  /// Texto legible de un valor de enumeración del contrato.
  static String label(String? value) {
    if (value == null || value.isEmpty) {
      return '—';
    }
    return _labels[value] ?? value;
  }

  static const Map<String, String> _labels = {
    'ChacrasYQuintas': 'Chacras y quintas',
    'CasaRentera': 'Casa rentera',
    'CasaDePlaya': 'Casa de playa',
    'ComplejoTuristico': 'Complejo turístico',
    'EdificioApartamentos': 'Edificio de apartamentos',
    'FincaHoteles': 'Finca hoteles',
    'GalponIndustrial': 'Galpón industrial',
    'LoteTerrenoSolar': 'Lote, terreno o solar',
    'LoteComercial': 'Lote comercial',
    'LoteDePlaya': 'Lote de playa',
    'NaveIndustrial': 'Nave industrial',
    'PropiedadComercial': 'Propiedad comercial',
    'SalioDeCorretaje': 'Salió de corretaje',
    'NoDisponible': 'No disponible',
    'FaltaCA': 'Falta C.A.',
    'EnConstruccion': 'En construcción',
    'M2': 'm²',
    'Hectareas': 'Hectáreas',
  };
}
