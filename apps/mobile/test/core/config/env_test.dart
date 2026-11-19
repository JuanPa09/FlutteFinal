import 'package:docagents/core/config/env.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Env.resolveApiBaseUrl', () {
    test('usa 10.0.2.2 en Android sin override', () {
      expect(
        Env.resolveApiBaseUrl(override: '', platform: TargetPlatform.android),
        'http://10.0.2.2:3000',
      );
    });

    test('usa localhost en iOS sin override', () {
      expect(
        Env.resolveApiBaseUrl(override: '', platform: TargetPlatform.iOS),
        'http://localhost:3000',
      );
    });

    test('el --dart-define tiene prioridad', () {
      expect(
        Env.resolveApiBaseUrl(
          override: 'https://api.docagents.app',
          platform: TargetPlatform.android,
        ),
        'https://api.docagents.app',
      );
    });
  });
}
