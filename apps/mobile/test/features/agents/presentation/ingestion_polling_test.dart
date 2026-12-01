import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_analysis.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:docagents/features/agents/presentation/controllers/agent_detail_controller.dart';
import 'package:docagents/features/agents/presentation/controllers/agents_list_controller.dart';
import 'package:docagents/features/agents/presentation/providers/agents_usecase_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';

const _interval = Duration(milliseconds: 20);
Future<void> _waitCycles(int n) =>
    Future<void>.delayed(_interval * n + const Duration(milliseconds: 10));

AgentDetail withSource(SourceStatus status, {String? failureCode}) => detail(
  sources: [fileSource.copyWith(status: status, failureCode: failureCode)],
);

void main() {
  late MockAgentsRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = MockAgentsRepository();
    when(() => repository.listAgents()).thenAnswer((_) async => [summary()]);
    container = ProviderContainer.test(
      overrides: [
        agentsRepositoryProvider.overrideWithValue(repository),
        agentDetailPollIntervalProvider.overrideWithValue(_interval),
        agentsListPollIntervalProvider.overrideWithValue(_interval),
      ],
    );
  });

  group('detalle (CA-2)', () {
    test(
      'consulta mientras hay una fuente en proceso y se detiene al terminar',
      () async {
        final responses = [
          withSource(SourceStatus.pending),
          withSource(SourceStatus.processing),
          withSource(SourceStatus.ready),
        ];
        when(
          () => repository.getAgent('a1'),
        ).thenAnswer((_) async => responses.removeAt(0));
        container.listen(agentDetailProvider('a1'), (_, _) {});
        await container.read(agentDetailProvider('a1').future);

        await _waitCycles(5);

        expect(
          container
              .read(agentDetailProvider('a1'))
              .value!
              .sources
              .single
              .status,
          SourceStatus.ready,
        );
        verify(
          () => repository.getAgent('a1'),
        ).called(3); // no sigue consultando
      },
    );

    test('también consulta mientras el análisis está en curso', () async {
      final running = detail().copyWith(
        analysis: const AgentAnalysis(status: AnalysisStatus.running),
      );
      final responses = [running, detail()];
      when(
        () => repository.getAgent('a1'),
      ).thenAnswer((_) async => responses.removeAt(0));
      container.listen(agentDetailProvider('a1'), (_, _) {});
      await container.read(agentDetailProvider('a1').future);

      await _waitCycles(4);

      verify(() => repository.getAgent('a1')).called(2);
    });

    test('no consulta si no hay nada en curso', () async {
      when(
        () => repository.getAgent('a1'),
      ).thenAnswer((_) async => withSource(SourceStatus.ready));
      container.listen(agentDetailProvider('a1'), (_, _) {});
      await container.read(agentDetailProvider('a1').future);

      await _waitCycles(4);

      verify(() => repository.getAgent('a1')).called(1);
    });

    test(
      'un error de red en una consulta no borra lo que se ve y se reintenta',
      () async {
        var calls = 0;
        when(() => repository.getAgent('a1')).thenAnswer((_) async {
          calls++;
          if (calls == 2) throw const Failure.network();
          return withSource(
            calls >= 3 ? SourceStatus.ready : SourceStatus.pending,
          );
        });
        container.listen(agentDetailProvider('a1'), (_, _) {});
        await container.read(agentDetailProvider('a1').future);

        await _waitCycles(5);

        final state = container.read(agentDetailProvider('a1'));
        expect(state.hasError, isFalse);
        expect(state.value!.sources.single.status, SourceStatus.ready);
      },
    );

    test('al salir de la pantalla se detiene la consulta', () async {
      when(
        () => repository.getAgent('a1'),
      ).thenAnswer((_) async => withSource(SourceStatus.pending));
      final subscription = container.listen(
        agentDetailProvider('a1'),
        (_, _) {},
      );
      await container.read(agentDetailProvider('a1').future);

      subscription.close();
      await _waitCycles(1); // autoDispose
      clearInteractions(repository);
      await _waitCycles(4);

      verifyNever(() => repository.getAgent('a1'));
    });

    test(
      'CA-7: reintentar deja la fuente Pendiente y reanuda la consulta',
      () async {
        final responses = [
          withSource(SourceStatus.failed, failureCode: 'NOT_FOUND'),
          withSource(SourceStatus.ready),
        ];
        when(
          () => repository.getAgent('a1'),
        ).thenAnswer((_) async => responses.removeAt(0));
        when(() => repository.retrySource('a1', 's2')).thenAnswer((_) async {});
        container.listen(agentDetailProvider('a1'), (_, _) {});
        await container.read(agentDetailProvider('a1').future);

        await container
            .read(agentDetailProvider('a1').notifier)
            .retrySource('s2');
        final retried = container
            .read(agentDetailProvider('a1'))
            .value!
            .sources
            .single;
        expect(retried.status, SourceStatus.pending);
        expect(retried.failureCode, isNull);

        await _waitCycles(3);
        expect(
          container
              .read(agentDetailProvider('a1'))
              .value!
              .sources
              .single
              .status,
          SourceStatus.ready,
        );
      },
    );

    test('una fuente recién agregada (Pendiente) activa la consulta', () async {
      final responses = [detail(), withSource(SourceStatus.ready)];
      when(
        () => repository.getAgent('a1'),
      ).thenAnswer((_) async => responses.removeAt(0));
      container.listen(agentDetailProvider('a1'), (_, _) {});
      await container.read(agentDetailProvider('a1').future);

      container
          .read(agentDetailProvider('a1').notifier)
          .sourceAdded(fileSource.copyWith(status: SourceStatus.pending));
      await _waitCycles(3);

      verify(() => repository.getAgent('a1')).called(2);
    });
  });

  group('lista', () {
    test('consulta mientras algún agente procesa', () async {
      final responses = [
        [summary().copyWith(processing: true)],
        [summary().copyWith(processing: true)],
        [summary().copyWith(effectiveType: AgentType.sales)],
      ];
      when(
        () => repository.listAgents(),
      ).thenAnswer((_) async => responses.removeAt(0));
      container.listen(agentsListProvider, (_, _) {});
      await container.read(agentsListProvider.future);

      await _waitCycles(5);

      expect(
        container.read(agentsListProvider).value!.single.effectiveType,
        AgentType.sales,
      );
      verify(() => repository.listAgents()).called(3);
    });
  });
}
