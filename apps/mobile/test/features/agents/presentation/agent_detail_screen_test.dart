import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/domain/entities/agent_analysis.dart';
import 'package:docagents/features/agents/presentation/agent_messages.dart';
import 'package:docagents/features/agents/presentation/screens/agent_detail_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_form_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/orders/presentation/screens/business_orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

final _urlField = find.widgetWithText(TextFormField, 'URL de la página');

void main() {
  late MockAuthRepository auth;
  late MockAgentsRepository agents;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    agents = MockAgentsRepository();
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
    when(
      () => agents.getAgent('a1'),
    ).thenAnswer((_) async => detail(sources: [fileSource, urlSource]));
  });

  Future<void> openDetail(WidgetTester tester, {String id = 'a1'}) async {
    await pumpApp(
      tester,
      auth,
      agentsRepository: agents,
      screenSize: tallScreen,
    );
    unawaited(appRouter(tester).push(AppRoutes.agentDetail(id)));
    await tester.pumpAndSettle();
  }

  group('fuentes (CA-19)', () {
    testWidgets('muestra tipo, nombre, tamaño y estado de cada fuente', (
      tester,
    ) async {
      await openDetail(tester);

      expect(find.text('Tienda Natural'), findsOneWidget);
      expect(find.text('Catálogo 2026'), findsOneWidget);
      expect(find.text('Fuentes (2)'), findsOneWidget);
      expect(find.text('catalogo.pdf'), findsOneWidget);
      expect(find.textContaining('2,0 KB'), findsOneWidget);
      expect(find.text('https://docs.ejemplo.com/guia'), findsOneWidget);
      expect(find.textContaining('Página web'), findsOneWidget);
      // Desde la spec 003 las fuentes procesadas aparecen como Listas.
      expect(find.text('Lista'), findsNWidgets(2));
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
      expect(find.byIcon(Icons.link), findsOneWidget);
    });

    testWidgets('sin fuentes invita a agregarlas', (tester) async {
      when(() => agents.getAgent('a1')).thenAnswer((_) async => detail());
      await openDetail(tester);
      expect(
        find.text(
          'Agrega archivos o URLs para que tu agente aprenda de ellos.',
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets(
    'CA-22: un agente ajeno o inexistente se muestra como inexistente',
    (tester) async {
      when(() => agents.getAgent('ajeno')).thenThrow(const Failure.notFound());
      await openDetail(tester, id: 'ajeno');

      expect(find.text('Este agente no existe'), findsOneWidget);
      await tester.tap(find.text('Volver a mis agentes'));
      await tester.pumpAndSettle();
      expect(find.byType(AgentsListScreen), findsOneWidget);
    },
  );

  testWidgets('el botón de editar abre el formulario', (tester) async {
    await openDetail(tester);
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    expect(find.byType(AgentFormScreen), findsOneWidget);
  });

  group('agregar URL', () {
    Future<void> openDialog(WidgetTester tester) async {
      await openDetail(tester);
      await tester.tap(find.text('Agregar URL'));
      await tester.pumpAndSettle();
    }

    Future<void> submitUrl(WidgetTester tester, String url) async {
      await tester.enterText(_urlField, url);
      await tester.tap(find.widgetWithText(FilledButton, 'Agregar'));
      await tester.pumpAndSettle();
    }

    testWidgets('agrega la URL, cierra el diálogo y la muestra primero', (
      tester,
    ) async {
      when(() => agents.addUrl('a1', any())).thenAnswer(
        (_) async =>
            urlSource.copyWith(id: 's9', url: 'https://nueva.ejemplo.com/docs'),
      );
      await openDialog(tester);

      await submitUrl(tester, '  https://nueva.ejemplo.com/docs ');

      verify(
        () => agents.addUrl('a1', 'https://nueva.ejemplo.com/docs'),
      ).called(1);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('URL agregada'), findsOneWidget);
      expect(find.text('Fuentes (3)'), findsOneWidget);
      final newTop = tester
          .getTopLeft(find.text('https://nueva.ejemplo.com/docs'))
          .dy;
      final oldTop = tester.getTopLeft(find.text('catalogo.pdf')).dy;
      expect(newTop, lessThan(oldTop));
    });

    testWidgets('CA-16: valida el formato sin llamar al servidor', (
      tester,
    ) async {
      await openDialog(tester);
      await submitUrl(tester, 'docs.ejemplo.com');

      expect(find.text('Ingresa una URL válida (https://…)'), findsOneWidget);
      verifyNever(() => agents.addUrl(any(), any()));
    });

    testWidgets('CA-17: rechaza direcciones locales sin llamar al servidor', (
      tester,
    ) async {
      await openDialog(tester);
      await submitUrl(tester, 'http://192.168.0.10/admin');

      expect(find.text('Esta dirección no está permitida'), findsOneWidget);
      verifyNever(() => agents.addUrl(any(), any()));
    });

    testWidgets(
      'CA-17: también muestra el rechazo del servidor (DNS privado)',
      (tester) async {
        when(
          () => agents.addUrl('a1', any()),
        ).thenThrow(const Failure.rejected(code: 'URL_NOT_ALLOWED'));
        await openDialog(tester);
        await submitUrl(tester, 'https://trampa.ejemplo.com');

        expect(find.text('Esta dirección no está permitida'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
      },
    );

    testWidgets('CA-18: URL repetida se indica en el campo', (tester) async {
      when(
        () => agents.addUrl('a1', any()),
      ).thenThrow(const Failure.rejected(code: 'URL_ALREADY_ADDED'));
      await openDialog(tester);
      await submitUrl(tester, 'https://docs.ejemplo.com/guia');

      expect(find.text('Esta URL ya está agregada'), findsOneWidget);
    });

    testWidgets('CA-21: límite de fuentes alcanzado', (tester) async {
      when(() => agents.addUrl('a1', any())).thenThrow(
        const Failure.rejected(
          code: 'SOURCE_LIMIT_REACHED',
          details: {'max': 20},
        ),
      );
      await openDialog(tester);
      await submitUrl(tester, 'https://otra.ejemplo.com');

      expect(
        find.text('Este agente alcanzó el máximo de 20 fuentes'),
        findsOneWidget,
      );
    });

    testWidgets('CA-23: sin conexión conserva la URL escrita', (tester) async {
      when(() => agents.addUrl('a1', any())).thenThrow(const Failure.network());
      await openDialog(tester);
      await submitUrl(tester, 'https://docs.ejemplo.com/nueva');

      expect(
        find.text(
          'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo',
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<TextFormField>(_urlField).controller!.text,
        'https://docs.ejemplo.com/nueva',
      );
    });
  });

  group('quitar fuente (CA-20)', () {
    testWidgets('pide confirmación y la quita', (tester) async {
      when(() => agents.deleteSource('a1', 's2')).thenAnswer((_) async {
        // Spec 004: después de quitarla la app vuelve a pedir el detalle.
        when(
          () => agents.getAgent('a1'),
        ).thenAnswer((_) async => detail(sources: [urlSource]));
      });
      await openDetail(tester);

      await tester.tap(find.byTooltip('Quitar fuente').first);
      await tester.pumpAndSettle();
      expect(find.text('¿Quitar esta fuente?'), findsOneWidget);
      expect(
        find.textContaining('se eliminará de forma permanente'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Quitar'));
      await tester.pumpAndSettle();

      verify(() => agents.deleteSource('a1', 's2')).called(1);
      expect(find.text('catalogo.pdf'), findsNothing);
      expect(find.text('Fuentes (1)'), findsOneWidget);
    });

    testWidgets('cancelar no la quita', (tester) async {
      await openDetail(tester);
      await tester.tap(find.byTooltip('Quitar fuente').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      verifyNever(() => agents.deleteSource(any(), any()));
      expect(find.text('catalogo.pdf'), findsOneWidget);
    });
  });

  group('eliminar agente (CA-9)', () {
    Future<void> openDelete(WidgetTester tester) async {
      await openDetail(tester);
      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar agente'));
      await tester.pumpAndSettle();
    }

    testWidgets('advierte que no se puede deshacer y vuelve a la lista', (
      tester,
    ) async {
      when(() => agents.deleteAgent('a1')).thenAnswer((_) async {});
      await openDelete(tester);

      expect(find.text('¿Eliminar "Tienda Natural"?'), findsOneWidget);
      expect(find.textContaining('no se puede deshacer'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      verify(() => agents.deleteAgent('a1')).called(1);
      expect(find.byType(AgentsListScreen), findsOneWidget);
      verify(() => agents.listAgents()).called(2);
    });

    testWidgets('cancelar no elimina', (tester) async {
      await openDelete(tester);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      verifyNever(() => agents.deleteAgent(any()));
      expect(find.byType(AgentDetailScreen), findsOneWidget);
    });

    testWidgets('RN-2.9: un agente publicado no se elimina y se explica', (
      tester,
    ) async {
      when(
        () => agents.deleteAgent('a1'),
      ).thenThrow(const Failure.rejected(code: 'AGENT_PUBLISHED'));
      await openDelete(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Despublica el agente antes de eliminarlo'),
        findsOneWidget,
      );
      expect(find.byType(AgentDetailScreen), findsOneWidget);
    });
  });

  group('pedidos (spec 009)', () {
    testWidgets('CA-2: un agente de Ventas abre sus pedidos ya filtrados', (
      tester,
    ) async {
      when(() => agents.getAgent('a1')).thenAnswer(
        (_) async => detail().copyWith(
          effectiveType: AgentType.sales,
          undeliveredOrders: 2,
        ),
      );
      await openDetail(tester);
      expect(find.text('2 pedidos sin entregar'), findsOneWidget);
      await tester.tap(find.text(agentOrdersTileTitle));
      await tester.pumpAndSettle();
      expect(find.byType(BusinessOrdersScreen), findsOneWidget);
      expect(find.text('Pedidos de Tienda Natural'), findsOneWidget);
    });

    testWidgets('un Informativo sin pedidos no muestra la entrada', (
      tester,
    ) async {
      await openDetail(tester);
      expect(find.text(agentOrdersTileTitle), findsNothing);
    });

    testWidgets('CA-14: al eliminar avisa de los pedidos sin entregar', (
      tester,
    ) async {
      when(
        () => agents.getAgent('a1'),
      ).thenAnswer((_) async => detail().copyWith(undeliveredOrders: 3));
      await openDetail(tester);
      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar agente'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'Tiene 3 pedidos sin entregar; seguirán en Pedidos.',
        ),
        findsOneWidget,
      );
    });
  });
}
