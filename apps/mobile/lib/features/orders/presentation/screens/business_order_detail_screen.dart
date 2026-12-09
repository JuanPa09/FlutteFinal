import 'package:flutter/material.dart';

/// Spec 009 (CA-5): detalle del pedido para el admin. Se completa en la T9.
class BusinessOrderDetailScreen extends StatelessWidget {
  const BusinessOrderDetailScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Pedido')));
}
