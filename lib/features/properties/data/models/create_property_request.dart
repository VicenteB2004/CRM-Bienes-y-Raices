/// Solicitud de creación de inmueble enviada a `POST /api/properties`.
///
/// Reproduce el contrato `CreatePropertyRequest` del backend. `Id`, `Code`
/// y `CreatedAt` los deriva el backend y no se envían. Los campos nulos se
/// omiten para que el backend aplique sus valores predeterminados.
class CreatePropertyRequest {
  const CreatePropertyRequest({
    required this.title,
    required this.propertyType,
    required this.businessTypes,
    required this.physicalStatus,
    this.availability,
    this.label,
    this.country,
    this.province,
    this.city,
    this.locality,
    this.zone,
    this.postalCode,
    this.address,
    this.officialIdentifier,
    this.yearBuilt,
    this.bedrooms,
    this.bathrooms,
    this.halfBathrooms,
    this.garages,
    this.floor,
    this.privateArea,
    this.builtArea,
    this.totalArea,
    this.areaUnit,
    this.featureIds,
  });

  /// Título del inmueble. Obligatorio, entre 1 y 70 caracteres.
  final String title;

  /// Tipo de inmueble. Obligatorio.
  final String propertyType;

  /// Tipos de negocio. Obligatorio, al menos uno y sin repetidos.
  final List<String> businessTypes;

  /// Estado físico. Obligatorio.
  final String physicalStatus;

  final String? availability;
  final String? label;
  final String? country;
  final String? province;
  final String? city;
  final String? locality;
  final String? zone;
  final String? postalCode;
  final String? address;
  final String? officialIdentifier;
  final int? yearBuilt;
  final int? bedrooms;
  final int? bathrooms;
  final int? halfBathrooms;
  final int? garages;
  final int? floor;
  final double? privateArea;
  final double? builtArea;
  final double? totalArea;
  final String? areaUnit;
  final List<String>? featureIds;

  /// Serializa el payload JSON con los nombres del contrato del backend.
  ///
  /// Las cadenas vacías se omiten; `businessTypes` siempre viaja porque es
  /// obligatorio.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'title': title.trim(),
      'propertyType': propertyType,
      'businessTypes': businessTypes,
      'physicalStatus': physicalStatus,
      if (_filled(availability)) 'availability': availability,
      if (_filled(label)) 'label': label,
      if (_filled(country)) 'country': country!.trim(),
      if (_filled(province)) 'province': province!.trim(),
      if (_filled(city)) 'city': city!.trim(),
      if (_filled(locality)) 'locality': locality!.trim(),
      if (_filled(zone)) 'zone': zone!.trim(),
      if (_filled(postalCode)) 'postalCode': postalCode!.trim(),
      if (_filled(address)) 'address': address!.trim(),
      if (_filled(officialIdentifier)) 'officialIdentifier': officialIdentifier!.trim(),
      if (yearBuilt != null) 'yearBuilt': yearBuilt,
      if (bedrooms != null) 'bedrooms': bedrooms,
      if (bathrooms != null) 'bathrooms': bathrooms,
      if (halfBathrooms != null) 'halfBathrooms': halfBathrooms,
      if (garages != null) 'garages': garages,
      if (floor != null) 'floor': floor,
      if (privateArea != null) 'privateArea': privateArea,
      if (builtArea != null) 'builtArea': builtArea,
      if (totalArea != null) 'totalArea': totalArea,
      if (_filled(areaUnit)) 'areaUnit': areaUnit,
      if (featureIds != null && featureIds!.isNotEmpty) 'featureIds': featureIds,
    };
  }

  static bool _filled(String? value) => value != null && value.trim().isNotEmpty;
}
