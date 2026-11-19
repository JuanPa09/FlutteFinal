import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/welcome_panel.dart';
import '../../auth/presentation/controllers/current_user.dart';

/// Catálogo provisional del consumidor (RN-1.9). La spec 005 lo reemplaza.
class ConsumerHomeScreen extends ConsumerWidget {
  const ConsumerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Agentes')),
      body: WelcomePanel(
        icon: Icons.forum_outlined,
        greeting: '¡Hola, ${user?.fullName ?? ''}!',
        message: 'Pronto podrás explorar agentes y conversar con ellos.',
      ),
    );
  }
}
