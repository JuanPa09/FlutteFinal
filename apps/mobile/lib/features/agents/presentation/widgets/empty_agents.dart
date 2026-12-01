import 'package:flutter/material.dart';

/// CA-3: explica qué es un agente e invita a crear el primero.
class EmptyAgents extends StatelessWidget {
  const EmptyAgents({required this.onCreate, super.key});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.smart_toy_outlined,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Aún no tienes agentes',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Un agente es un asistente que aprende de tu documentación '
              '(catálogos, manuales o páginas web) y responde las preguntas '
              'de tus clientes por chat.',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Crear mi primer agente'),
            ),
          ],
        ),
      ),
    );
  }
}
