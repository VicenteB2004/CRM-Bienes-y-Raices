import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/features/properties/data/models/create_property_request.dart';
import 'package:travi_crm_mobile/features/properties/data/models/property.dart';
import 'package:travi_crm_mobile/features/properties/data/properties_repository.dart';

/// Repositorio falso que evita llamadas HTTP reales en las pruebas.
///
/// Permite programar las respuestas de cada operación y registrar cuántas
/// veces se invocó cada una.
class FakePropertiesRepository extends PropertiesRepository {
  FakePropertiesRepository({
    this.onGetProperties,
    this.onGetProperty,
    this.onCreateProperty,
  }) : super(apiClient: _dummyClient());

  Future<PropertyListPage> Function(String? search, int page)? onGetProperties;
  Future<Property> Function(String id)? onGetProperty;
  Future<Property?> Function(CreatePropertyRequest request)? onCreateProperty;

  int getPropertiesCalls = 0;
  int createCalls = 0;
  CreatePropertyRequest? lastCreateRequest;

  @override
  Future<PropertyListPage> getProperties({
    String? search,
    int page = 1,
    int pageSize = PropertiesRepository.defaultPageSize,
  }) {
    getPropertiesCalls++;
    if (onGetProperties != null) {
      return onGetProperties!(search, page);
    }
    return Future.value(
      PropertyListPage(items: const [], page: page, pageSize: pageSize, totalItems: 0, totalPages: 0),
    );
  }

  @override
  Future<Property> getProperty(String id) {
    if (onGetProperty != null) {
      return onGetProperty!(id);
    }
    throw UnimplementedError('getProperty no configurado en el fake');
  }

  @override
  Future<Property?> createProperty(CreatePropertyRequest request) {
    createCalls++;
    lastCreateRequest = request;
    if (onCreateProperty != null) {
      return onCreateProperty!(request);
    }
    return Future.value(null);
  }

  static ApiClient _dummyClient() {
    return ApiClient(
      config: ApiConfig(baseUri: Uri.parse('http://localhost:5131')),
      client: MockClient((_) async => http.Response('{}', 200)),
    );
  }
}

/// Construye un inmueble de ejemplo con valores del contrato.
Property sampleProperty({
  String id = 'p-1',
  String code = '123456',
  String title = 'Casa de prueba',
  String? propertyType = 'Casa',
  List<String> businessTypes = const ['Vender'],
  String? availability = 'Disponible',
  String? label = 'Ninguno',
  String? physicalStatus = 'Nuevo',
  String? city = 'Guayaquil',
  String? locality = 'Urdesa',
  int? floor = 3,
  double? privateArea = 120,
  double? latitude,
  double? longitude,
  List<PropertyFeature> features = const [],
}) {
  return Property(
    id: id,
    code: code,
    title: title,
    propertyType: propertyType,
    businessTypes: businessTypes,
    availability: availability,
    label: label,
    physicalStatus: physicalStatus,
    city: city,
    locality: locality,
    floor: floor,
    privateArea: privateArea,
    latitude: latitude,
    longitude: longitude,
    features: features,
    createdAt: DateTime.parse('2024-01-15T10:00:00Z'),
  );
}
