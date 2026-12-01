import 'package:docagents/app.dart';
import 'package:docagents/core/router/app_router.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/domain/repositories/agents_repository.dart';
import 'package:docagents/features/auth/data/auth_data_providers.dart';
import 'package:docagents/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'agents_fixtures.dart';

/// Monta la app completa con repositorios simulados. Ningún widget test hace red real:
/// si no se indica [agentsRepository], el admin ve una lista de agentes vacía.
Future<void> pumpApp(
  WidgetTester tester,
  AuthRepository repository, {
  AgentsRepository? agentsRepository,
  List<Override> overrides = const [],
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        agentsRepositoryProvider.overrideWithValue(
          agentsRepository ?? emptyAgentsRepository(),
        ),
        ...overrides,
      ],
      child: const DocAgentsApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

MockAgentsRepository emptyAgentsRepository() {
  final repository = MockAgentsRepository();
  when(repository.listAgents).thenAnswer((_) async => []);
  return repository;
}

ProviderContainer appContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(DocAgentsApp)));

GoRouter appRouter(WidgetTester tester) =>
    appContainer(tester).read(routerProvider);
