import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Área del consumidor (spec 005, CA-17): barra inferior con Explorar, Conversaciones
/// (spec 006, CA-18) y Favoritos. La spec 008 agregará Mis pedidos como rama nueva.
class ConsumerShell extends StatelessWidget {
  const ConsumerShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      // Tocar la pestaña activa vuelve a su pantalla inicial.
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore),
          label: 'Explorar',
        ),
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          selectedIcon: Icon(Icons.chat_bubble),
          label: 'Conversaciones',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Favoritos',
        ),
      ],
    ),
  );
}
