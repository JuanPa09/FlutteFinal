import 'package:flutter/material.dart';

/// Crear o editar un agente. El formulario se implementa en la T12.
class AgentFormScreen extends StatelessWidget {
  const AgentFormScreen({this.agentId, super.key});

  /// `null` = crear; con valor = editar.
  final String? agentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(agentId == null ? 'Nuevo agente' : 'Editar agente'),
      ),
      body: const SizedBox.shrink(),
    );
  }
}
