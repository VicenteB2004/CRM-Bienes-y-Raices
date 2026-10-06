import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/properties/data/mock/mock_properties.dart';
import 'package:travi_crm_mobile/features/properties/presentation/utils/property_formatters.dart';

void main() {
  group('PropertyFormatters', () {
    test('muestra el precio con su periodicidad en alquileres', () {
      final rental = MockProperties.all.firstWhere(
        (property) => property.pricePeriod != null,
      );

      expect(PropertyFormatters.price(rental), r'$650 / mes');
    });

    test('muestra solo el valor cuando no hay periodicidad', () {
      final sale = MockProperties.all.firstWhere(
        (property) => property.pricePeriod == null,
      );

      expect(PropertyFormatters.price(sale), r'$189,000');
    });

    test('antepone el identificador al código', () {
      expect(PropertyFormatters.code('TRV-8492'), 'Cód: TRV-8492');
    });

    test('formatea la superficie en metros cuadrados', () {
      expect(PropertyFormatters.area(58), '58 m²');
      expect(PropertyFormatters.area(87.5), '87.50 m²');
    });

    test('omite las características sin valor', () {
      final office = MockProperties.all.firstWhere(
        (property) => property.bedrooms == 0,
      );

      expect(
        PropertyFormatters.features(office),
        ['2 Baños', '1 Garaje', '150 m²'],
      );
    });

    test('pluraliza las características con más de una unidad', () {
      final suite = MockProperties.all.first;

      expect(PropertyFormatters.features(suite), [
        '1 Hab',
        '1 Baño',
        '1 Garaje',
        '58 m²',
      ]);

      final house = MockProperties.all.firstWhere(
        (property) => property.garageSpaces == 2,
      );
      expect(PropertyFormatters.features(house), contains('2 Garajes'));
    });
  });
}