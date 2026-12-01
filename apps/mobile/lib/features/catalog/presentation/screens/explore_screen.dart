import 'package:flutter/material.dart';

import '../../../auth/presentation/widgets/account_menu_button.dart';

/// Explorar (spec 005, CA-1 a CA-8). Se completa en la T8.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Explorar'),
      actions: const [AccountMenuButton()],
    ),
    body: const SizedBox.shrink(),
  );
}
