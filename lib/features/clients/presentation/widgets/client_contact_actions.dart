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

  /// URI de WhatsApp (`https://wa.me/<digitos>`).
  /// `null` cuando no hay teléfono utilizable.
  static Uri? whatsAppUri(String? phone) {
    final trimmed = phone?.trim() ?? '';
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    return digits.isEmpty ? null : Uri.parse('https://wa.me/$digits');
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