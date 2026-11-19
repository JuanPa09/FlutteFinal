import 'package:docagents/app.dart';
import 'package:docagents/core/router/app_router.dart';
import 'package:docagents/features/auth/data/auth_data_providers.dart';
import 'package:docagents/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Monta la app completa con un repositorio de auth simulado.
Future<void> pumpApp(
  WidgetTester tester,
  AuthRepository repository, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: const DocAgentsApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

ProviderContainer appContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(DocAgentsApp)));

GoRouter appRouter(WidgetTester tester) =>
    appContainer(tester).read(routerProvider);
