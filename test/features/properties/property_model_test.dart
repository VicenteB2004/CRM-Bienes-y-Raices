import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/properties/data/models/property.dart';

void main() {
  group('Property.fromJson', () {
    test('interpreta los campos del contrato, incluido floor numérico', () {
      final property = Property.fromJson({
        'id': 'a1',
        'code': '123456',
        'title': 'Departamento',
        'propertyType': 'Departamento',
        'businessTypes': ['Vender', 'Alquiler'],
        'availability': 'Disponible',
        'label': 'Ninguno',
        'physicalStatus': 'Usado',
        'country': 'Ecuador',
        'province': 'Guayas',
        'city': 'Guayaquil',
        'locality': 'Urdesa',
        'zone': 'Norte',
        'postalCode': '090112',
        'address': 'Av. Principal',
        'latitude': -2.17,
        'longitude': -79.92,
        'officialIdentifier': 'OF-1',
        'yearBuilt': 2010,
        'bedrooms': 3,
        'bathrooms': 2,
        'halfBathrooms': 1,
        'garages': 2,
        'floor': 4,
        'privateArea': 120.0,
        'builtArea': 130.5,
        'totalArea': 150,
        'areaUnit': 'M2',
        'features': [
          {'id': 'f1', 'name': 'Piscina', 'category': 'Externa'},
        ],
        'createdAt': '2024-01-15T10:00:00Z',
      });

      expect(property.id, 'a1');
      expect(property.floor, 4);
      expect(property.businessTypes, ['Vender', 'Alquiler']);
      expect(property.areaUnit, 'M2');
      expect(property.features.single.name, 'Piscina');
      expect(property.features.single.category, 'Externa');
      expect(property.locationLabel, 'Urdesa, Guayaquil, Guayas, Ecuador');
    });

    test('acepta campos opcionales ausentes sin errores', () {
      final property = Property.fromJson({
        'id': 'a2',
        'code': '000001',
        'title': 'Terreno',
        'createdAt': '2024-01-15T10:00:00Z',
      });

      expect(property.propertyType, isNull);
      expect(property.floor, isNull);
      expect(property.businessTypes, isEmpty);
      expect(property.features, isEmpty);
    });

    test('lanza FormatException si floor no es numérico', () {
      expect(
        () => Property.fromJson({
          'id': 'a3',
          'code': '000002',
          'title': 'Casa',
          'floor': 'planta alta',
          'createdAt': '2024-01-15T10:00:00Z',
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('PropertyListPage.fromJson', () {
    test('interpreta la respuesta paginada y calcula hasMore', () {
      final page = PropertyListPage.fromJson({
        'items': [
          {
            'id': 'a1',
            'code': '1',
            'title': 'Uno',
            'createdAt': '2024-01-15T10:00:00Z',
          },
        ],
        'page': 1,
        'pageSize': 10,
        'totalItems': 25,
        'totalPages': 3,
      });

      expect(page.items, hasLength(1));
      expect(page.totalItems, 25);
      expect(page.hasMore, isTrue);
    });

    test('lanza FormatException cuando falta la lista de items', () {
      expect(
        () => PropertyListPage.fromJson({'page': 1}),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
