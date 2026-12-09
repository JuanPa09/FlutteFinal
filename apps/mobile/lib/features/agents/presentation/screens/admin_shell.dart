import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../orders/presentation/business_orders_messages.dart';
import '../../../orders/presentation/controllers/business_orders_controller.dart';

/// Área del admin (spec 009, P1): barra inferior con "Agentes" y "Pedidos", con la cantidad de
/// pedidos Pendientes (CA-3).
class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // RN-9.5: sin push; el conteo se actualiza al volver a la app.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(pendingOrdersCountProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;
    final pending = ref.watch(pendingOrdersCountProvider).value ?? 0;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) {
          if (index == 1) ref.invalidate(pendingOrdersCountProvider);
          // Tocar la pestaña activa vuelve a su pantalla inicial.
          shell.goBranch(index, initialLocation: index == shell.currentIndex);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'Agentes',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pending > 0,
              label: Text(pendingBadgeLabel(pending)),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pending > 0,
              label: Text(pendingBadgeLabel(pending)),
              child: const Icon(Icons.receipt_long),
            ),
            label: businessOrdersTitle,
            tooltip: pending > 0
                ? '$businessOrdersTitle, $pending pendientes'
                : businessOrdersTitle,
          ),
        ],
      ),
    );
  }
}
