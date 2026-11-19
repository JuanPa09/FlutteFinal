import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/env.dart';
import 'network/access_token_holder.dart';
import 'network/dio_client.dart';
import 'storage/secure_session_storage.dart';

/// Dependencias de infraestructura compartidas por todas las features.
/// En los tests se reemplazan con `ProviderScope(overrides: [...])`.

final accessTokenHolderProvider = Provider<AccessTokenHolder>(
  (ref) => AccessTokenHolder(),
);

final secureSessionStorageProvider = Provider<SecureSessionStorage>(
  (ref) => SecureSessionStorage(),
);

/// El `AuthInterceptor` se agrega en la T13.
final dioProvider = Provider<Dio>((ref) => createDio(baseUrl: Env.apiBaseUrl));
