import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/clients/data/models/create_client_request.dart';

void main() {
  group('CreateClientRequest.toJson', () {
    test('envía los obligatorios y los valores por defecto del contrato', () {
      const request = CreateClientRequest(
        firstName: 'Ana',
        lastName: 'Torres',
      );

      expect(request.toJson(), <String, dynamic>{
        'firstName': 'Ana',
        'lastName': 'Torres',
        'allowEmail': CreateClientRequest.defaultAllowEmail,
        'funnel': CreateClientRequest.defaultFunnel,
        'status': CreateClientRequest.defaultStatus,
        'sourcingChannel': CreateClientRequest.defaultSourcingChannel,
      });
    });

    test('incluye los campos opcionales cuando se proporcionan', () {
      final request = CreateClientRequest(
        firstName: 'Ana',
        lastName: 'Torres',
        identityDocument: '1712345678',
        birthDate: DateTime(2000, 1, 15),
        phone: '0991112233',
        landlinePhone: '022345678',
        email: 'ana@travi.com',
        clientType: 'Comprador',
        referredBy: 'Juan',
        city: 'Quito',
        address: 'Av. Amazonas',
        observations: 'Prefiere tarde',
      );

      expect(request.toJson(), <String, dynamic>{
        'firstName': 'Ana',
        'lastName': 'Torres',
        'identityDocument': '1712345678',
        'birthDate': '2000-01-15T00:00:00.000',
        'phone': '0991112233',
        'landlinePhone': '022345678',
        'email': 'ana@travi.com',
        'allowEmail': true,
        'clientType': 'Comprador',
        'funnel': 'Clientes',
        'status': 'Nuevo',
        'sourcingChannel': 'NingunMedio',
        'referredBy': 'Juan',
        'city': 'Quito',
        'address': 'Av. Amazonas',
        'observations': 'Prefiere tarde',
      });
    });

    test('omite las cadenas opcionales vacías o de solo espacios', () {
      final request = CreateClientRequest(
        firstName: 'Ana',
        lastName: 'Torres',
        identityDocument: '   ',
        phone: '',
        email: '   ',
        clientType: '   ',
        referredBy: '',
        city: '   ',
        address: '',
        observations: '   ',
      );

      final json = request.toJson();

      expect(json.containsKey('identityDocument'), isFalse);
      expect(json.containsKey('phone'), isFalse);
      expect(json.containsKey('email'), isFalse);
      expect(json.containsKey('clientType'), isFalse);
      expect(json.containsKey('referredBy'), isFalse);
      expect(json.containsKey('city'), isFalse);
      expect(json.containsKey('address'), isFalse);
      expect(json.containsKey('observations'), isFalse);
    });

    test('permite desactivar allowEmail y elegir otro estado', () {
      final request = CreateClientRequest(
        firstName: 'Ana',
        lastName: 'Torres',
        allowEmail: false,
        status: 'EnProceso',
      );

      final json = request.toJson();
      expect(json['allowEmail'], isFalse);
      expect(json['status'], 'EnProceso');
    });
  });
}