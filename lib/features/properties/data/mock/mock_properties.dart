import '../models/property.dart';

/// Datos de demostración para la ventana de listado de Inmuebles.
///
/// Son únicamente datos de presentación: no provienen de la API ni
/// contienen reglas de negocio. Se reemplazarán cuando exista la fuente
/// de datos definitiva de inmuebles.
abstract final class MockProperties {
  /// Cartera de demostración usada por la pantalla principal.
  static final List<Property> all = [
    Property(
      id: 'p-8492',
      title: 'ALQUILER DE SUITE EN URDESA CENTRAL',
      code: 'TRV-8492',
      photos: _photos('trv-8492', 6),
      price: 650,
      pricePeriod: 'mes',
      diffusionStatus: PropertyDiffusionStatus.inactivo,
      shortDescription:
          'Suite amplia en edificio de nueva construcción, con área social y seguridad 24/7.',
      sector: 'Urdesa Central',
      city: 'Guayaquil',
      country: 'Ecuador',
      advisorName: 'Carlos Arcentales',
      advisorPhone: '0991234567',
      bedrooms: 1,
      bathrooms: 1,
      garageSpaces: 1,
      areaMeters: 58,
    ),
    Property(
      id: 'p-7310',
      title: 'VENTA DE CASA EN LA CERRA',
      code: 'TRV-7310',
      photos: _photos('trv-7310', 4),
      price: 189000,
      diffusionStatus: PropertyDiffusionStatus.activo,
      shortDescription:
          'Casa de dos plantas con patio posterior y cochera para dos vehículos.',
      sector: 'La Cerra',
      city: 'Guayaquil',
      country: 'Ecuador',
      advisorName: 'María Fernanda Ríos',
      advisorPhone: '0997654321',
      bedrooms: 3,
      bathrooms: 3,
      garageSpaces: 2,
      areaMeters: 210,
    ),
    Property(
      id: 'p-6554',
      title: 'ALQUILER DE DEPARTAMENTO EN GARCÍA MORENO',
      code: 'TRV-6554',
      photos: _photos('trv-6554', 5),
      price: 950,
      pricePeriod: 'mes',
      diffusionStatus: PropertyDiffusionStatus.activo,
      shortDescription:
          'Departamento luminoso a dos cuadras del parque, con ascensor y guardianía.',
      sector: 'García Moreno',
      city: 'Guayaquil',
      country: 'Ecuador',
      advisorName: 'Carlos Arcentales',
      advisorPhone: '0991234567',
      bedrooms: 2,
      bathrooms: 2,
      garageSpaces: 1,
      areaMeters: 88,
    ),
    Property(
      id: 'p-9021',
      title: 'VENTA DE PENTHOUSE EN EL CORDOVILLA',
      code: 'TRV-9021',
      photos: _photos('trv-9021', 7),
      price: 320000,
      diffusionStatus: PropertyDiffusionStatus.inactivo,
      shortDescription:
          'Penthouse con terraza privada y vista al río, en edificio de solo cuatro pisos.',
      sector: 'El Cordovilla',
      city: 'Guayaquil',
      country: 'Ecuador',
      advisorName: 'Andrés Villacís',
      advisorPhone: '0988887766',
      bedrooms: 3,
      bathrooms: 3,
      garageSpaces: 2,
      areaMeters: 245,
    ),
    Property(
      id: 'p-1180',
      title: 'ALQUILER DE OFICINA EN EDIFICIO COMERCIAL',
      code: 'TRV-1180',
      photos: _photos('trv-1180', 3),
      price: 1200,
      pricePeriod: 'mes',
      diffusionStatus: PropertyDiffusionStatus.activo,
      shortDescription:
          'Oficina con dos ambientes, sala de reuniones y servicio de limpieza incluido.',
      sector: 'Kennedy Norte',
      city: 'Guayaquil',
      country: 'Ecuador',
      advisorName: 'María Fernanda Ríos',
      advisorPhone: '0997654321',
      bedrooms: 0,
      bathrooms: 2,
      garageSpaces: 1,
      areaMeters: 150,
    ),
    Property(
      id: 'p-2277',
      title: 'VENTA DE FINCA EN VALLE DE LOS COTOS',
      code: 'TRV-2277',
      photos: _photos('trv-2277', 6),
      price: 265000,
      diffusionStatus: PropertyDiffusionStatus.activo,
      shortDescription:
          'Finca con jardín amplio, quarters de servicio y acceso por dos vías.',
      sector: 'Valle de Los Cotos',
      city: 'Samborondón',
      country: 'Ecuador',
      advisorName: 'Andrés Villacís',
      advisorPhone: '0988887766',
      bedrooms: 4,
      bathrooms: 4,
      garageSpaces: 3,
      areaMeters: 420,
    ),
  ];
}

List<String> _photos(String seed, int total) => List<String>.generate(
      total,
      (index) => 'https://picsum.photos/seed/$seed-${index + 1}/800/600',
      growable: false,
    );