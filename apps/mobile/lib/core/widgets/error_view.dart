import 'package:flutter/material.dart';

import '../errors/failure.dart';
import '../presentation/failure_messages.dart';

/// Error de carga de una pantalla con botón "Reintentar".
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.error,
    required this.onRetry,
    this.describe = failureMessage,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;

  /// Traduce el [Failure] a texto; cada feature puede pasar el suyo.
  final String Function(Failure) describe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = switch (error) {
      final Failure failure => describe(failure),
      _ => 'Ocurrió un error inesperado. Inténtalo de nuevo',
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 56,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
