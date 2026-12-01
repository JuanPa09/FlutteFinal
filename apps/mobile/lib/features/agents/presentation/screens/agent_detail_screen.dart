import 'package:flutter/material.dart';

/// Detalle de un agente con sus fuentes. Se implementa en la T13.
class AgentDetailScreen extends StatelessWidget {
  const AgentDetailScreen({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agente')),
      body: const SizedBox.shrink(),
    );
  }
}
