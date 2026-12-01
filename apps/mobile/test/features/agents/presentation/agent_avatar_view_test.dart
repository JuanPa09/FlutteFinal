import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/presentation/widgets/agent_avatar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';

final pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  late MockAgentsRepository repository;

  setUp(() => repository = MockAgentsRepository());

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    ProviderScope(
      overrides: [agentsRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        home: Scaffold(body: Center(child: child)),
      ),
    ),
  );

  testWidgets('sin versión muestra las iniciales y no descarga nada', (
    tester,
  ) async {
    await pump(
      tester,
      const AgentAvatarView(
        agentId: 'a1',
        name: 'Tienda Natural',
        avatarVersion: null,
      ),
    );
    expect(find.text('TN'), findsOneWidget);
    verifyNever(() => repository.getAvatar(any()));
  });

  testWidgets('mientras descarga muestra las iniciales; luego la imagen', (
    tester,
  ) async {
    final completer = Completer<Uint8List>();
    when(() => repository.getAvatar('a1')).thenAnswer((_) => completer.future);

    await pump(
      tester,
      const AgentAvatarView(
        agentId: 'a1',
        name: 'Tienda Natural',
        avatarVersion: 'v1',
      ),
    );
    expect(find.text('TN'), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    completer.complete(pngBytes);
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('si la descarga falla quedan las iniciales (sin reintentos)', (
    tester,
  ) async {
    when(
      () => repository.getAvatar('a1'),
    ).thenAnswer((_) async => throw const Failure.notFound());

    await pump(
      tester,
      const AgentAvatarView(agentId: 'a1', name: 'Tienda', avatarVersion: 'v1'),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('T'), findsOneWidget);
    verify(() => repository.getAvatar('a1')).called(1);
  });

  testWidgets(
    'la misma versión se descarga una sola vez aunque aparezca en dos lugares',
    (tester) async {
      when(() => repository.getAvatar('a1')).thenAnswer((_) async => pngBytes);

      await pump(
        tester,
        const Column(
          children: [
            AgentAvatarView(agentId: 'a1', name: 'Tienda', avatarVersion: 'v1'),
            AgentAvatarView(
              agentId: 'a1',
              name: 'Tienda',
              avatarVersion: 'v1',
              size: 96,
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsNWidgets(2));
      verify(() => repository.getAvatar('a1')).called(1);
    },
  );

  testWidgets(
    'una versión nueva se vuelve a descargar; una ya vista sale de la caché',
    (tester) async {
      when(() => repository.getAvatar('a1')).thenAnswer((_) async => pngBytes);
      Future<void> show(String version) async {
        await pump(
          tester,
          AgentAvatarView(
            agentId: 'a1',
            name: 'Tienda',
            avatarVersion: version,
          ),
        );
        await tester.pump();
      }

      await show('v1');
      await show('v2');
      await show('v1');

      verify(() => repository.getAvatar('a1')).called(2);
      expect(find.byType(Image), findsOneWidget);
    },
  );
}
