import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/env.dart';
import 'network/access_token_holder.dart';
import 'network/auth_interceptor.dart';
import 'network/dio_client.dart';
import 'session/session_events.dart';
import 'storage/secure_session_storage.dart';

/// Dependencias de infraestructura compartidas por todas las features.
/// En los tests se reemplazan con `ProviderScope(overrides: [...])`.

final accessTokenHolderProvider = Provider<AccessTokenHolder>(
  (ref) => AccessTokenHolder(),
);

final secureSessionStorageProvider = Provider<SecureSessionStorage>(
  (ref) => SecureSessionStorage(),
);

final sessionEventsProvider = Provider<SessionEvents>((ref) {
  final events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
});

/// Cómo renovar la sesión. `core` no conoce la feature de auth:
/// la implementación se conecta en `composition_root.dart`.
final sessionRefresherProvider = Provider<SessionRefresher>(
  (ref) => throw UnimplementedError(
    'sessionRefresherProvider debe sobrescribirse en composition_root.dart',
  ),
);

final dioProvider = Provider<Dio>((ref) {
  final dio = createDio(baseUrl: Env.apiBaseUrl);
  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      tokens: ref.watch(accessTokenHolderProvider),
      // Lectura diferida: evita el ciclo dio → refresher → repositorio → dio.
      refreshSession: () => ref.read(sessionRefresherProvider)(),
      events: ref.watch(sessionEventsProvider),
    ),
  );
  return dio;
});
