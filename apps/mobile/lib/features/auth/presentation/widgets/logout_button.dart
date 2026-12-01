import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/session_controller.dart';

/// Pide confirmación y, si el usuario acepta, cierra la sesión (CA-15).
/// La usa el menú de cuenta del admin (spec 002, CA-4) y del consumidor (spec 005, CA-17).
Future<void> confirmAndLogout(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onConfirmed,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.logout),
      title: const Text('¿Cerrar sesión?'),
      content: const Text(
        'Tendrás que ingresar tu correo y contraseña para volver a entrar.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  onConfirmed?.call();
  await ref.read(sessionControllerProvider.notifier).logout();
}
