import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/features/clients/data/clients_repository.dart';
import 'package:travi_crm_mobile/features/clients/data/models/create_client_request.dart';
import 'package:travi_crm_mobile/features/clients/presentation/providers/create_client_controller.dart';

void main() {
  final config = ApiConfig(baseUri: Uri.parse('http://localhost:5131'));

  ProviderContainer makeContainer(MockClient client) => ProviderContainer(
        overrides: [
          clientsRepositoryProvider.overrideWithValue(
            ClientsRepository(
              apiClient: ApiClient(
                client: client,
                config: config,
                tokenProvider: () async => 'jwt-de-prueba',
              ),
            ),
          ),
        ],
      );

  const request = CreateClientRequest(firstName: 'Ana', lastName: 'Torres');

  test('crea correctamente y deja el estado limpio', () async {
    final container = makeContainer(
      MockClient((_) async => http.Response('', 200)),
    );
    addTearDown(container.dispose);

    final created = await container
        .read(createClientControllerProvider.notifier)
        .create(request);

    expect(created, isTrue);
    final state = container.read(createClientControllerProvider);
    expect(state.isSubmitting, isFalse);
    expect(state.error, isNull);
  });

  test('isSubmitting es true mientras la solicitud está en curso', () async {
    final container = makeContainer(
      MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return http.Response('', 200);
      }),
    );
    addTearDown(container.dispose);

    final future = container
        .read(createClientControllerProvider.notifier)
        .create(request);

    expect(
      container.read(createClientControllerProvider).isSubmitting,
      isTrue,
    );
    await future;
    expect(
      container.read(createClientControllerProvider).isSubmitting,
      isFalse,
    );
  });

  test('ignora un segundo envío mientras hay una operación en curso', () async {
    var posts = 0;
    final container = makeContainer(
      MockClient((_) async {
        posts++;
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return http.Response('', 200);
      }),
    );
    addTearDown(container.dispose);

    final notifier = container.read(createClientControllerProvider.notifier);
    final first = notifier.create(request);
    final second = notifier.create(request);

    expect(await second, isFalse);
    expect(await first, isTrue);
    expect(posts, 1);
  });

  test('un error 400 queda en el estado como mensaje legible', () async {
    final container = makeContainer(
      MockClient((_) async => http.Response('', 400)),
    );
    addTearDown(container.dispose);

    final created = await container
        .read(createClientControllerProvider.notifier)
        .create(request);

    expect(created, isFalse);
    expect(
      container.read(createClientControllerProvider).error,
      'No se pudo guardar el cliente. Verifica los datos del formulario.',
    );
  });

  test('un error 401 se traduce a mensaje de sesión expirada', () async {
    final container = makeContainer(
      MockClient((_) async => http.Response('', 401)),
    );
    addTearDown(container.dispose);

    await container
        .read(createClientControllerProvider.notifier)
        .create(request);

    expect(
      container.read(createClientControllerProvider).error,
      'Tu sesión expiró. Vuelve a iniciar sesión.',
    );
  });

  test('un error de conexión queda en el estado con mensaje legible', () async {
    final container = makeContainer(
      MockClient((_) async => throw http.ClientException('sin red')),
    );
    addTearDown(container.dispose);

    final created = await container
        .read(createClientControllerProvider.notifier)
        .create(request);

    expect(created, isFalse);
    expect(
      container.read(createClientControllerProvider).error,
      'No se pudo comunicar con el servidor. '
          'Verifica tu conexión e inténtalo nuevamente.',
    );
  });

  test('una respuesta inválida se traduce a mensaje comprensible', () async {
    final container = makeContainer(
      MockClient((_) async => http.Response('no-json', 200)),
    );
    addTearDown(container.dispose);

    final created = await container
        .read(createClientControllerProvider.notifier)
        .create(request);

    expect(created, isFalse);
    expect(
      container.read(createClientControllerProvider).error,
      'La respuesta del servidor no fue válida. Inténtalo nuevamente.',
    );
  });

  test('una excepción inesperada se traduce a mensaje genérico', () async {
    final container = makeContainer(
      MockClient((_) async => throw StateError('boom')),
    );
    addTearDown(container.dispose);

    final created = await container
        .read(createClientControllerProvider.notifier)
        .create(request);

    expect(created, isFalse);
    expect(
      container.read(createClientControllerProvider).error,
      'Ocurrió un error inesperado. Inténtalo nuevamente.',
    );
  });
}