import 'package:flutter/material.dart';

/// Pantalla de inicio de sesión. El formulario se implementa en la T16.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
      body: const SizedBox.shrink(),
    );
  }
}
