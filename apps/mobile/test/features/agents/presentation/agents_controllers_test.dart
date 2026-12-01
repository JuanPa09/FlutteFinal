import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/presentation/controllers/agent_detail_controller.dart';
import 'package:docagents/features/agents/presentation/controllers/agents_list_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';

void main() {
  late MockAgentsRepository repository;

  setUp(() => repository = MockAgentsRepository());

  ProviderContainer container() => ProviderContainer.test(
    overrides: [agentsRepositoryProvider.overrideWithValue(repository)],
  );

  group('AgentsListController (CA-1, CA-2)', () {
    test('carga los agentes en el orden del servidor', () async {
      when(() => repository.listAgents()).thenAnswer(
        (_) async => [summary(id: 'a2', name: 'Soporte'), summary()],
      );
      final c = container();
      final agents = await c.read(agentsListProvider.future);
      expect(agents.map((a) => a.name), ['Soporte', 'Tienda Natural']);
    });

    test('un error queda en el estado sin reintentos automáticos', () async {
      when(() => repository.listAgents()).thenThrow(const Failure.network());
      final c = container();
      c.listen(agentsListProvider, (_, _) {});

      await expectLater(
        c.read(agentsListProvider.future),
        throwsA(const Failure.network()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));

      verify(() => repository.listAgents()).called(1);
      expect(c.read(agentsListProvider).error, const Failure.network());
    });

    test('refresh vuelve a pedir la lista', () async {
      when(() => repository.listAgents()).thenAnswer((_) async => [summary()]);
      final c = container();
      c.listen(agentsListProvider, (_, _) {});
      await c.read(agentsListProvider.future);

      await c.read(agentsListProvider.notifier).refresh();

      verify(() => repository.listAgents()).called(2);
    });
  });

  group('AgentDetailController (CA-19)', () {
    setUp(() {
      when(
        () => repository.getAgent('a1'),
      ).thenAnswer((_) async => detail(sources: [fileSource]));
      when(() => repository.listAgents()).thenAnswer((_) async => [summary()]);
    });

    Future<ProviderContainer> loaded() async {
      final c = container();
      c.listen(agentDetailProvider('a1'), (_, _) {});
      c.listen(agentsListProvider, (_, _) {});
      await c.read(agentDetailProvider('a1').future);
      await c.read(agentsListProvider.future);
      return c;
    }

    test('carga el agente con sus fuentes', () async {
      final c = await loaded();
      expect(c.read(agentDetailProvider('a1')).value!.sources, [fileSource]);
    });

    test(
      'CA-22: un agente ajeno o inexistente queda en error NotFound, sin reintentos',
      () async {
        when(
          () => repository.getAgent('ajeno'),
        ).thenThrow(const Failure.notFound());
        final c = container();
        c.listen(agentDetailProvider('ajeno'), (_, _) {});
        await expectLater(
          c.read(agentDetailProvider('ajeno').future),
          throwsA(const Failure.notFound()),
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));
        verify(() => repository.getAgent('ajeno')).called(1);
      },
    );

    test(
      'agregar una URL la pone primero y refresca la lista (CA-2)',
      () async {
        when(
          () => repository.addUrl('a1', any()),
        ).thenAnswer((_) async => urlSource);
        final c = await loaded();

        await c
            .read(agentDetailProvider('a1').notifier)
            .addUrl('https://docs.ejemplo.com/guia');
        await c.read(agentsListProvider.future);

        expect(c.read(agentDetailProvider('a1')).value!.sources, [
          urlSource,
          fileSource,
        ]);
        verify(() => repository.listAgents()).called(2);
      },
    );

    test('un error al agregar se propaga y no cambia las fuentes', () async {
      when(
        () => repository.addUrl('a1', any()),
      ).thenThrow(const Failure.rejected(code: 'URL_ALREADY_ADDED'));
      final c = await loaded();

      await expectLater(
        c.read(agentDetailProvider('a1').notifier).addUrl('https://x.com'),
        throwsA(isA<RejectedFailure>()),
      );
      expect(c.read(agentDetailProvider('a1')).value!.sources, [fileSource]);
    });

    test('CA-20: quitar una fuente la saca del detalle', () async {
      when(() => repository.deleteSource('a1', 's2')).thenAnswer((_) async {});
      final c = await loaded();
      when(() => repository.getAgent('a1')).thenAnswer((_) async => detail());

      await c.read(agentDetailProvider('a1').notifier).deleteSource('s2');

      expect(c.read(agentDetailProvider('a1')).value!.sources, isEmpty);
      // Spec 004: vuelve a pedir el detalle (requisitos y análisis nuevos).
      verify(() => repository.getAgent('a1')).called(2);
    });

    test(
      'spec 004: si la recarga falla, la fuente igual sale del detalle',
      () async {
        when(
          () => repository.deleteSource('a1', 's2'),
        ).thenAnswer((_) async {});
        final c = await loaded();
        when(
          () => repository.getAgent('a1'),
        ).thenThrow(const Failure.network());

        await c.read(agentDetailProvider('a1').notifier).deleteSource('s2');

        expect(c.read(agentDetailProvider('a1')).value!.sources, isEmpty);
      },
    );

    test('CA-9: eliminar el agente invalida la lista', () async {
      when(() => repository.deleteAgent('a1')).thenAnswer((_) async {});
      final c = await loaded();

      await c.read(agentDetailProvider('a1').notifier).deleteAgent();
      await c.read(agentsListProvider.future);

      verify(() => repository.deleteAgent('a1')).called(1);
      verify(() => repository.listAgents()).called(2);
    });
  });
}
