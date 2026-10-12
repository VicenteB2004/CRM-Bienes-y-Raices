import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'models/create_property_request.dart';
import 'models/property.dart';

/// Acceso a los inmuebles de Travi a través de la API.
class PropertiesRepository {
  PropertiesRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  static const String _propertiesPath = '/api/properties';
  static const int defaultPageSize = 10;

  final ApiClient _apiClient;

  /// Consulta paginada de inmuebles.
  ///
  /// El parámetro `search` se resuelve en el backend con coincidencias
  /// parciales e insensibles a mayúsculas por código, título, dirección
  /// y ciudad.
  Future<PropertyListPage> getProperties({
    String? search,
    int page = 1,
    int pageSize = defaultPageSize,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'pageSize': '$pageSize',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    final response = await _apiClient.get(_propertiesPath, query: query);

    return _parsePage(response);
  }

  /// Obtiene el detalle completo de un inmueble (`GET /api/properties/{id}`).
  Future<Property> getProperty(String id) async {
    final response = await _apiClient.get('$_propertiesPath/$id');
    if (response is! Map<String, dynamic>) {
      throw ApiException.invalidResponse('La respuesta no fue válida.');
    }
    try {
      return Property.fromJson(response);
    } on FormatException {
      throw ApiException.invalidResponse(
        'La respuesta del inmueble no fue válida.',
      );
    }
  }

  /// Crea un inmueble mediante `POST /api/properties`.
  ///
  /// Devuelve el inmueble creado cuando el backend lo incluye en la
  /// respuesta; en caso contrario retorna `null`.
  Future<Property?> createProperty(CreatePropertyRequest request) async {
    final response = await _apiClient.post(
      _propertiesPath,
      body: request.toJson(),
    );

    if (response is! Map<String, dynamic>) {
      return null;
    }
    try {
      return Property.fromJson(response);
    } on FormatException {
      throw ApiException.invalidResponse(
        'La respuesta del inmueble creado no fue válida.',
      );
    }
  }

  PropertyListPage _parsePage(dynamic response) {
    if (response is! Map<String, dynamic>) {
      throw ApiException.invalidResponse('La respuesta no fue válida.');
    }
    try {
      return PropertyListPage.fromJson(response);
    } on FormatException {
      throw ApiException.invalidResponse(
        'La respuesta de inmuebles no fue válida.',
      );
    }
  }
}

/// Provee el [PropertiesRepository] de la aplicación.
final propertiesRepositoryProvider = Provider<PropertiesRepository>((ref) {
  return PropertiesRepository(apiClient: ref.watch(apiClientProvider));
});
