import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:travi_crm_mobile/core/network/api_config.dart';

void main() {
  group('defaultApiBaseUri', () {
    test('en Android usa el host del emulador', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final uri = defaultApiBaseUri();

      expect(uri.scheme, 'http');
      expect(uri.host, '10.0.2.2');
      expect(uri.port, 5131);
    });

    test('fuera de Android usa localhost', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final uri = defaultApiBaseUri();

      expect(uri.scheme, 'http');
      expect(uri.host, 'localhost');
      expect(uri.port, 5131);
    });
  });
}
