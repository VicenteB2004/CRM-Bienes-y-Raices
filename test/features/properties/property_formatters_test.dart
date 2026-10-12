import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/properties/presentation/utils/property_formatters.dart';

void main() {
  group('PropertyFormatters', () {
    test('antepone el identificador al código', () {
      expect(PropertyFormatters.code('TRV-8492'), 'Cód: TRV-8492');
    });

    test('formatea la superficie en metros cuadrados', () {
      expect(PropertyFormatters.area(58), '58 m²');
      expect(PropertyFormatters.area(87.5), '87.50 m²');
    });
  });
}