import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/create_property_request.dart';
import '../../data/models/property.dart';
import '../../data/properties_repository.dart';

/// Estado de la operación de creación de un inmueble.
class CreatePropertyState {
  const CreatePropertyState({this.isSubmitting = false, this.error});

  /// `true` mientras la solicitud a `POST /api/properties` está en curso.
  final bool isSubmitting;

  /// Mensaje de error legible de la última operación, cuando existe.
  final String? error;
}

/// Controlador del envío del formulario de creación de inmuebles.
///
/// Impide envíos múltiples mientras hay una solicitud en curso y traduce los
/// fallos de red en mensajes legibles sin abandonar el formulario.
class CreatePropertyController extends Notifier<CreatePropertyState> {
  @override
  CreatePropertyState build() => const CreatePropertyState();

  /// Envía el formulario a `POST /api/properties`.
  ///
  /// Retorna el inmueble creado cuando el backend responde correctamente; en
  /// cualquier otro caso deja el error en el estado y retorna `null`. Ignora
  /// llamadas simultáneas mientras hay una operación en curso.
  Future<Property?> create(CreatePropertyRequest request) async {
    if (state.isSubmitting) {
      return null;
    }

    state = const CreatePropertyState(isSubmitting: true);
    try {
      final created = await ref
          .read(propertiesRepositoryProvider)
          .createProperty(request);
      state = const CreatePropertyState();
      return created;
    } catch (error) {
      state = CreatePropertyState(error: createPropertyErrorMessage(error));
      return null;
    }
  }
}

/// Provee el [CreatePropertyController] de la aplicación.
final createPropertyControllerProvider =
    NotifierProvider<CreatePropertyController, CreatePropertyState>(
  CreatePropertyController.new,
);

/// Convierte un error de la creación de inmuebles en un mensaje legible.
///
/// Las excepciones técnicas nunca se muestran directamente al usuario.
String createPropertyErrorMessage(Object error) {
  if (error is ApiException) {
    switch (error.type) {
      case ApiExceptionType.http:
        switch (error.statusCode) {
          case 401:
            return 'Tu sesión expiró. Vuelve a iniciar sesión.';
          case 403:
            return 'No tienes permisos para crear inmuebles.';
          case 400:
            return 'No se pudo guardar el inmueble. Verifica los datos del formulario.';
          default:
            return 'No se pudo guardar el inmueble. Inténtalo nuevamente.';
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
