/// Solicitud de creación de cliente enviada a `POST /api/clients`.
///
/// Reproduce exactamente el contrato `CreateClientRequest` del backend:
/// `Id`, `CreatedAt`, `CreatedByUserId` y `ManagerUserId` no se envían,
/// porque el backend los deriva del usuario autenticado.
class CreateClientRequest {
  const CreateClientRequest({
    required this.firstName,
    required this.lastName,
    this.identityDocument,
    this.birthDate,
    this.phone,
    this.landlinePhone,
    this.email,
    this.allowEmail = defaultAllowEmail,
    this.clientType,
    this.funnel = defaultFunnel,
    this.status = defaultStatus,
    this.sourcingChannel = defaultSourcingChannel,
    this.referredBy,
    this.city,
    this.address,
    this.observations,
  });

  /// `AllowEmail` inicial para una creación normal.
  static const bool defaultAllowEmail = true;

  /// Embudo principal de clientes soportado por el backend.
  static const String defaultFunnel = 'Clientes';

  /// Estado comercial inicial para una creación normal.
  static const String defaultStatus = 'Nuevo';

  /// Medio de captación inicial para una creación normal.
  static const String defaultSourcingChannel = 'NingunMedio';

  final String firstName;
  final String lastName;
  final String? identityDocument;
  final DateTime? birthDate;
  final String? phone;
  final String? landlinePhone;
  final String? email;
  final bool allowEmail;

  /// Tipo de cliente soportado por el backend. `null` = sin especificar.
  final String? clientType;
  final String funnel;
  final String status;
  final String sourcingChannel;
  final String? referredBy;
  final String? city;
  final String? address;
  final String? observations;

  /// Serializa el payload JSON.
  ///
  /// Las cadenas opcionales vacías se omiten; el backend aplica los valores
  /// por defecto cuando un campo no viaja en la solicitud.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      if (_filled(identityDocument)) 'identityDocument': identityDocument!.trim(),
      if (birthDate != null) 'birthDate': birthDate!.toIso8601String(),
      if (_filled(phone)) 'phone': phone!.trim(),
      if (_filled(landlinePhone)) 'landlinePhone': landlinePhone!.trim(),
      if (_filled(email)) 'email': email!.trim(),
      'allowEmail': allowEmail,
      if (_filled(clientType)) 'clientType': clientType!.trim(),
      'funnel': funnel,
      'status': status,
      'sourcingChannel': sourcingChannel,
      if (_filled(referredBy)) 'referredBy': referredBy!.trim(),
      if (_filled(city)) 'city': city!.trim(),
      if (_filled(address)) 'address': address!.trim(),
      if (_filled(observations)) 'observations': observations!.trim(),
    };
  }

  static bool _filled(String? value) => value != null && value.trim().isNotEmpty;
}