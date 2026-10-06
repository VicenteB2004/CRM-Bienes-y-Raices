import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/clients_repository.dart';
import '../../data/models/create_client_request.dart';

/// Estado de la operación de creación de un cliente.
class CreateClientState {
  const CreateClientState({this.isSubmitting = false, this.error});

  /// `true` mientras la solicitud a `POST /api/clients` está en curso.
  final bool isSubmitting;

  /// Mensaje de error legible de la última operación, cuando existe.
  final String? error;
}

/// Controlador del envío del formulario de creación de clientes.
///
/// Impide envíos múltiples mientras hay una solicitud en curso y traduce los
/// fallos de red en mensajes legibles sin abandonar el formulario.
class CreateClientController extends Notifier<CreateClientState> {
  @override
  CreateClientState build() => const CreateClientState();

  /// Envía el formulario a `POST /api/clients`.
  ///
  /// Retorna `true` cuando el backend respondió correctamente; en cualquier
  /// otro caso deja el error en el estado y retorna `false`. Ignora llamadas
  /// simultáneas mientras hay una operación en curso.
  Future<bool> create(CreateClientRequest request) async {
    if (state.isSubmitting) {
      return false;
    }

    state = const CreateClientState(isSubmitting: true);
    try {
      await ref.read(clientsRepositoryProvider).createClient(request);
      state = const CreateClientState();
      return true;
    } catch (error) {
      state = CreateClientState(error: createClientErrorMessage(error));
      return false;
    }
  }
}

/// Provee el [CreateClientController] de la aplicación.
final createClientControllerProvider =
    NotifierProvider<CreateClientController, CreateClientState>(
      CreateClientController.new,
    );

/// Convierte un error de la creación de clientes en un mensaje legible.
///
/// Las excepciones técnicas nunca se muestran directamente al usuario.
String createClientErrorMessage(Object error) {
  if (error is ApiException) {
    switch (error.type) {
      case ApiExceptionType.http:
        switch (error.statusCode) {
          case 401:
            return 'Tu sesión expiró. Vuelve a iniciar sesión.';
          case 403:
            return 'No tienes permisos para crear clientes.';
          case 400:
            return 'No se pudo guardar el cliente. Verifica los datos del formulario.';
          default:
            return 'No se pudo guardar el cliente. Inténtalo nuevamente.';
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