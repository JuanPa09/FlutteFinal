import 'package:dio/dio.dart';
import 'package:docagents/composition_root.dart';
import 'package:docagents/core/network/auth_interceptor.dart';
import 'package:docagents/core/providers.dart';
import 'package:docagents/features/auth/data/auth_data_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('el grafo de dependencias se construye sin ciclos', () {
    final container = ProviderContainer(overrides: appProviderOverrides);
    addTearDown(container.dispose);

    final dio = container.read(dioProvider);
    expect(dio.interceptors.whereType<AuthInterceptor>(), hasLength(1));
    expect(container.read(authRepositoryProvider), isNotNull);
  });

  test('el refresher conectado usa el repositorio de auth', () async {
    final container = ProviderContainer(overrides: appProviderOverrides);
    addTearDown(container.dispose);

    // Sin sesión guardada, el repositorio responde SessionExpired sin tocar la red.
    await expectLater(
      container.read(sessionRefresherProvider)(),
      throwsA(isA<Exception>()),
    );
  });

  test('sin composition root, el refresher falla de forma explícita', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(() => container.read(dioProvider), returnsNormally);
    expect(() => container.read(sessionRefresherProvider), throwsA(anything));
    expect(container.read(dioProvider), isA<Dio>());
  });
}
