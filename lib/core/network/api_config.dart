import 'package:flutter/foundation.dart';

/// Override de la URL base definido en tiempo de compilación:
/// `--dart-define=API_BASE_URL=https://api.travi.example`
const String _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

const int _apiPort = 5131;

/// Configuración centralizada de la API de Travi.
class ApiConfig {
  const ApiConfig({required this.baseUri});

  final Uri baseUri;
}

/// Construye la URL base por defecto de la API de Travi.
///
/// Prioriza la URL definida con `--dart-define=API_BASE_URL`.
///
/// En desarrollo, `localhost` no representa al equipo host desde el emulador
/// de Android; en ese caso se utiliza el alias `10.0.2.2`.
Uri defaultApiBaseUri() {
  if (_apiBaseUrlOverride.isNotEmpty) {
    return Uri.parse(_apiBaseUrlOverride);
  }

  final host = kIsWeb || defaultTargetPlatform != TargetPlatform.android
      ? 'localhost'
      : '10.0.2.2';

  return Uri(scheme: 'http', host: host, port: _apiPort);
}
