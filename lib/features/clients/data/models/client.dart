/// Cliente de Travi con los datos públicos de la lista.
///
/// Modela exactamente la respuesta de `GET /api/clients` (items).
class Client {
  const Client({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.clientType,
    required this.status,
    required this.funnel,
    this.phone,
    this.landlinePhone,
    this.email,
    required this.allowEmail,
    this.address,
    required this.managerUserId,
    required this.createdAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: _requiredString(json, 'id'),
      firstName: _requiredString(json, 'firstName'),
      lastName: _requiredString(json, 'lastName'),
      clientType: _optionalString(json, 'clientType'),
      status: _requiredString(json, 'status'),
      funnel: _requiredString(json, 'funnel'),
      phone: _optionalString(json, 'phone'),
      landlinePhone: _optionalString(json, 'landlinePhone'),
      email: _optionalString(json, 'email'),
      allowEmail: json['allowEmail'] is bool ? json['allowEmail'] as bool : false,
      address: _optionalString(json, 'address'),
      managerUserId: _requiredString(json, 'managerUserId'),
      createdAt: _requiredDateTime(json, 'createdAt'),
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String? clientType;
  final String status;
  final String funnel;
  final String? phone;
  final String? landlinePhone;
  final String? email;
  final bool allowEmail;
  final String? address;
  final String managerUserId;
  final DateTime createdAt;

  String get fullName => '$firstName $lastName'.trim();
}

/// Respuesta paginada de `GET /api/clients`.
class ClientListPage {
  const ClientListPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  factory ClientListPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException('La respuesta no contiene una lista de items.');
    }

    final items = rawItems.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Un item de la lista no es un objeto válido.');
      }
      return Client.fromJson(item);
    }).toList();

    return ClientListPage(
      items: items,
      page: _requiredInt(json, 'page'),
      pageSize: _requiredInt(json, 'pageSize'),
      totalItems: _requiredInt(json, 'totalItems'),
      totalPages: _requiredInt(json, 'totalPages'),
    );
  }

  /// Clientes de la página actual.
  final List<Client> items;

  /// Página actual (comienza en 1).
  final int page;

  /// Tamaño de página usado por la consulta.
  final int pageSize;

  /// Total de clientes que cumplen la consulta, no solo los devueltos.
  final int totalItems;

  /// Total de páginas disponibles.
  final int totalPages;

  bool get hasMore => page < totalPages;
}

/// Cliente completo devuelto por `GET /api/clients/{id}`.
class ClientDetail {
  const ClientDetail({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.identityDocument,
    this.birthDate,
    this.phone,
    this.landlinePhone,
    this.email,
    required this.allowEmail,
    this.clientType,
    required this.funnel,
    required this.status,
    required this.sourcingChannel,
    this.referredBy,
    this.city,
    this.address,
    this.observations,
    required this.managerUserId,
    required this.createdByUserId,
    required this.createdAt,
  });

  factory ClientDetail.fromJson(Map<String, dynamic> json) {
    final birthDate = json['birthDate'];
    return ClientDetail(
      id: _requiredString(json, 'id'),
      firstName: _requiredString(json, 'firstName'),
      lastName: _requiredString(json, 'lastName'),
      identityDocument: _optionalString(json, 'identityDocument'),
      birthDate: birthDate is String ? DateTime.tryParse(birthDate) : null,
      phone: _optionalString(json, 'phone'),
      landlinePhone: _optionalString(json, 'landlinePhone'),
      email: _optionalString(json, 'email'),
      allowEmail: json['allowEmail'] is bool ? json['allowEmail'] as bool : false,
      clientType: _optionalString(json, 'clientType'),
      funnel: _requiredString(json, 'funnel'),
      status: _requiredString(json, 'status'),
      sourcingChannel: _requiredString(json, 'sourcingChannel'),
      referredBy: _optionalString(json, 'referredBy'),
      city: _optionalString(json, 'city'),
      address: _optionalString(json, 'address'),
      observations: _optionalString(json, 'observations'),
      managerUserId: _requiredString(json, 'managerUserId'),
      createdByUserId: _requiredString(json, 'createdByUserId'),
      createdAt: _requiredDateTime(json, 'createdAt'),
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String? identityDocument;
  final DateTime? birthDate;
  final String? phone;
  final String? landlinePhone;
  final String? email;
  final bool allowEmail;
  final String? clientType;
  final String funnel;
  final String status;
  final String sourcingChannel;
  final String? referredBy;
  final String? city;
  final String? address;
  final String? observations;
  final String managerUserId;
  final String createdByUserId;
  final DateTime createdAt;

  String get fullName => '$firstName $lastName'.trim();
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    return value;
  }
  throw FormatException('Campo "$key" ausente o inválido.');
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value;
  }
  throw FormatException('Campo "$key" inválido.');
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  throw FormatException('Campo "$key" ausente o inválido.');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  final parsed = value is String ? DateTime.tryParse(value) : null;
  if (parsed == null) {
    throw FormatException('Campo "$key" inválido.');
  }
  return parsed;
}