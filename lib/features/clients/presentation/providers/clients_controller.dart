import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/clients_repository.dart';
import '../../data/models/client.dart';

/// Estado de la vista de clientes.
class ClientsState {
  const ClientsState({
    this.clients = const [],
    this.totalItems = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.page = 0,
    this.hasMore = true,
    this.search = '',
    this.status,
    this.clientType,
    this.funnel,
  });

  /// Clientes acumulados de las páginas cargadas.
  final List<Client> clients;

  /// Total de clientes que cumplen la consulta, según el backend.
  final int totalItems;

  /// `true` durante la carga inicial o de una nueva consulta.
  final bool isLoading;

  /// `true` durante la carga de la siguiente página.
  final bool isLoadingMore;

  /// Mensaje de error legible de la última operación, cuando existe.
  final String? error;

  /// Última página cargada (0 cuando todavía no se cargó ninguna).
  final int page;

  /// `true` mientras existan más páginas por cargar.
  final bool hasMore;

  final String search;
  final String? status;
  final String? clientType;
  final String? funnel;

  bool get isEmpty => !isLoading && error == null && clients.isEmpty;

  /// Marcador para diferenciar "no tocar" de "asignar null" en [copyWith].
  static const Object _unset = Object();

  ClientsState copyWith({
    List<Client>? clients,
    int? totalItems,
    bool? isLoading,
    bool? isLoadingMore,
    Object? error = _unset,
    int? page,
    bool? hasMore,
    String? search,
    Object? status = _unset,
    Object? clientType = _unset,
    Object? funnel = _unset,
  }) {
    return ClientsState(
      clients: clients ?? this.clients,
      totalItems: totalItems ?? this.totalItems,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: identical(error, _unset) ? this.error : error as String?,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      search: search ?? this.search,
      status: identical(status, _unset) ? this.status : status as String?,
      clientType: identical(clientType, _unset)
          ? this.clientType
          : clientType as String?,
      funnel: identical(funnel, _unset) ? this.funnel : funnel as String?,
    );
  }
}

/// Controlador de la consulta de clientes.
///
/// Representa los estados `loading`, `success`, `error` y `empty`;
/// la búsqueda y los filtros se resuelven en el backend.
class ClientsController extends Notifier<ClientsState> {
  @override
  ClientsState build() => const ClientsState();

  static const int _pageSize = 20;

  /// Carga inicial (primera página) con la consulta actual.
  Future<void> load() async {
    await _fetch(reset: true);
  }

  /// Ejecuta una búsqueda por texto. Una cadena vacía restaura la lista.
  Future<void> search(String term) async {
    state = state.copyWith(search: term.trim());
    await _fetch(reset: true);
  }

  /// Aplica filtros existentes en el backend. `null` deja el filtro en blanco.
  Future<void> applyFilters({
    String? status,
    String? clientType,
    String? funnel,
  }) async {
    state = state.copyWith(
      status: _emptyToNull(status),
      clientType: _emptyToNull(clientType),
      funnel: _emptyToNull(funnel),
    );
    await _fetch(reset: true);
  }

  /// Carga la siguiente página cuando los clientes están paginados.
  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) {
      return;
    }
    await _fetch(reset: false);
  }

  Future<void> _fetch({required bool reset}) async {
    final current = state;
    final search = current.search;
    final status = current.status;
    final clientType = current.clientType;
    final funnel = current.funnel;

    if (reset) {
      state = current.copyWith(
        isLoading: true,
        error: null,
        clients: const [],
        totalItems: 0,
        page: 0,
        hasMore: true,
      );
    } else {
      state = current.copyWith(isLoadingMore: true, error: null);
    }

    final page = reset ? 1 : current.page + 1;

    try {
      final result = await ref.read(clientsRepositoryProvider).getClients(
            page: page,
            pageSize: _pageSize,
            search: search,
            status: status,
            clientType: clientType,
            funnel: funnel,
          );

      state = state.copyWith(
        clients: reset ? result.items : [...state.clients, ...result.items],
        totalItems: result.totalItems,
        page: result.page,
        hasMore: result.hasMore,
        isLoading: false,
        isLoadingMore: false,
        error: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: clientsErrorMessage(error),
      );
    }
  }
}

/// Provee el [ClientsController] de la aplicación.
final clientsControllerProvider =
    NotifierProvider<ClientsController, ClientsState>(ClientsController.new);

/// Detalle de un cliente obtenido de `GET /api/clients/{id}`.
final clientDetailProvider =
    FutureProvider.family<ClientDetail, String>((ref, clientId) {
  return ref.watch(clientsRepositoryProvider).getClient(clientId);
});

String? _emptyToNull(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

/// Convierte un error de la consulta de clientes en un mensaje legible.
///
/// Las excepciones técnicas nunca se muestran directamente al usuario.
String clientsErrorMessage(Object error) {
  if (error is ApiException) {
    switch (error.type) {
      case ApiExceptionType.http:
        switch (error.statusCode) {
          case 401:
            return 'Tu sesión expiró. Vuelve a iniciar sesión.';
          case 403:
            return 'No tienes permisos para consultar los clientes.';
          default:
            return 'No se pudieron cargar los clientes. Inténtalo nuevamente.';
        }
      case ApiExceptionType.connection:
        return 'No se pudo comunicar con el servidor. '
            'Verifica tu conexión e inténtalo nuevamente.';
      case ApiExceptionType.invalidResponse:
        return 'La respuesta del servidor no fue válida. Inténtalo nuevamente.';
    }
  }
  return 'Ocurrió un error inesperado. Inténtalo nuevamente.';
}