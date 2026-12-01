import 'package:flutter/material.dart';

import '../../../auth/presentation/widgets/account_menu_button.dart';

/// Favoritos (spec 005, CA-13 a CA-15). Se completa en la T9.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Favoritos'),
      actions: const [AccountMenuButton()],
    ),
    body: const SizedBox.shrink(),
  );
}
