import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/domain/entities/agent_config.dart';
import 'package:docagents/features/agents/domain/entities/picked_image.dart';
import 'package:docagents/features/agents/domain/repositories/image_picker_service.dart';
import 'package:docagents/features/agents/presentation/widgets/agent_avatar_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

final pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class FakeImagePicker implements ImagePickerService {
  Future<PickedImage?> Function() next = () async => null;
  int calls = 0;

  @override
  Future<PickedImage?> pickSquareImage() {
    calls++;
    return next();
  }
}

void main() {
  late MockAuthRepository auth;
  late MockAgentsRepository agents;
  late FakeImagePicker picker;

  setUpAll(registerAgentsFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    agents = MockAgentsRepository();
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
    when(() => agents.getAgent('a1')).thenAnswer((_) async => detail());
    when(() => agents.getAvatar('a1')).thenAnswer((_) async => pngBytes);
    picker = FakeImagePicker();
  });

  Future<void> openDetail(WidgetTester tester) async {
    await pumpApp(
      tester,
      auth,
      agentsRepository: agents,
      overrides: [imagePickerServiceProvider.overrideWithValue(picker)],
    );
    unawaited(appRouter(tester).push(AppRoutes.agentDetail('a1')));
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byType(AgentAvatarEditor));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String option) async {
    await openMenu(tester);
    await tester.tap(find.text(option));
    await tester.pumpAndSettle();
  }

  void uploadAnswers(Future<String> Function() answer) {
    when(
      () => agents.uploadAvatar('a1', any(), fileName: any(named: 'fileName')),
    ).thenAnswer((_) => answer());
  }

  final initials = find.text('TN'); // Tienda Natural

  testWidgets(
    'CA-10: sin imagen muestra las iniciales y solo ofrece cambiarla',
    (tester) async {
      await openDetail(tester);
      expect(initials, findsOneWidget);

      await openMenu(tester);
      expect(find.text('Cambiar imagen'), findsOneWidget);
      expect(find.text('JPG, PNG o WebP de hasta 5 MB'), findsOneWidget);
      expect(find.text('Quitar imagen'), findsNothing);
    },
  );

  testWidgets('CA-8: sube la foto recortada y muestra la imagen nueva', (
    tester,
  ) async {
    final bytes = Uint8List.fromList([0xff, 0xd8, 0xff, 1, 2, 3]);
    picker.next = () async =>
        PickedImage(bytes: bytes, fileName: 'imagen-agente.jpg');
    uploadAnswers(() async => 'v1');
    await openDetail(tester);

    await choose(tester, 'Cambiar imagen');

    verify(
      () => agents.uploadAvatar('a1', bytes, fileName: 'imagen-agente.jpg'),
    ).called(1);
    expect(find.text('Imagen actualizada'), findsOneWidget);
    verify(() => agents.getAvatar('a1')).called(1);
    expect(initials, findsNothing);
  });

  testWidgets('mientras sube muestra un indicador y no permite otra acción', (
    tester,
  ) async {
    final upload = Completer<String>();
    picker.next = () async =>
        PickedImage(bytes: Uint8List(10), fileName: 'imagen-agente.jpg');
    uploadAnswers(() => upload.future);
    await openDetail(tester);

    await openMenu(tester);
    await tester.tap(find.text('Cambiar imagen'));
    // Termina de cerrarse el menú (la subida sigue pendiente).
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(AgentAvatarEditor));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Cambiar imagen'), findsNothing); // no abre el menú

    upload.complete('v1');
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('si cancela al elegir o recortar no sube nada', (tester) async {
    await openDetail(tester);
    await choose(tester, 'Cambiar imagen');

    expect(picker.calls, 1);
    verifyNever(
      () => agents.uploadAvatar(any(), any(), fileName: any(named: 'fileName')),
    );
    expect(initials, findsOneWidget);
  });

  testWidgets('CA-9: más de 5 MB se rechaza sin subir', (tester) async {
    picker.next = () async => PickedImage(
      bytes: Uint8List(AgentConfigLimits.maxAvatarBytes + 1),
      fileName: 'imagen-agente.jpg',
    );
    await openDetail(tester);
    await choose(tester, 'Cambiar imagen');

    expect(find.text('La imagen supera el máximo de 5 MB'), findsOneWidget);
    verifyNever(
      () => agents.uploadAvatar(any(), any(), fileName: any(named: 'fileName')),
    );
  });

  testWidgets('CA-9: un rechazo del servidor muestra el motivo', (
    tester,
  ) async {
    picker.next = () async =>
        PickedImage(bytes: Uint8List(10), fileName: 'imagen-agente.jpg');
    uploadAnswers(
      () async => throw const Failure.rejected(code: 'UNSUPPORTED_IMAGE_TYPE'),
    );
    await openDetail(tester);
    await choose(tester, 'Cambiar imagen');

    expect(
      find.text('Formato no permitido. Usa JPG, PNG o WebP'),
      findsOneWidget,
    );
    expect(initials, findsOneWidget);
  });

  testWidgets('sin permiso para ver las fotos explica qué revisar', (
    tester,
  ) async {
    picker.next = () async =>
        throw const Failure.rejected(code: 'IMAGE_PICKER_UNAVAILABLE');
    await openDetail(tester);
    await choose(tester, 'Cambiar imagen');

    expect(
      find.text(
        'No pudimos abrir tus fotos. Revisa que DocAgents tenga permiso para verlas',
      ),
      findsOneWidget,
    );
  });

  testWidgets('CA-10: quitar la imagen vuelve a las iniciales', (tester) async {
    when(
      () => agents.getAgent('a1'),
    ).thenAnswer((_) async => detail().copyWith(avatarVersion: 'v1'));
    when(() => agents.deleteAvatar('a1')).thenAnswer((_) async {});
    await openDetail(tester);
    expect(initials, findsNothing);

    await choose(tester, 'Quitar imagen');

    verify(() => agents.deleteAvatar('a1')).called(1);
    expect(find.text('Imagen quitada'), findsOneWidget);
    expect(initials, findsOneWidget);
  });

  testWidgets('se anuncia como botón "Cambiar imagen del agente"', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openDetail(tester);
    expect(
      tester.getSemantics(find.byType(AgentAvatarEditor)),
      matchesSemantics(
        label: 'Cambiar imagen del agente',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });
}
