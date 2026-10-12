import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travi_crm_mobile/core/network/api_client.dart';
import 'package:travi_crm_mobile/core/network/api_config.dart';
import 'package:travi_crm_mobile/features/properties/data/properties_repository.dart';

void main() {
  PropertiesRepository repositoryCapturing(void Function(Uri uri) onRequest) {
    final client = ApiClient(
      config: ApiConfig(baseUri: Uri.parse('http://localhost:5131')),
      client: MockClient((request) async {
        onRequest(request.url);
        return http.Response(
          jsonEncode({
            'items': [],
            'page': 1,
            'pageSize': 10,
            'totalItems': 0,
            'totalPages': 0,
          }),
          200,
        );
      }),
    );
    return PropertiesRepository(apiClient: client);
  }

  test('envía el término recortado como parámetro Search', () async {
    Uri? captured;
    final repository = repositoryCapturing((uri) => captured = uri);

    await repository.getProperties(search: '  Casa  ');

    expect(captured!.queryParameters['search'], 'Casa');
    expect(captured!.queryParameters['page'], '1');
    expect(captured!.queryParameters['pageSize'], '10');
  });

  test('omite el parámetro search cuando el término está vacío', () async {
    Uri? captured;
    final repository = repositoryCapturing((uri) => captured = uri);

    await repository.getProperties(search: '');

    expect(captured!.queryParameters.containsKey('search'), isFalse);
    expect(captured!.path, '/api/properties');
  });
}
