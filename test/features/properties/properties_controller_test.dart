import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/core/network/api_exception.dart';
import 'package:travi_crm_mobile/features/properties/data/models/property.dart';
import 'package:travi_crm_mobile/features/properties/data/properties_repository.dart';
import 'package:travi_crm_mobile/features/properties/presentation/providers/properties_controller.dart';

import 'properties_test_support.dart';

void main() {
  ProviderContainer containerWith(FakePropertiesRepository repository) {
    final container = ProviderContainer(
      overrides: [propertiesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    return container;
  }

  PropertyListPage pageOf(List<Property> items) {
    return PropertyListPage(
      items: items,
      page: 1,
      pageSize: 10,
      totalItems: items.length,
      totalPages: 1,
    );
  }

  test('load guarda los inmuebles y el total de la respuesta', () async {
    final repository = FakePropertiesRepository(
      onGetProperties: (_, _) async => pageOf([sampleProperty()]),
    );
    final container = containerWith(repository);

    await container.read(propertiesControllerProvider.notifier).load();

    final state = container.read(propertiesControllerProvider);
    expect(state.isLoading, isFalse);
    expect(state.properties, hasLength(1));
    expect(state.totalItems, 1);
    expect(state.error, isNull);
  });

  test('search propaga el término al repositorio', () async {
    String? received;
    final repository = FakePropertiesRepository(
      onGetProperties: (search, _) async {
        received = search;
        return pageOf([sampleProperty()]);
      },
    );
    final container = containerWith(repository);

    await container
        .read(propertiesControllerProvider.notifier)
        .search('123456');

    expect(received, '123456');
    expect(container.read(propertiesControllerProvider).search, '123456');
  });

  test('un error de red deja el mensaje y no la lista vacía', () async {
    final repository = FakePropertiesRepository(
      onGetProperties: (_, _) async => throw ApiException.connection('sin red'),
    );
    final container = containerWith(repository);

    await container.read(propertiesControllerProvider.notifier).load();

    final state = container.read(propertiesControllerProvider);
    expect(state.error, isNotNull);
    expect(state.isEmpty, isFalse);
  });

  test(
    'una respuesta obsoleta no sobrescribe la búsqueda más reciente',
    () async {
      final slow = Completer<PropertyListPage>();
      final fast = Completer<PropertyListPage>();

      final repository = FakePropertiesRepository(
        onGetProperties: (search, _) {
          if (search == '111') {
            return slow.future;
          }
          return fast.future;
        },
      );
      final container = containerWith(repository);
      final notifier = container.read(propertiesControllerProvider.notifier);

      final first = notifier.search('111');
      final second = notifier.search('222');

      fast.complete(pageOf([sampleProperty(id: 'recent', code: '222')]));
      await second;

      slow.complete(pageOf([sampleProperty(id: 'stale', code: '111')]));
      await first;

      final state = container.read(propertiesControllerProvider);
      expect(state.properties.single.id, 'recent');
    },
  );

  test('search reinicia la paginación a la primera página', () async {
    final requestedPages = <int>[];
    final repository = FakePropertiesRepository(
      onGetProperties: (search, page) async {
        requestedPages.add(page);
        return pageOf([sampleProperty()]);
      },
    );
    final container = containerWith(repository);
    final notifier = container.read(propertiesControllerProvider.notifier);

    await notifier.search('casa');
    await notifier.search('urdesa');

    expect(requestedPages, [1, 1]);
    expect(container.read(propertiesControllerProvider).page, 1);
  });

  test('limpiar la búsqueda solicita el listado sin filtro', () async {
    final requestedTerms = <String?>[];
    final repository = FakePropertiesRepository(
      onGetProperties: (search, page) async {
        requestedTerms.add(search);
        return pageOf([sampleProperty()]);
      },
    );
    final container = containerWith(repository);
    final notifier = container.read(propertiesControllerProvider.notifier);

    await notifier.search('urdesa');
    await notifier.search('');

    expect(requestedTerms, ['urdesa', '']);
    final state = container.read(propertiesControllerProvider);
    expect(state.search, '');
    expect(state.page, 1);
  });
}
