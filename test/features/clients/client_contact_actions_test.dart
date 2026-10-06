import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/clients/presentation/widgets/client_contact_actions.dart';

void main() {
  group('callUri', () {
    test('construye la URI de llamada con el teléfono', () {
      expect(
        ClientContactActions.callUri('0991112233').toString(),
        'tel:0991112233',
      );
    });

    test('recorta los espacios del teléfono', () {
      expect(
        ClientContactActions.callUri('  0991112233 ').toString(),
        'tel:0991112233',
      );
    });

    test('codifica los espacios internos en la URI', () {
      expect(
        ClientContactActions.callUri('0991 112 233').toString(),
        'tel:0991%20112%20233',
      );
    });

    test('devuelve null cuando no hay teléfono', () {
      expect(ClientContactActions.callUri(null), isNull);
      expect(ClientContactActions.callUri(''), isNull);
      expect(ClientContactActions.callUri('   '), isNull);
    });
  });

  group('whatsAppUri', () {
    test('convierte un número nacional ecuatoriano a formato internacional', () {
      expect(
        ClientContactActions.whatsAppUri('0981112233').toString(),
        'https://wa.me/593981112233',
      );
    });

    test('omite el 0 nacional cuando el número va con separadores', () {
      expect(
        ClientContactActions.whatsAppUri('0991 112-233').toString(),
        'https://wa.me/593991112233',
      );
    });

    test('conserva un número que ya trae el código de país 593', () {
      expect(
        ClientContactActions.whatsAppUri('+593 98 111 2233').toString(),
        'https://wa.me/593981112233',
      );
    });

    test('devuelve null cuando no hay dígitos utilizables', () {
      expect(ClientContactActions.whatsAppUri(null), isNull);
      expect(ClientContactActions.whatsAppUri(''), isNull);
      expect(ClientContactActions.whatsAppUri('sin numeros'), isNull);
    });
  });
}