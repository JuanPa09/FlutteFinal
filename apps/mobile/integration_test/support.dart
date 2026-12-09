// Utilidades compartidas por las pruebas de integración (specs 001 a 006).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:docagents/app.dart';
import 'package:docagents/composition_root.dart';
import 'package:docagents/core/config/env.dart';
import 'package:docagents/core/network/dio_client.dart';
import 'package:docagents/core/utils/uuid.dart';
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

/// Cierra el teclado del sistema: si el simulador muestra el de pantalla, tapa los
/// botones de la barra inferior (p. ej. "Guardar" en Comportamiento).
Future<void> hideKeyboard(WidgetTester tester) async {
  if (FocusManager.instance.primaryFocus == null) return;
  FocusManager.instance.primaryFocus!.unfocus();
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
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

/// Spec 005: prepara datos llamando directamente al backend (sin pasar por la app),
/// para no repetir en pantalla los flujos que ya prueban las specs 002 a 004.
class ApiSeeder {
  ApiSeeder() : _dio = createDio(baseUrl: Env.apiBaseUrl);

  final Dio _dio;
  String? _token;

  Options get _auth => Options(headers: {'Authorization': 'Bearer $_token'});

  Future<void> registerAdmin(String email, {required String business}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'fullName': 'Admin de $business',
        'email': email,
        'password': password,
        'role': 'ADMIN',
        'businessName': business,
      },
    );
    _token = response.data!['accessToken'] as String;
  }

  /// Crea el agente, sube [document], espera el análisis (worker + IA falsa) y lo publica.
  Future<String> publishAgent({
    required String name,
    required String description,
    required String document,
    List<String> suggestedQuestions = const [],
  }) async {
    final id = await prepareAgent(
      name: name,
      description: description,
      document: document,
      suggestedQuestions: suggestedQuestions,
    );
    await _dio.post<void>('/agents/$id/publish', options: _auth);
    return id;
  }

  /// Spec 006: como [publishAgent], pero lo deja en Borrador (listo para probar).
  Future<String> prepareAgent({
    required String name,
    required String description,
    required String document,
    List<String> suggestedQuestions = const [],
  }) async {
    final created = await _dio.post<Map<String, dynamic>>(
      '/agents',
      data: {'name': name, 'description': description},
      options: _auth,
    );
    final id = created.data!['id'] as String;
    await _dio.post<void>(
      '/agents/$id/sources/files',
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(
          utf8.encode(document),
          filename: 'documento.txt',
        ),
      }),
      options: _auth,
    );
    final end = DateTime.now().add(const Duration(seconds: 40));
    while (true) {
      final detail = await _dio.get<Map<String, dynamic>>(
        '/agents/$id',
        options: _auth,
      );
      final publication = detail.data!['publication'] as Map<String, dynamic>;
      if (publication['canPublish'] == true) break;
      if (DateTime.now().isAfter(end)) {
        throw TestFailure('El agente $name no quedó listo para publicar');
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    if (suggestedQuestions.isNotEmpty) {
      await _dio.put<void>(
        '/agents/$id/config',
        data: {
          'tone': 'PROFESSIONAL',
          'suggestedQuestions': suggestedQuestions,
        },
        options: _auth,
      );
    }
    return id;
  }

  Future<void> uploadAvatar(String agentId, Uint8List image) => _dio.put<void>(
    '/agents/$agentId/avatar',
    data: FormData.fromMap({
      'image': MultipartFile.fromBytes(image, filename: 'logo.png'),
    }),
    options: _auth,
  );

  Future<void> unpublish(String agentId) =>
      _dio.post<void>('/agents/$agentId/unpublish', options: _auth);

  /// Spec 009: un consumidor nuevo pide en el chat (modelo falso: `[pedir …]`) y confirma.
  /// Devuelve el token del consumidor, para revisar después lo que ve.
  Future<String> placeOrder(
    String agentId, {
    required String consumerEmail,
    required String request,
  }) async {
    final consumer = await _consumerToken(consumerEmail);
    final auth = Options(
      headers: {'Authorization': 'Bearer $consumer'},
      responseType: ResponseType.plain,
    );
    // La respuesta llega por SSE; se lee completa.
    await _dio.post<String>(
      '/chat/conversations/$agentId/messages',
      data: {'clientMessageId': newUuidV4(), 'text': request},
      options: auth,
    );
    final thread = await _dio.get<Map<String, dynamic>>(
      '/chat/conversations/$agentId',
      options: Options(headers: {'Authorization': 'Bearer $consumer'}),
    );
    final messages = (thread.data!['messages'] as List)
        .cast<Map<String, dynamic>>();
    final proposal = messages.reversed
        .map((m) => m['proposal'])
        .whereType<Map<String, dynamic>>()
        .first;
    await _dio.post<void>(
      '/orders',
      data: {
        'proposalId': proposal['id'],
        'phone': '+502 5555-1234',
        'address': 'Zona 10, Ciudad de Guatemala',
      },
      options: Options(headers: {'Authorization': 'Bearer $consumer'}),
    );
    return consumer;
  }

  final Map<String, String> _consumers = {};

  Future<String> _consumerToken(String email) async =>
      _consumers[email] ??= await _dio
          .post<Map<String, dynamic>>(
            '/auth/register',
            data: {
              'fullName': 'Ana Pérez',
              'email': email,
              'password': password,
              'role': 'CONSUMER',
            },
          )
          .then((r) => r.data!['accessToken'] as String);

  /// Spec 009: los pedidos tal como los ve el consumidor.
  Future<List<Map<String, dynamic>>> consumerOrders(String token) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/orders',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return (response.data!['orders'] as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> consumerOrder(String token, String id) async =>
      (await _dio.get<Map<String, dynamic>>(
        '/orders/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      )).data!;
}
