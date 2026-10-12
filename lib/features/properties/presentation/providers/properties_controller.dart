import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/properties_repository.dart';
import '../../data/models/property.dart';

/// Estado de la vista de inmuebles.
class PropertiesState {
  const PropertiesState({
    this.properties = const [],
    this.totalItems = 0,
    this.isLoading = false,
    this.error,
    this.page = 0,
    this.hasMore = true,
    this.search = '',
  });

  /// Inmuebles de la página actual.
  final List<Property> properties;

  /// Total de inmuebles que cumplen la consulta, según el backend.
  final int totalItems;

  /// `true` durante la carga inicial o de una nueva consulta.
  final bool isLoading;

  /// Mensaje de error legible de la última operación, cuando existe.
  final String? error;

  /// Última página cargada (0 cuando todavía no se cargó ninguna).
  final int page;

  /// `true` mientras existan más páginas por cargar.
  final bool hasMore;

  /// Término de búsqueda actual.
  final String search;

  bool get isEmpty => !isLoading && error == null && properties.isEmpty;

  /// Marcador para diferenciar "no tocar" de "asignar null" en [copyWith].
  static const Object _unset = Object();

  PropertiesState copyWith({
    List<Property>? properties,
    int? totalItems,
    bool? isLoading,
    Object? error = _unset,
    int? page,
    bool? hasMore,
    String? search,
  }) {
    return PropertiesState(
      properties: properties ?? this.properties,
      totalItems: totalItems ?? this.totalItems,
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _unset) ? this.error : error as String?,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      search: search ?? this.search,
    );
  }
}

/// Controlador de la consulta de inmuebles.
///
/// Representa los estados `loading`, `success`, `error` y `empty`.
/// La búsqueda se resuelve en el backend con coincidencias parciales
/// por código, título, dirección y ciudad.
class PropertiesController extends Notifier<PropertiesState> {
  @override
  PropertiesState build() => const PropertiesState();

  static const int _pageSize = 10;

  /// Identificador de la última solicitud iniciada. Sirve para descartar
  /// respuestas obsoletas y evitar que una consulta antigua sobrescriba los
  /// resultados de una búsqueda más reciente.
  int _requestId = 0;

  /// Carga inicial (primera página) con la consulta actual.
  Future<void> load() async {
    await _fetch(reset: true);
  }

  /// Ejecuta una búsqueda por texto. Una cadena vacía restaura la lista.
  Future<void> search(String term) async {
    state = state.copyWith(search: term.trim());
    await _fetch(reset: true);
  }

  /// Reintenta la última solicitud fallida.
  Future<void> retry() async {
    if (state.error == null) {
      return;
    }
    await _fetch(reset: true);
  }

  Future<void> _fetch({required bool reset}) async {
    final current = state;
    final search = current.search;
    final requestId = ++_requestId;

    if (reset) {
      state = current.copyWith(
        isLoading: true,
        error: null,
        properties: const [],
        totalItems: 0,
        page: 0,
        hasMore: true,
      );
    } else {
      state = current.copyWith(isLoading: true, error: null);
    }

    final page = reset ? 1 : current.page + 1;

    try {
      final result = await ref
          .read(propertiesRepositoryProvider)
          .getProperties(page: page, pageSize: _pageSize, search: search);

      // Una respuesta obsoleta no debe reemplazar resultados más recientes.
      if (requestId != _requestId) {
        return;
      }

      state = state.copyWith(
        properties: reset
            ? result.items
            : [...state.properties, ...result.items],
        totalItems: result.totalItems,
        page: result.page,
        hasMore: result.hasMore,
        isLoading: false,
        error: null,
      );
    } catch (error) {
      if (requestId != _requestId) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        error: propertiesErrorMessage(error),
      );
    }
  }
}

/// Provee el [PropertiesController] de la aplicación.
final propertiesControllerProvider =
    NotifierProvider<PropertiesController, PropertiesState>(
      PropertiesController.new,
    );

/// Detalle de un inmueble obtenido de `GET /api/properties/{id}`.
final propertyDetailProvider = FutureProvider.family<Property, String>((
  ref,
  propertyId,
) {
  return ref.watch(propertiesRepositoryProvider).getProperty(propertyId);
});

/// Convierte un error de la consulta de inmuebles en un mensaje legible.
///
/// Las excepciones técnicas nunca se muestran directamente al usuario.
String propertiesErrorMessage(Object error) {
  if (error is ApiException) {
    switch (error.type) {
      case ApiExceptionType.http:
        switch (error.statusCode) {
          case 401:
            return 'Tu sesión expiró. Vuelve a iniciar sesión.';
          case 403:
            return 'No tienes permisos para consultar los inmuebles.';
          default:
            return 'No se pudieron cargar los inmuebles. Inténtalo nuevamente.';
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
