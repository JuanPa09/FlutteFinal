import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/confirm_dialog.dart';

/// Abre un enlace en el navegador. Se reemplaza en las pruebas.
final linkLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// CA-9: los enlaces pueden venir de la documentación (no confiable): antes de abrirlos
/// se avisa a qué dominio se va.
Future<void> openLinkWithConfirmation(
  BuildContext context,
  WidgetRef ref,
  Uri uri,
) async {
  final launch = ref.read(linkLauncherProvider);
  final confirmed = await showConfirmDialog(
    context,
    title: 'Abrir enlace',
    message: 'Vas a salir de DocAgents para abrir ${uri.host}',
    confirmLabel: 'Abrir',
  );
  if (!confirmed) return;
  final opened = await launch(uri);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('No pudimos abrir el enlace')));
  }
}
