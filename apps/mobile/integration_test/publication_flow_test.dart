// Prueba de punta a punta de la spec 004 en simulador contra el backend real.
//
// Recorre la configuración, la imagen, la vista previa y la publicación de un agente.
// El backend corre con el worker en segundo plano y AI_PROVIDER=fake (sin costo).
//
// Ejecutar con: scripts/integration-test.sh <dispositivo>
import 'dart:convert';

import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/core/widgets/agent/agent_public_card.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/domain/entities/picked_image.dart';
import 'package:docagents/features/agents/presentation/screens/agent_behavior_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_detail_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_form_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_preview_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/agents/presentation/widgets/agent_avatar_editor.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/chat/presentation/chat_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

const _catalog = '''
Jabones Sofía — Catálogo 2026
Jabón de avena — Q25.00
Jabón de miel — Q28.00
Envíos a todo el país en 48 horas.
''';

/// Foto JPEG de 240×160 con marca del teléfono y ubicación GPS en los metadatos:
/// el servidor debe re-codificarla y quitarlos (ADR-0007).
final _photo = base64Decode(
  '/9j/4QEaRXhpZgAASUkqAAgAAAAIAA8BAgAPAAAAfgAAABIBAwABAAAAAQAAABoBBQABAA'
  'AAbgAAABsBBQABAAAAdgAAACgBAwABAAAAAgAAABMCAwABAAAAAQAAAGmHBAABAAAAjgAA'
  'ACWIBAABAAAA3AAAAAAAAAA4YwAA6AMAADhjAADoAwAAVGVsZWZvbm9QcnVlYmEAAAYAAJ'
  'AHAAQAAAAwMjEwAZEHAAQAAAABAgMAAKAHAAQAAAAwMTAwAaADAAEAAAD//wAAAqAEAAEA'
  'AADwAAAAA6AEAAEAAACgAAAAAAAAAAIAAQACAAIAAABOAAAAAgAFAAMAAAD6AAAAAAAAAA'
  '4AAAABAAAAJgAAAAEAAAAAAAAAAQAAAP/bAEMACgcHCAcGCggICAsKCgsOGBAODQ0OHRUW'
  'ERgjHyUkIh8iISYrNy8mKTQpISIwQTE0OTs+Pj4lLkRJQzxINz0+O//bAEMBCgsLDg0OHB'
  'AQHDsoIig7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7'
  'Ozs7O//AABEIAKAA8AMBIgACEQEDEQH/xAAVAAEBAAAAAAAAAAAAAAAAAAAABv/EABQQAQ'
  'AAAAAAAAAAAAAAAAAAAAD/xAAWAQEBAQAAAAAAAAAAAAAAAAAABAb/xAAUEQEAAAAAAAAA'
  'AAAAAAAAAAAA/9oADAMBAAIRAxEAPwCdARs+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
  'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
  'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
  'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
  'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//2Q==',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  Future<void> scrollAndWait(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 40),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 500));
      if (finder.evaluate().isNotEmpty) {
        await tester.ensureVisible(finder.first);
        await tester.pump(const Duration(milliseconds: 300));
        return;
      }
    }
    throw TestFailure('No apareció: $finder');
  }

  Future<void> tapButton(WidgetTester tester, Finder button) async {
    await hideKeyboard(tester);
    await tester.ensureVisible(button);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(button);
    await tester.pump();
  }

  /// Espera a que el botón quede habilitado (p. ej. cuando termina el análisis).
  Future<void> waitEnabled(WidgetTester tester, Finder button) async {
    final end = DateTime.now().add(const Duration(seconds: 40));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 500));
      if (button.evaluate().isNotEmpty &&
          tester.widget<ButtonStyleButton>(button).onPressed != null) {
        return;
      }
    }
    throw TestFailure('No se habilitó: $button');
  }

  testWidgets('Configuración y publicación de punta a punta (spec 004)', (
    tester,
  ) async {
    final files = DiskFilePicker();
    final images = FixedImagePicker();
    await launchApp(
      tester,
      extraOverrides: [
        filePickerServiceProvider.overrideWithValue(files),
        imagePickerServiceProvider.overrideWithValue(images),
      ],
    );
    await waitFor(tester, find.byType(LoginScreen));
    await register(
      tester,
      role: 'Administrador',
      name: 'Sofía Pérez',
      email: uniqueEmail('publicacion'),
      business: 'Jabones Sofía',
    );
    await waitFor(tester, find.text('Aún no tienes agentes'));

    await tapText(tester, 'Crear mi primer agente');
    await waitFor(tester, find.byType(AgentFormScreen));
    await type(tester, 'Nombre del agente', 'Jabones Sofía');
    await tapText(tester, 'Crear agente');
    await waitFor(tester, find.byType(AgentDetailScreen));

    // CA-13, CA-14: un agente nuevo no se puede publicar y dice qué le falta.
    final publish = find.widgetWithText(FilledButton, 'Publicar');
    expect(find.text('Descripción'), findsOneWidget);
    expect(tester.widget<FilledButton>(publish).onPressed, isNull);
    expect(find.text('JS'), findsOneWidget); // CA-10: iniciales

    // Conocimiento: se sube el catálogo y se analiza solo (spec 003).
    files.next = [await writeFile('catalogo.txt', utf8.encode(_catalog))];
    await tapText(tester, 'Subir archivo');
    await scrollAndWait(
      tester,
      find.text('Encontramos 2 productos con precio'),
    );

    // CA-13: el acceso directo lleva a agregar la descripción.
    await scrollAndWait(tester, find.text('Agregar descripción'));
    await tapText(tester, 'Agregar descripción');
    await waitFor(tester, find.byType(AgentFormScreen));
    await type(
      tester,
      'Descripción (opcional)',
      'Jabones artesanales para piel sensible',
    );
    await tapText(tester, 'Guardar cambios');
    await waitFor(tester, find.byType(AgentDetailScreen));

    // CA-1 a CA-7: comportamiento.
    await scrollAndWait(tester, find.text('Comportamiento'));
    await tapText(tester, 'Comportamiento');
    await waitFor(tester, find.byType(AgentBehaviorScreen));
    await type(
      tester,
      'Mensaje de bienvenida',
      '¡Hola! Soy el asistente de Jabones Sofía.',
    );
    await tapText(tester, 'Cercano');
    await tapText(tester, 'Agregar pregunta');
    await waitFor(tester, find.text('Nueva pregunta'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Pregunta'),
      '¿Qué jabón me recomiendas?',
    );
    await tester.tap(find.text('Listo'));
    await tester.pump(const Duration(milliseconds: 500));
    await type(tester, 'Contacto de respaldo (opcional)', 'WhatsApp 5555-1234');
    await tapButton(tester, find.widgetWithText(FilledButton, 'Guardar'));
    await waitFor(tester, find.text('Comportamiento guardado'));
    expect(find.text('Tono cercano · 1 pregunta sugerida'), findsOneWidget);

    // CA-8: imagen.
    images.next = PickedImage(bytes: _photo, fileName: 'imagen-agente.jpg');
    await tester.ensureVisible(find.byType(AgentAvatarEditor));
    await tester.tap(find.byType(AgentAvatarEditor));
    await waitFor(tester, find.text('Cambiar imagen'));
    await tester.tap(find.text('Cambiar imagen'));
    await waitFor(tester, find.text('Imagen actualizada'));
    await scrollAndWait(
      tester,
      find.descendant(
        of: find.byType(AgentAvatarEditor),
        matching: find.byType(Image),
      ),
    );

    // CA-11, CA-12: vista previa.
    await scrollAndWait(tester, find.text('Vista previa'));
    await tapText(tester, 'Vista previa');
    await waitFor(tester, find.byType(AgentPreviewScreen));
    expect(find.byType(AgentPublicCard), findsOneWidget);
    expect(find.text('Jabones artesanales para piel sensible'), findsOneWidget);
    expect(find.text('Toma pedidos'), findsOneWidget);
    await tester.tap(find.text('Chat'));
    await waitFor(
      tester,
      find.text('¡Hola! Soy el asistente de Jabones Sofía.'),
    );
    // Spec 006 (CA-25): la pestaña Chat es la conversación de prueba; con conocimiento,
    // las preguntas sugeridas ya se pueden enviar (lo recorre chat_flow_test.dart).
    expect(find.text(testChatNotice), findsOneWidget);
    final chip = tester.widget<ActionChip>(
      find.widgetWithText(ActionChip, '¿Qué jabón me recomiendas?'),
    );
    expect(chip.onPressed, isNotNull);
    await tester.pageBack();
    await waitFor(tester, find.byType(AgentDetailScreen));

    // CA-16: publicar con confirmación.
    await waitEnabled(tester, publish);
    await tapButton(tester, publish);
    await waitFor(tester, find.text('¿Publicar "Jabones Sofía"?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Publicar').last);
    await waitFor(tester, find.text('Agente publicado'));
    await scrollAndWait(tester, find.textContaining('Publicado el'));

    // CA-18: no se puede eliminar mientras está publicado.
    await tester.tap(find.byTooltip('Más opciones'));
    await waitFor(tester, find.text('Eliminar agente'));
    await tester.tap(find.text('Eliminar agente'));
    await waitFor(
      tester,
      find.text('Despublica el agente antes de eliminarlo'),
    );

    // CA-20: ni quitarle su única fuente Lista.
    await scrollAndWait(tester, find.byTooltip('Quitar fuente'));
    await tester.tap(find.byTooltip('Quitar fuente'));
    await waitFor(
      tester,
      find.text('Despublica el agente para quitar su última fuente'),
    );

    // "Mis agentes": publicado y con su imagen.
    await tester.pageBack();
    await waitFor(tester, find.byType(AgentsListScreen));
    await scrollAndWait(tester, find.text('Publicado'));
    expect(find.text('JS'), findsNothing);

    // CA-17: despublicar con confirmación; conserva todo.
    await tester.tap(find.text('Jabones Sofía').first);
    await waitFor(tester, find.byType(AgentDetailScreen));
    await scrollAndWait(
      tester,
      find.widgetWithText(OutlinedButton, 'Despublicar'),
    );
    await tapButton(tester, find.widgetWithText(OutlinedButton, 'Despublicar'));
    await waitFor(tester, find.text('¿Despublicar "Jabones Sofía"?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Despublicar'));
    await waitFor(tester, find.text('Agente despublicado'));
    await scrollAndWait(tester, publish);
    expect(find.text('Tono cercano · 1 pregunta sugerida'), findsOneWidget);
  });
}
