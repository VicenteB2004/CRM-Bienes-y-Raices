import 'package:url_launcher/url_launcher.dart';

/// Construcción y lanzamiento de las acciones de contacto de un cliente.
///
/// Las acciones reciben el teléfono directamente para poder operar tanto
/// con el modelo de lista como con el de detalle. La llamada y WhatsApp
/// requieren teléfono; cuando no existe, las acciones no se ofrecen para
/// no mostrar botones que no funcionan.
abstract final class ClientContactActions {
  /// URI `tel:` para iniciar una llamada. `null` cuando no hay teléfono.
  static Uri? callUri(String? phone) {
    final trimmed = phone?.trim() ?? '';
    return trimmed.isEmpty ? null : Uri(scheme: 'tel', path: trimmed);
  }

  /// URI de WhatsApp (`https://wa.me/<número internacional>`).
  ///
  /// `wa.me` exige el número en formato internacional completo, sin el
  /// prefijo nacional inicial (`0`). Los números ecuatorianos se guardan
  /// con formato nacional (`0981112233`); se convierten a internacional
  /// (`593981112233`) reemplazando el `0` inicial por el código de país
  /// `593`. Números ya internacionales se conservan tal cual.
  /// Retorna `null` cuando no hay teléfono utilizable.
  static Uri? whatsAppUri(String? phone) {
    final trimmed = phone?.trim() ?? '';
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return null;
    }
    final international = _toInternationalEcuador(digits);
    return Uri.parse('https://wa.me/$international');
  }

  static String _toInternationalEcuador(String digits) {
    if (digits.startsWith('0')) {
      return '593${digits.substring(1)}';
    }
    return digits;
  }

  /// Inicia una llamada usando las capacidades estándar del dispositivo.
  static Future<bool> launchCall(String? phone) async {
    final uri = callUri(phone);
    return uri != null && await launchUrl(uri);
  }

  /// Abre WhatsApp mediante el enlace externo `wa.me`.
  static Future<bool> launchWhatsApp(String? phone) async {
    final uri = whatsAppUri(phone);
    return uri != null && await launchUrl(uri);
  }
}