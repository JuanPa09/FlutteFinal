import 'package:flutter/material.dart';

/// Bloque de bienvenida reutilizado por los homes provisionales (RN-1.9).
class WelcomePanel extends StatelessWidget {
  const WelcomePanel({
    required this.icon,
    required this.greeting,
    required this.message,
    this.subtitle,
    this.action,
    super.key,
  });

  final IconData icon;
  final String greeting;
  final String? subtitle;
  final String message;

  /// Acción al pie del panel (p. ej. cerrar sesión).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 24),
            Text(
              greeting,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 32), action!],
          ],
        ),
      ),
    );
  }
}
