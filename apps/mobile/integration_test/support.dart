// Utilidades compartidas por las pruebas de integración (specs 001 a 004).
import 'dart:io';

import 'package:docagents/app.dart';
import 'package:docagents/composition_root.dart';
import 'package:docagents/features/agents/domain/entities/picked_file.dart';
import 'package:docagents/features/agents/domain/entities/picked_image.dart';
import 'package:docagents/features/agents/domain/repositories/file_picker_service.dart';
import 'package:docagents/features/agents/domain/repositories/image_picker_service.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/auth/presentation/screens/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

const password = 'Secreta123';
final _runId = DateTime.now().millisecondsSinceEpoch;

/// Correo único por ejecución: las pruebas no chocan con datos previos.
String uniqueEmail(String prefix) => '$prefix-$_runId@docagents.test';

Finder field(String label) => find.widgetWithText(TextFormField, label);

/// Monta la app "desde cero", como si se abriera de nuevo (estado en memoria vacío).
Future<void> launchApp(
  WidgetTester tester, {
  List<Override> extraOverrides = const [],
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [...appProviderOverrides, ...extraOverrides],
      child: const DocAgentsApp(),
    ),
  );
}

/// Espera (con red real) a que aparezca [finder].
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      // Deja terminar la animación de transición: al acabar, la pantalla
      // anterior queda "offstage" y los finders dejan de verla.
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      return;
    }
  }
  throw TestFailure('No apareció: $finder');
}

Future<void> type(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), text);
  await tester.pump();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
}

Future<void> login(WidgetTester tester, String email, String password) async {
  await type(tester, 'Correo electrónico', email);
  await type(tester, 'Contraseña', password);
  await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
  await tester.pump();
}

/// Admin: menú de cuenta en "Mis agentes" (spec 002). Consumidor: botón en su home.
Future<void> logout(WidgetTester tester) async {
  final menu = find.byTooltip('Cuenta');
  if (menu.evaluate().isNotEmpty) {
    await tester.tap(menu);
    await waitFor(tester, find.text('Cerrar sesión'));
    await tester.tap(find.text('Cerrar sesión'));
  } else {
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cerrar sesión'));
  }
  await waitFor(tester, find.text('¿Cerrar sesión?'));
  await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
  await waitFor(tester, find.byType(LoginScreen));
}

Future<void> register(
  WidgetTester tester, {
  required String role,
  required String name,
  required String email,
  String? business,
}) async {
  await tapText(tester, '¿No tienes cuenta? Crea una');
  await waitFor(tester, find.byType(RegisterScreen));
  await tapText(tester, role);
  await type(tester, 'Nombre completo', name);
  if (business != null) await type(tester, 'Nombre del negocio', business);
  await type(tester, 'Correo electrónico', email);
  await type(tester, 'Contraseña', password);
  await type(tester, 'Confirmar contraseña', password);
  final submit = find.widgetWithText(FilledButton, 'Crear cuenta');
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  await tester.pump();
}

/// Selector de archivos que entrega archivos reales del disco del dispositivo
/// (el selector del sistema no se puede manejar desde una prueba).
class DiskFilePicker implements FilePickerService {
  List<PickedFile> next = const [];

  @override
  Future<List<PickedFile>> pickFiles() async => next;
}

Future<PickedFile> writeFile(String name, List<int> bytes) async {
  final dir = await Directory.systemTemp.createTemp('docagents-it-');
  final file = await File('${dir.path}/$name').writeAsBytes(bytes);
  return PickedFile(name: name, path: file.path, sizeBytes: bytes.length);
}

/// Spec 004: la galería y el recorte del sistema no se pueden manejar desde una prueba;
/// este selector entrega una imagen fija, como si el admin ya la hubiera recortado.
class FixedImagePicker implements ImagePickerService {
  PickedImage? next;

  @override
  Future<PickedImage?> pickSquareImage() async => next;
}
