import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/session_controller.dart';

/// Botón "Cerrar sesión" con confirmación (CA-15).
///
/// Al confirmar, invalida la sesión en el servidor y limpia el dispositivo;
/// el router lleva al login al cambiar el estado de la sesión.
class LogoutButton extends ConsumerStatefulWidget {
  const LogoutButton({super.key});

  @override
  ConsumerState<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends ConsumerState<LogoutButton> {
  bool _loggingOut = false;

  Future<void> _onPressed() async {
    // El indicador aparece solo después de confirmar, nunca detrás del diálogo.
    await confirmAndLogout(
      context,
      ref,
      onConfirmed: () => setState(() => _loggingOut = true),
    );
    if (mounted) setState(() => _loggingOut = false);
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _loggingOut ? null : _onPressed,
      icon: _loggingOut
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.logout),
      label: const Text('Cerrar sesión'),
    );
  }
}

/// Pide confirmación y, si el usuario acepta, cierra la sesión (CA-15).
/// La usan el botón del consumidor y el menú de cuenta del admin (spec 002, CA-4).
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
