import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/features/clients/data/models/client.dart';

void main() {
  Map<String, dynamic> item({
    String? id = 'c1',
    String firstName = 'Ana',
    String lastName = 'Torres',
    String? clientType = 'Comprador',
    String status = 'Nuevo',
    String funnel = 'Clientes',
    String? phone = '0991112233',
    String? landlinePhone,
    String? email = 'ana@travi.com',
    bool allowEmail = true,
    String? address = 'Av. Amazonas 123',
    String managerUserId = 'u1',
    String? createdAt = '2026-09-20T10:30:00Z',
  }) =>
      <String, dynamic>{
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'clientType': clientType,
        'status': status,
        'funnel': funnel,
        'phone': phone,
        'landlinePhone': landlinePhone,
        'email': email,
        'allowEmail': allowEmail,
        'address': address,
        'managerUserId': managerUserId,
        'createdAt': createdAt,
      };

  group('Client.fromJson', () {
    test('parsea todos los campos y compone el nombre completo', () {
      final client = Client.fromJson(item());

      expect(client.id, 'c1');
      expect(client.firstName, 'Ana');
      expect(client.lastName, 'Torres');
      expect(client.clientType, 'Comprador');
      expect(client.status, 'Nuevo');
      expect(client.funnel, 'Clientes');
      expect(client.phone, '0991112233');
      expect(client.landlinePhone, isNull);
      expect(client.email, 'ana@travi.com');
      expect(client.allowEmail, isTrue);
      expect(client.address, 'Av. Amazonas 123');
      expect(client.managerUserId, 'u1');
      expect(client.createdAt, DateTime.parse('2026-09-20T10:30:00Z'));
      expect(client.fullName, 'Ana Torres');
    });

    test('tolera los campos opcionales ausentes o nulos', () {
      final json = item(
        clientType: null,
        phone: null,
        email: null,
        address: null,
      )..remove('landlinePhone');
      final client = Client.fromJson(json);

      expect(client.clientType, isNull);
      expect(client.phone, isNull);
      expect(client.landlinePhone, isNull);
      expect(client.email, isNull);
      expect(client.address, isNull);
      expect(client.fullName, 'Ana Torres');
    });

    test('lanza FormatException cuando falta un campo obligatorio', () {
      final json = item()..remove('id');

      expect(() => Client.fromJson(json), throwsFormatException);
    });

    test('allowEmail por defecto es false cuando el campo no es booleano', () {
      final json = item()..['allowEmail'] = 'no';

      expect(Client.fromJson(json).allowEmail, isFalse);
    });
  });

  group('ClientListPage.fromJson', () {
    test('parsea la paginación y los items', () {
      final page = ClientListPage.fromJson({
        'items': [item(), item(id: 'c2', firstName: 'Luis', lastName: 'Castro')],
        'page': 1,
        'pageSize': 20,
        'totalItems': 2,
        'totalPages': 1,
      });

      expect(page.items, hasLength(2));
      expect(page.page, 1);
      expect(page.pageSize, 20);
      expect(page.totalItems, 2);
      expect(page.totalPages, 1);
      expect(page.hasMore, isFalse);
    });

    test('hasMore es true mientras existan más páginas', () {
      final page = ClientListPage.fromJson({
        'items': [item()],
        'page': 1,
        'pageSize': 20,
        'totalItems': 3,
        'totalPages': 2,
      });

      expect(page.hasMore, isTrue);
    });

    test('lanza FormatException cuando items no es una lista', () {
      expect(
        () => ClientListPage.fromJson({
          'items': 'no-lista',
          'page': 1,
          'pageSize': 20,
          'totalItems': 0,
          'totalPages': 1,
        }),
        throwsFormatException,
      );
    });
  });

  group('ClientDetail.fromJson', () {
    test('parsea el detalle completo con sus campos opcionales', () {
      final detail = ClientDetail.fromJson({
        ...item(),
        'identityDocument': '1712345678',
        'birthDate': '1990-05-14',
        'sourcingChannel': 'Letrero',
        'referredBy': 'Juan',
        'city': 'Quito',
        'observations': 'Prefiere horario vespertino',
        'createdByUserId': 'u0',
      });

      expect(detail.identityDocument, '1712345678');
      expect(detail.birthDate, DateTime(1990, 5, 14));
      expect(detail.sourcingChannel, 'Letrero');
      expect(detail.referredBy, 'Juan');
      expect(detail.city, 'Quito');
      expect(detail.observations, 'Prefiere horario vespertino');
      expect(detail.createdByUserId, 'u0');
      expect(detail.fullName, 'Ana Torres');
    });

    test('acepta birthDate nulo y campos opcionales ausentes', () {
      final detail = ClientDetail.fromJson({
        ...item(),
        'sourcingChannel': 'Referido',
        'createdByUserId': 'u0',
      });

      expect(detail.birthDate, isNull);
      expect(detail.identityDocument, isNull);
      expect(detail.referredBy, isNull);
      expect(detail.city, isNull);
      expect(detail.observations, isNull);
    });

    test('lanza FormatException cuando falta un campo obligatorio', () {
      final json = {
        ...item(),
        'sourcingChannel': 'Letrero',
        'createdByUserId': 'u0',
      }..remove('status');

      expect(() => ClientDetail.fromJson(json), throwsFormatException);
    });
  });
}