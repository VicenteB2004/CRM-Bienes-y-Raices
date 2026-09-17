import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

/// Cliente HTTP reutilizable contra la API de Travi.
///
/// Centraliza la URL base y el manejo básico de respuestas.
/// Devuelve el cuerpo JSON decodificado y convierte los fallos en
/// [ApiException] para distinguir errores HTTP, de conexión y de respuesta.
class ApiClient {
  ApiClient({
    required ApiConfig config,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _config = config,
       _client = client ?? http.Client();

  final ApiConfig _config;
  final http.Client _client;
  final Duration timeout;

  static const Map<String, String> _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Uri _uri(String path) => _config.baseUri.resolve(path);

  Future<dynamic> get(String path) {
    return _send(
      () => _client.get(_uri(path), headers: {'Accept': 'application/json'}),
    );
  }

  Future<dynamic> post(String path, {Object? body}) {
    return _send(
      () => _client.post(
        _uri(path),
        headers: _jsonHeaders,
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> _send(Future<http.Response> Function() send) async {
    final response = await _sendWithTimeout(send);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.http(response.statusCode, _errorMessage(response));
    }

    return _decode(response);
  }

  Future<http.Response> _sendWithTimeout(
    Future<http.Response> Function() send,
  ) async {
    try {
      return await send().timeout(timeout);
    } on TimeoutException {
      throw ApiException.connection('The request timed out.');
    } on http.ClientException catch (error) {
      throw ApiException.connection(error.message);
    }
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException.invalidResponse('The response was not valid JSON.');
    }
  }

  String _errorMessage(http.Response response) {
    final body = _tryDecode(response);
    if (body is Map<String, dynamic>) {
      final message = body['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return 'HTTP error ${response.statusCode}';
  }

  dynamic _tryDecode(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }
}

/// Provee el [ApiClient] de la aplicación.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(config: ApiConfig(baseUri: defaultApiBaseUri()));
});
