import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_analysis.dart';
import 'package:docagents/features/agents/domain/entities/catalog.dart';
import 'package:docagents/features/agents/domain/entities/publication.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:docagents/features/agents/presentation/publication_messages.dart';
import 'package:docagents/features/agents/presentation/screens/agent_form_screen.dart';
import 'package:docagents/features/agents/presentation/screens/catalog_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

const met = PublicationRequirement(key: RequirementKey.description, met: true);

PublicationRequirement missing(RequirementKey key, RequirementReason reason) =>
    PublicationRequirement(key: key, met: false, reason: reason);

const readyToPublish = Publication(
  canPublish: true,
  requirements: [
    PublicationRequirement(key: RequirementKey.description, met: true),
    PublicationRequirement(key: RequirementKey.knowledge, met: true),
    PublicationRequirement(key: RequirementKey.idle, met: true),
  ],
);

final publishedAt = DateTime.utc(2026, 12, 1, 18);

AgentDetail draft({
  Publication publication = readyToPublish,
  List<Source>? sources,
}) =>
    detail(sources: sources ?? [fileSource]).copyWith(publication: publication);

AgentDetail published({
  List<AttentionReason> attention = const [],
  List<Source>? sources,
}) => detail(sources: sources ?? [fileSource]).copyWith(
  status: AgentStatus.published,
  attention: attention,
  publication: readyToPublish.copyWith(
    publishedAt: publishedAt,
    attention: attention,
  ),
);

void main() {
  late MockAuthRepository auth;
  late MockAgentsRepository agents;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    agents = MockAgentsRepository();
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
  });

  void serve(AgentDetail agent) =>
      when(() => agents.getAgent('a1')).thenAnswer((_) async => agent);

  Future<void> openDetail(
    WidgetTester tester,
    AgentDetail agent, {
    Size screenSize = tallScreen,
  }) async {
    serve(agent);
    await pumpApp(
      tester,
      auth,
      agentsRepository: agents,
      screenSize: screenSize,
    );
    unawaited(appRouter(tester).push(AppRoutes.agentDetail('a1')));
    await tester.pumpAndSettle();
  }

  final publishButton = find.widgetWithText(FilledButton, 'Publicar');

  group('Borrador: requisitos (CA-13, CA-14, CA-15)', () {
    testWidgets(
      'muestra cada requisito, el motivo de lo que falta y deshabilita "Publicar"',
      (tester) async {
        await openDetail(
          tester,
          draft(
            publication: Publication(
              canPublish: false,
              requirements: [
                missing(
                  RequirementKey.description,
                  RequirementReason.descriptionMissing,
                ),
                const PublicationRequirement(
                  key: RequirementKey.knowledge,
                  met: true,
                ),
                missing(RequirementKey.idle, RequirementReason.processing),
              ],
            ),
          ),
        );

        expect(
          find.textContaining('Borrador: los consumidores'),
          findsOneWidget,
        );
        expect(find.text('Descripción'), findsOneWidget);
        expect(find.text('Conocimiento listo'), findsOneWidget);
        expect(find.text('Sin procesos en curso'), findsOneWidget);
        expect(
          find.text(
            requirementReasonMessage(RequirementReason.descriptionMissing),
          ),
          findsOneWidget,
        );
        expect(
          find.text(requirementReasonMessage(RequirementReason.processing)),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('Pendiente'), findsNWidgets(2));
        expect(tester.widget<FilledButton>(publishButton).onPressed, isNull);
      },
    );

    testWidgets('"Agregar descripción" abre la edición del agente', (
      tester,
    ) async {
      await openDetail(
        tester,
        draft(
          publication: Publication(
            canPublish: false,
            requirements: [
              missing(
                RequirementKey.description,
                RequirementReason.descriptionMissing,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Agregar descripción'));
      await tester.pumpAndSettle();
      expect(find.byType(AgentFormScreen), findsOneWidget);
    });

    testWidgets('"Elegir moneda" abre la lista y la guarda (003 CA-21)', (
      tester,
    ) async {
      when(() => agents.setCurrency('a1', 'USD')).thenAnswer(
        (_) async => const AgentAnalysis(status: AnalysisStatus.ready),
      );
      await openDetail(
        tester,
        draft(
          publication: Publication(
            canPublish: false,
            requirements: [
              met,
              missing(
                RequirementKey.currency,
                RequirementReason.currencyMissing,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Elegir moneda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dólar estadounidense'));
      await tester.pumpAndSettle();

      verify(() => agents.setCurrency('a1', 'USD')).called(1);
    });

    testWidgets('"Reintentar análisis" vuelve a pedir el análisis', (
      tester,
    ) async {
      when(() => agents.retryAnalysis('a1')).thenAnswer((_) async {});
      await openDetail(
        tester,
        draft(
          publication: Publication(
            canPublish: false,
            requirements: [
              missing(
                RequirementKey.knowledge,
                RequirementReason.analysisFailed,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Reintentar análisis').first);
      await tester.pumpAndSettle();
      verify(() => agents.retryAnalysis('a1')).called(1);
    });

    testWidgets('"Ver fuentes" lleva a la sección de fuentes', (tester) async {
      await openDetail(
        tester,
        draft(
          sources: const [],
          publication: Publication(
            canPublish: false,
            requirements: [
              missing(
                RequirementKey.knowledge,
                RequirementReason.noReadySources,
              ),
            ],
          ),
        ),
        screenSize: const Size(400, 700),
      );
      final sources = find.text('Fuentes (0)');
      expect(tester.getTopLeft(sources).dy, greaterThan(700));

      await tester.tap(find.text('Ver fuentes'));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(sources).dy, inInclusiveRange(0, 700));
    });

    testWidgets(
      'mientras se procesa no ofrece acceso directo (hay que esperar)',
      (tester) async {
        await openDetail(
          tester,
          draft(
            publication: Publication(
              canPublish: false,
              requirements: [
                missing(RequirementKey.idle, RequirementReason.processing),
              ],
            ),
          ),
        );
        final row = find.ancestor(
          of: find.text('Sin procesos en curso'),
          matching: find.byType(Row),
        );
        expect(
          find.descendant(of: row.first, matching: find.byType(TextButton)),
          findsNothing,
        );
      },
    );

    testWidgets('un requisito desconocido se muestra con un texto genérico', (
      tester,
    ) async {
      await openDetail(
        tester,
        draft(
          publication: Publication(
            canPublish: false,
            requirements: [
              missing(RequirementKey.unknown, RequirementReason.unknown),
            ],
          ),
        ),
      );
      expect(find.text('Otro requisito'), findsOneWidget);
      expect(find.text('Revisa este requisito más tarde.'), findsOneWidget);
    });

    testWidgets('CA-15: los avisos no impiden publicar', (tester) async {
      await openDetail(
        tester,
        draft(
          publication: readyToPublish.copyWith(
            failedSources: 2,
            pendingMcpServers: 1,
            catalogReview: 2,
          ),
        ),
      );
      expect(find.text(failedSourcesWarning(2)), findsOneWidget);
      expect(find.text(pendingMcpWarning(1)), findsOneWidget);
      // Spec 011 (P5): el catálogo por revisar avisa, pero no bloquea.
      expect(find.text(catalogReviewWarning(2)), findsOneWidget);
      expect(tester.widget<FilledButton>(publishButton).onPressed, isNotNull);
    });
  });

  group('publicar (CA-16, CA-14)', () {
    testWidgets('pide confirmación, publica y muestra la fecha', (
      tester,
    ) async {
      when(() => agents.publish('a1')).thenAnswer((_) async => published());
      await openDetail(tester, draft());

      await tester.tap(publishButton);
      await tester.pumpAndSettle();
      expect(find.text('¿Publicar "Tienda Natural"?'), findsOneWidget);
      expect(find.text(publishMessage('Tienda Natural')), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Publicar').last);
      await tester.pumpAndSettle();

      verify(() => agents.publish('a1')).called(1);
      expect(find.text('Agente publicado'), findsOneWidget);
      expect(find.textContaining('Publicado el 01/12/2026'), findsOneWidget);
      expect(find.text('Publicado'), findsOneWidget); // etiqueta de estado
      expect(
        find.widgetWithText(OutlinedButton, 'Despublicar'),
        findsOneWidget,
      );
    });

    testWidgets('cancelar no publica', (tester) async {
      await openDetail(tester, draft());
      await tester.tap(publishButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      verifyNever(() => agents.publish(any()));
    });

    testWidgets(
      'CA-14: si el servidor la rechaza, muestra el motivo y los requisitos reales',
      (tester) async {
        when(() => agents.publish('a1')).thenAnswer((_) async {
          serve(
            draft(
              publication: Publication(
                canPublish: false,
                requirements: [
                  missing(RequirementKey.idle, RequirementReason.processing),
                ],
              ),
            ),
          );
          throw const Failure.rejected(code: 'AGENT_NOT_PUBLISHABLE');
        });
        await openDetail(tester, draft());

        await tester.tap(publishButton);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Publicar').last);
        await tester.pumpAndSettle();

        expect(
          find.text('Todavía faltan requisitos para publicar'),
          findsOneWidget,
        );
        expect(
          find.text(requirementReasonMessage(RequirementReason.processing)),
          findsOneWidget,
        );
        expect(tester.widget<FilledButton>(publishButton).onPressed, isNull);
      },
    );
  });

  group('Publicado (CA-17, CA-19)', () {
    testWidgets('despublicar pide confirmación con las consecuencias', (
      tester,
    ) async {
      when(() => agents.unpublish('a1')).thenAnswer((_) async => draft());
      await openDetail(tester, published());

      await tester.tap(find.widgetWithText(OutlinedButton, 'Despublicar'));
      await tester.pumpAndSettle();
      expect(find.text('¿Despublicar "Tienda Natural"?'), findsOneWidget);
      expect(find.text(unpublishMessage('Tienda Natural')), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Despublicar'));
      await tester.pumpAndSettle();

      verify(() => agents.unpublish('a1')).called(1);
      expect(find.text('Agente despublicado'), findsOneWidget);
      expect(publishButton, findsOneWidget);
    });

    testWidgets('sano: no muestra "Necesita atención"', (tester) async {
      await openDetail(tester, published());
      expect(find.text('Necesita atención'), findsNothing);
    });

    testWidgets(
      'CA-19: "Necesita atención" con cada motivo y su acceso directo',
      (tester) async {
        await openDetail(
          tester,
          published(
            attention: const [
              AttentionReason.analysisFailed,
              AttentionReason.noReadySources,
              AttentionReason.currencyMissing,
            ],
          ),
        );

        expect(find.text('Necesita atención'), findsOneWidget);
        for (final reason in AttentionReason.values.take(3)) {
          expect(find.text(attentionMessage(reason)), findsOneWidget);
        }
        expect(find.text('Reintentar análisis'), findsOneWidget);
        expect(find.text('Ver fuentes'), findsOneWidget);
        expect(find.text('Elegir moneda'), findsOneWidget);
      },
    );

    testWidgets('spec 011 (RN-11.7): motivos del catálogo con "Ver catálogo"', (
      tester,
    ) async {
      when(
        () => agents.getCatalog('a1'),
      ).thenAnswer((_) async => const Catalog(currency: 'GTQ'));
      await openDetail(
        tester,
        published(
          attention: const [
            AttentionReason.catalogReview,
            AttentionReason.noProductsOffered,
          ],
        ),
      );
      expect(
        find.text(attentionMessage(AttentionReason.catalogReview)),
        findsOneWidget,
      );
      expect(
        find.text(attentionMessage(AttentionReason.noProductsOffered)),
        findsOneWidget,
      );
      expect(find.text('Ver catálogo'), findsNWidgets(2));
      await tester.tap(find.text('Ver catálogo').first);
      await tester.pumpAndSettle();
      expect(find.byType(CatalogScreen), findsOneWidget);
    });
  });

  group('bloqueos de un Publicado (CA-18, CA-20)', () {
    testWidgets(
      'CA-18: no se puede eliminar; no pregunta ni llama al servidor',
      (tester) async {
        await openDetail(tester, published());

        await tester.tap(find.byTooltip('Más opciones'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Eliminar agente'));
        await tester.pumpAndSettle();

        expect(
          find.text('Despublica el agente antes de eliminarlo'),
          findsOneWidget,
        );
        expect(find.text('¿Eliminar "Tienda Natural"?'), findsNothing);
        verifyNever(() => agents.deleteAgent(any()));
      },
    );

    testWidgets('CA-20: la última fuente Lista no se puede quitar', (
      tester,
    ) async {
      await openDetail(tester, published());

      await tester.tap(find.byTooltip('Quitar fuente'));
      await tester.pumpAndSettle();

      expect(
        find.text('Despublica el agente para quitar su última fuente'),
        findsOneWidget,
      );
      expect(find.text('¿Quitar esta fuente?'), findsNothing);
      verifyNever(() => agents.deleteSource(any(), any()));
    });

    testWidgets('CA-20: con otra fuente Lista sí se puede quitar', (
      tester,
    ) async {
      await openDetail(tester, published(sources: [fileSource, urlSource]));
      await tester.tap(find.byTooltip('Quitar fuente').first);
      await tester.pumpAndSettle();
      expect(find.text('¿Quitar esta fuente?'), findsOneWidget);
    });

    testWidgets(
      'CA-20: si el servidor lo impide (otro dispositivo), muestra el motivo',
      (tester) async {
        when(
          () => agents.deleteSource('a1', 's1'),
        ).thenThrow(const Failure.rejected(code: 'LAST_READY_SOURCE'));
        await openDetail(tester, published(sources: [fileSource, urlSource]));

        await tester.tap(find.byTooltip('Quitar fuente').last);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Quitar'));
        await tester.pumpAndSettle();

        expect(
          find.text('Despublica el agente para quitar su última fuente'),
          findsOneWidget,
        );
      },
    );
  });

  group('"Mis agentes" (CA-10, CA-19)', () {
    testWidgets('muestra la imagen (iniciales) y "Necesita atención"', (
      tester,
    ) async {
      when(() => agents.listAgents()).thenAnswer(
        (_) async => [
          summary(id: 'a1', name: 'Tienda Natural'),
          summary(
            id: 'a2',
            name: 'Soporte SaaS',
            status: AgentStatus.published,
          ).copyWith(attention: const [AttentionReason.noReadySources]),
        ],
      );
      await pumpApp(tester, auth, agentsRepository: agents);

      expect(find.text('TN'), findsOneWidget);
      expect(find.text('SS'), findsOneWidget);
      expect(find.text('Necesita atención'), findsOneWidget);
    });
  });

  testWidgets('no desborda en un teléfono angosto', (tester) async {
    await openDetail(
      tester,
      published(
        attention: const [
          AttentionReason.analysisFailed,
          AttentionReason.noReadySources,
        ],
      ),
      screenSize: const Size(320, 2400),
    );
    expect(tester.takeException(), isNull);
  });
}
