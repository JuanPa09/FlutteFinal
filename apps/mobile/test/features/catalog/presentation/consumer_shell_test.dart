import 'dart:async';

import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/catalog_agent_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/explore_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/favorites_screen.dart';
import 'package:docagents/features/chat/presentation/screens/conversations_screen.dart';
import 'package:docagents/features/orders/presentation/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockAuthRepository auth;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => consumerUser);
  });

  testWidgets(
    'CA-17: barra inferior con Explorar, Conversaciones, Pedidos y Favoritos',
    (tester) async {
      await pumpApp(tester, auth);

      expect(find.byType(ExploreScreen), findsOneWidget);
      final bar = find.byType(NavigationBar);
      expect(
        find.descendant(of: bar, matching: find.text('Explorar')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bar, matching: find.text('Favoritos')),
        findsOneWidget,
      );
      // Spec 006, CA-18
      expect(
        find.descendant(of: bar, matching: find.text('Conversaciones')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: bar, matching: find.text('Conversaciones')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ConversationsScreen), findsOneWidget);
      expect(
        appRouter(tester).routerDelegate.currentConfiguration.uri.path,
        AppRoutes.consumerConversations,
      );

      // Spec 008, CA-13: Pedidos, entre Conversaciones y Favoritos.
      final labels = tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((d) => d.label);
      expect(labels, ['Explorar', 'Conversaciones', 'Pedidos', 'Favoritos']);
      await tester.tap(
        find.descendant(of: bar, matching: find.text('Pedidos')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OrdersScreen), findsOneWidget);
      expect(
        appRouter(tester).routerDelegate.currentConfiguration.uri.path,
        AppRoutes.consumerOrders,
      );

      await tester.tap(
        find.descendant(of: bar, matching: find.text('Favoritos')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FavoritesScreen), findsOneWidget);
      expect(
        appRouter(tester).routerDelegate.currentConfiguration.uri.path,
        AppRoutes.consumerFavorites,
      );

      await tester.tap(
        find.descendant(of: bar, matching: find.text('Explorar')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExploreScreen), findsOneWidget);
    },
  );

  testWidgets('CA-17: "Cuenta" está en las dos pestañas', (tester) async {
    await pumpApp(tester, auth);
    expect(find.byTooltip('Cuenta'), findsOneWidget);

    await tester.tap(find.text('Favoritos').last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cuenta'), findsOneWidget);
  });

  testWidgets('la ficha se abre encima, sin barra inferior', (tester) async {
    await pumpApp(tester, auth);
    unawaited(appRouter(tester).push(AppRoutes.catalogAgent('a1')));
    await tester.pumpAndSettle();

    expect(find.byType(CatalogAgentScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);
  });

  testWidgets('CA-20: un admin no entra al área del consumidor', (
    tester,
  ) async {
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    await pumpApp(tester, auth);
    appRouter(tester).go(AppRoutes.consumerFavorites);
    await tester.pumpAndSettle();
    expect(find.byType(FavoritesScreen), findsNothing);
    // Spec 009: el admin tiene su propia barra (Agentes y Pedidos), no la del consumidor.
    expect(find.byType(AgentsListScreen), findsOneWidget);
    expect(find.text('Explorar'), findsNothing);
  });
}
