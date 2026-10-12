/// Modelo de inmueble que coincide con el DTO de `GET /api/properties`.
class Property {
  const Property({
    required this.id,
    required this.code,
    required this.title,
    this.propertyType,
    this.businessTypes = const [],
    this.availability,
    this.label,
    this.physicalStatus,
    this.country,
    this.province,
    this.city,
    this.locality,
    this.zone,
    this.postalCode,
    this.address,
    this.latitude,
    this.longitude,
    this.officialIdentifier,
    this.yearBuilt,
    this.bedrooms = 0,
    this.bathrooms = 0,
    this.halfBathrooms = 0,
    this.garages = 0,
    this.floor,
    this.privateArea,
    this.builtArea,
    this.totalArea,
    this.areaUnit,
    this.features = const [],
    required this.createdAt,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: _requiredString(json, 'id'),
      code: _requiredString(json, 'code'),
      title: _requiredString(json, 'title'),
      propertyType: _optionalString(json, 'propertyType'),
      businessTypes: _optionalStringList(json, 'businessTypes'),
      availability: _optionalString(json, 'availability'),
      label: _optionalString(json, 'label'),
      physicalStatus: _optionalString(json, 'physicalStatus'),
      country: _optionalString(json, 'country'),
      province: _optionalString(json, 'province'),
      city: _optionalString(json, 'city'),
      locality: _optionalString(json, 'locality'),
      zone: _optionalString(json, 'zone'),
      postalCode: _optionalString(json, 'postalCode'),
      address: _optionalString(json, 'address'),
      latitude: _optionalDouble(json, 'latitude'),
      longitude: _optionalDouble(json, 'longitude'),
      officialIdentifier: _optionalString(json, 'officialIdentifier'),
      yearBuilt: _optionalInt(json, 'yearBuilt'),
      bedrooms: json['bedrooms'] as int? ?? 0,
      bathrooms: json['bathrooms'] as int? ?? 0,
      halfBathrooms: json['halfBathrooms'] as int? ?? 0,
      garages: json['garages'] as int? ?? 0,
      floor: _optionalInt(json, 'floor'),
      privateArea: _optionalDouble(json, 'privateArea'),
      builtArea: _optionalDouble(json, 'builtArea'),
      totalArea: _optionalDouble(json, 'totalArea'),
      areaUnit: _optionalString(json, 'areaUnit'),
      features: _parseFeatures(json['features']),
      createdAt: _requiredDateTime(json, 'createdAt'),
    );
  }

  final String id;
  final String code;
  final String title;
  final String? propertyType;
  final List<String> businessTypes;
  final String? availability;
  final String? label;
  final String? physicalStatus;
  final String? country;
  final String? province;
  final String? city;
  final String? locality;
  final String? zone;
  final String? postalCode;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? officialIdentifier;
  final int? yearBuilt;
  final int bedrooms;
  final int bathrooms;
  final int halfBathrooms;
  final int garages;
  final int? floor;
  final double? privateArea;
  final double? builtArea;
  final double? totalArea;
  final String? areaUnit;
  final List<PropertyFeature> features;
  final DateTime createdAt;

  /// Ubicación resumida para la tarjeta.
  String get locationLabel {
    final parts = <String>[
      if (locality != null && locality!.isNotEmpty) locality!,
      if (city != null && city!.isNotEmpty) city!,
      if (province != null && province!.isNotEmpty) province!,
      if (country != null && country!.isNotEmpty) country!,
    ];
    return parts.join(', ');
  }

  /// Texto del estado físico si está disponible.
  String? get physicalStatusLabel => physicalStatus;

  /// Texto de la etiqueta si está disponible.
  String? get labelText => label;

  /// Badges de características físicas.
  List<String> get physicalFeatureBadges {
    final badges = <String>[];
    if (bedrooms > 0) badges.add('$bedrooms Hab${bedrooms == 1 ? '' : 's'}');
    if (bathrooms > 0) badges.add('$bathrooms Baño${bathrooms == 1 ? '' : 's'}');
    if (halfBathrooms > 0) {
      badges.add('$halfBathrooms Medio baño${halfBathrooms == 1 ? '' : 's'}');
    }
    if (garages > 0) badges.add('$garages Garaje${garages == 1 ? '' : 's'}');
    if (floor != null) badges.add('Piso $floor');
    if (privateArea != null) {
      final area = privateArea!;
      final value = area == area.roundToDouble()
          ? area.round().toString()
          : area.toStringAsFixed(2);
      badges.add('$value m² útiles');
    }
    if (builtArea != null) {
      final area = builtArea!;
      final value = area == area.roundToDouble()
          ? area.round().toString()
          : area.toStringAsFixed(2);
      badges.add('$value m² const.');
    }
    if (totalArea != null) {
      final area = totalArea!;
      final value = area == area.roundToDouble()
          ? area.round().toString()
          : area.toStringAsFixed(2);
      badges.add('$value m² tot.');
    }
    return badges;
  }

  /// Badges de características adicionales del inmueble.
  List<String> get additionalFeatureBadges =>
      features.map((f) => f.name).toList();

  /// Tipos de negocio como badges.
  List<String> get businessTypeBadges =>
      businessTypes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Property && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Característica de un inmueble.
class PropertyFeature {
  const PropertyFeature({
    required this.id,
    required this.name,
    required this.category,
  });

  factory PropertyFeature.fromJson(Map<String, dynamic> json) {
    return PropertyFeature(
      id: _requiredString(json, 'id'),
      name: _requiredString(json, 'name'),
      category: _requiredString(json, 'category'),
    );
  }

  final String id;
  final String name;
  final String category;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyFeature &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Respuesta paginada de `GET /api/properties`.
class PropertyListPage {
  const PropertyListPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  factory PropertyListPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException('La respuesta no contiene una lista de items.');
    }

    final items = rawItems.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Un item de la lista no es un objeto válido.');
      }
      return Property.fromJson(item);
    }).toList();

    return PropertyListPage(
      items: items,
      page: _requiredInt(json, 'page'),
      pageSize: _requiredInt(json, 'pageSize'),
      totalItems: _requiredInt(json, 'totalItems'),
      totalPages: _requiredInt(json, 'totalPages'),
    );
  }

  final List<Property> items;
  final int page;
  final int pageSize;
  final int totalItems;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    return value;
  }
  throw FormatException('Campo "$key" ausente o inválido.');
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value;
  }
  throw FormatException('Campo "$key" inválido.');
}

List<String> _optionalStringList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return const [];
  }
  if (value is List) {
    return value
        .whereType<String>()
        .toList(growable: false);
  }
  throw FormatException('Campo "$key" inválido.');
}

List<PropertyFeature> _parseFeatures(dynamic raw) {
  if (raw is! List) {
    return const [];
  }
  return raw
      .whereType<Map<String, dynamic>>()
      .map(PropertyFeature.fromJson)
      .toList(growable: false);
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  throw FormatException('Campo "$key" ausente o inválido.');
}

int? _optionalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  throw FormatException('Campo "$key" inválido.');
}

double? _optionalDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('Campo "$key" inválido.');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  final parsed = value is String ? DateTime.tryParse(value) : null;
  if (parsed == null) {
    throw FormatException('Campo "$key" inválido.');
  }
  return parsed;
}