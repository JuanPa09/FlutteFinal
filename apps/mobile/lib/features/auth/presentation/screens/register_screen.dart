import 'package:flutter/material.dart';

/// Pantalla de registro. El formulario se implementa en la T17.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: const SizedBox.shrink(),
    );
  }
}
