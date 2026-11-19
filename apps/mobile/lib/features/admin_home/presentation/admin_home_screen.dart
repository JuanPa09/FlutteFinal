import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/welcome_panel.dart';
import '../../auth/presentation/controllers/current_user.dart';
import '../../auth/presentation/widgets/logout_button.dart';

/// Panel de administración provisional (RN-1.9). La spec 002 lo reemplaza.
class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Panel de administración')),
      body: WelcomePanel(
        icon: Icons.storefront_outlined,
        greeting: '¡Hola, ${user?.fullName ?? ''}!',
        subtitle: user?.businessName,
        action: const LogoutButton(),
        message:
            'Pronto podrás crear, configurar y publicar tus agentes desde aquí.',
      ),
    );
  }
}
