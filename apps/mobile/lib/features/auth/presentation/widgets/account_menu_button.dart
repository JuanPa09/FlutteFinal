import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/current_user.dart';
import 'logout_button.dart';

/// Menú de cuenta para el `AppBar`: muestra quién está conectado y permite cerrar sesión.
///
/// CA-15 (001): mientras se cierra la sesión muestra un indicador y no se puede repetir.
class AccountMenuButton extends ConsumerStatefulWidget {
  const AccountMenuButton({super.key});

  @override
  ConsumerState<AccountMenuButton> createState() => _AccountMenuButtonState();
}

class _AccountMenuButtonState extends ConsumerState<AccountMenuButton> {
  bool _loggingOut = false;

  Future<void> _logout() async {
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
    final user = ref.watch(currentUserProvider);
    return PopupMenuButton<_AccountAction>(
      tooltip: 'Cuenta',
      enabled: !_loggingOut,
      icon: _loggingOut
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.account_circle_outlined),
      onSelected: (action) => switch (action) {
        _AccountAction.logout => _logout(),
      },
      itemBuilder: (context) => [
        if (user != null)
          PopupMenuItem<_AccountAction>(
            enabled: false,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(user.fullName),
              subtitle: Text(user.email),
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: _AccountAction.logout,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.logout),
            title: Text('Cerrar sesión'),
          ),
        ),
      ],
    );
  }
}

enum _AccountAction { logout }
