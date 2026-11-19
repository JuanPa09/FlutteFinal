import 'package:flutter/foundation.dart';

/// Configuración de entorno de la app.
///
/// `API_BASE_URL` se define al compilar:
/// `flutter run --dart-define=API_BASE_URL=https://api.ejemplo.com`.
/// Si no se define, se usa el backend local según la plataforma (plan 001 §6.5).
abstract final class Env {
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// El emulador de Android ve la Mac en 10.0.2.2; el simulador de iOS, en localhost.
  static String get apiBaseUrl => resolveApiBaseUrl(
    override: _apiBaseUrlOverride,
    platform: defaultTargetPlatform,
  );

  @visibleForTesting
  static String resolveApiBaseUrl({
    required String override,
    required TargetPlatform platform,
  }) {
    if (override.isNotEmpty) return override;
    return platform == TargetPlatform.android
        ? 'http://10.0.2.2:3000'
        : 'http://localhost:3000';
  }
}
