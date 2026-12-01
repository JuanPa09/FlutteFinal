import 'package:flutter/material.dart';

/// Catálogo completo del agente (CA-11). Se implementa en la T13.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo')),
      body: const SizedBox.shrink(),
    );
  }
}
