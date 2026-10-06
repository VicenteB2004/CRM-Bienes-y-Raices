import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'models/client.dart';
import 'models/create_client_request.dart';

/// Acceso a los clientes de Travi a través de la API.
class ClientsRepository {
  ClientsRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  static const String _clientsPath = '/api/clients';
  static const int defaultPageSize = 20;

  final ApiClient _apiClient;

  /// Consulta paginada de clientes.
  ///
  /// `search` y los filtros ([ClientQuery]) se resuelven en el backend;
  /// no se descargan todos los clientes para filtrar en memoria.
  Future<ClientListPage> getClients({
    String? search,
    String? status,
    String? clientType,
    String? funnel,
    int page = 1,
    int pageSize = defaultPageSize,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'pageSize': '$pageSize',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (status != null && status.isNotEmpty) 'status': status,
      if (clientType != null && clientType.isNotEmpty) 'clientType': clientType,
      if (funnel != null && funnel.isNotEmpty) 'funnel': funnel,
    };

    final response = await _apiClient.get(_clientsPath, query: query);

    return _parsePage(response);
  }

  /// Obtiene el detalle completo de un cliente.
  Future<ClientDetail> getClient(String id) async {
    final response = await _apiClient.get('$_clientsPath/$id');
    if (response is! Map<String, dynamic>) {
      throw ApiException.invalidResponse('La respuesta no fue válida.');
    }
    try {
      return ClientDetail.fromJson(response);
    } on FormatException {
      throw ApiException.invalidResponse('La respuesta del cliente no fue válida.');
    }
  }

  /// Crea un cliente mediante `POST /api/clients`.
  ///
  /// Los campos `Id`, `ManagerUserId`, `CreatedByUserId` y `CreatedAt` los
  /// establece el backend a partir del usuario autenticado; el [request]
  /// solo transporta los datos del formulario.
  Future<void> createClient(CreateClientRequest request) async {
    await _apiClient.post(_clientsPath, body: request.toJson());
  }

  ClientListPage _parsePage(dynamic response) {
    if (response is! Map<String, dynamic>) {
      throw ApiException.invalidResponse('La respuesta no fue válida.');
    }
    try {
      return ClientListPage.fromJson(response);
    } on FormatException {
      throw ApiException.invalidResponse('La respuesta de clientes no fue válida.');
    }
  }
}

/// Provee el [ClientsRepository] de la aplicación.
final clientsRepositoryProvider = Provider<ClientsRepository>((ref) {
  return ClientsRepository(apiClient: ref.watch(apiClientProvider));
});