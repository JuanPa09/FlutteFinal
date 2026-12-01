import 'package:flutter/material.dart';

/// Ficha del agente (spec 005, CA-9 a CA-11). Se completa en la T10.
class CatalogAgentScreen extends StatelessWidget {
  const CatalogAgentScreen({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
}
