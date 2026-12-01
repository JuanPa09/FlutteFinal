// Prueba de punta a punta de la spec 002 en simulador/dispositivo contra el backend real.
//
// Lo único simulado es el selector de archivos del sistema (no se puede manejar desde una
// prueba): entrega archivos reales escritos en el disco del dispositivo. La subida
// multipart, la verificación de contenido del servidor y el almacenamiento son reales.
//
// Ejecutar con: scripts/integration-test.sh <dispositivo>
import 'dart:convert';
import 'dart:io';

import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/domain/entities/picked_file.dart';
import 'package:docagents/features/agents/domain/repositories/file_picker_service.dart';
import 'package:docagents/features/agents/presentation/screens/agent_detail_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_form_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

/// Selector de archivos que entrega archivos reales del disco del dispositivo.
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  testWidgets('Gestión de agentes de punta a punta (spec 002)', (tester) async {
    final picker = DiskFilePicker();
    Future<void> launch() => launchApp(
      tester,
      extraOverrides: [filePickerServiceProvider.overrideWithValue(picker)],
    );

    await launch();
    await waitFor(tester, find.byType(LoginScreen));
    await register(
      tester,
      role: 'Administrador',
      name: 'Carla Méndez',
      email: uniqueEmail('agentes'),
      business: 'Tienda Natural',
    );

    // CA-1, CA-3: el home del admin es "Mis agentes", vacío al principio.
    await waitFor(tester, find.text('Aún no tienes agentes'));
    expect(find.byType(AgentsListScreen), findsOneWidget);

    // CA-5, CA-6: crear el agente abre su detalle.
    await tapText(tester, 'Crear mi primer agente');
    await waitFor(tester, find.byType(AgentFormScreen));
    await type(tester, 'Nombre del agente', 'Asistente de la tienda');
    await type(
      tester,
      'Descripción (opcional)',
      'Responde sobre el catálogo 2026',
    );
    await tapText(tester, 'Crear agente');
    await waitFor(tester, find.byType(AgentDetailScreen));
    await waitFor(tester, find.text('Fuentes (0)'));
    expect(find.text('Asistente de la tienda'), findsOneWidget);

    // CA-17: una dirección local se rechaza sin llegar al servidor.
    await tapText(tester, 'Agregar URL');
    await waitFor(tester, find.text('URL de la página'));
    await type(tester, 'URL de la página', 'http://localhost:3000/admin');
    await tapText(tester, 'Agregar');
    await waitFor(tester, find.text('Esta dirección no está permitida'));

    // CA-16, CA-19: una URL pública se agrega normalizada (sin el #fragmento).
    await type(
      tester,
      'URL de la página',
      'https://docs.flutter.dev/get-started#install',
    );
    await tapText(tester, 'Agregar');
    await waitFor(tester, find.text('https://docs.flutter.dev/get-started'));
    expect(find.text('Fuentes (1)'), findsOneWidget);

    // CA-18: la misma URL escrita distinto se detecta como repetida (servidor).
    await tapText(tester, 'Agregar URL');
    await waitFor(tester, find.text('URL de la página'));
    await type(
      tester,
      'URL de la página',
      'HTTPS://DOCS.FLUTTER.DEV/get-started',
    );
    await tapText(tester, 'Agregar');
    await waitFor(tester, find.text('Esta URL ya está agregada'));
    await tapText(tester, 'Cancelar');
    await tester.pump(const Duration(milliseconds: 500));

    // CA-11, CA-14, CA-15: subida real de un PDF válido y de un "PDF" falso.
    picker.next = [
      await writeFile(
        'Catálogo Jabón.pdf',
        utf8.encode('%PDF-1.7\n1 0 obj << /Type /Catalog >> endobj\n%%EOF'),
      ),
      await writeFile('factura.pdf', [0x4d, 0x5a, 0x90, 0x00, 0x03, 0x00]),
    ];
    await tapText(tester, 'Subir archivo');
    await waitFor(
      tester,
      find.text('El contenido del archivo no corresponde a su formato'),
    );
    await waitFor(tester, find.text('Fuentes (2)'));
    expect(find.text('Catálogo Jabón.pdf'), findsOneWidget);
    expect(find.text('Pendiente de procesar'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Descartar'));
    await tester.pump(const Duration(milliseconds: 300));

    // CA-20: quitar la URL.
    await tester.tap(find.byTooltip('Quitar fuente').last);
    await waitFor(tester, find.text('¿Quitar esta fuente?'));
    await tapText(tester, 'Quitar');
    await waitFor(tester, find.text('Fuentes (1)'));
    expect(find.text('https://docs.flutter.dev/get-started'), findsNothing);

    // CA-1, CA-2: la lista refleja la cantidad de fuentes.
    await tester.pageBack();
    await waitFor(tester, find.byType(AgentsListScreen));
    await waitFor(tester, find.text('1 fuente'));

    // Los datos viven en el servidor: al reabrir la app siguen ahí.
    await launch();
    await waitFor(tester, find.text('Asistente de la tienda'));

    // CA-7: no se puede crear otro agente con el mismo nombre.
    await tapText(tester, 'Nuevo agente');
    await waitFor(tester, find.byType(AgentFormScreen));
    await type(tester, 'Nombre del agente', 'ASISTENTE de la tienda');
    await tapText(tester, 'Crear agente');
    await waitFor(tester, find.text('Ya tienes un agente con ese nombre'));
    await tester.pageBack();
    await waitFor(tester, find.byType(AgentsListScreen));

    // CA-9: eliminar el agente (y sus archivos) vuelve a la lista vacía.
    await tapText(tester, 'Asistente de la tienda');
    await waitFor(tester, find.byType(AgentDetailScreen));
    await tester.tap(find.byTooltip('Más opciones'));
    await waitFor(tester, find.text('Eliminar agente'));
    await tapText(tester, 'Eliminar agente');
    await waitFor(tester, find.textContaining('no se puede deshacer'));
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await waitFor(tester, find.text('Aún no tienes agentes'));
  });
}
