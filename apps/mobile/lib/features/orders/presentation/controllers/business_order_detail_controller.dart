import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/order_entities.dart';
import '../providers/orders_usecase_providers.dart';
import 'business_orders_controller.dart';

/// Spec 009 (CA-5 a CA-13c): el detalle del admin y sus acciones.
final businessOrderDetailProvider = AsyncNotifierProvider.autoDispose
    .family<BusinessOrderDetailController, Order, String>(
      BusinessOrderDetailController.new,
      retry: noRetry,
    );

class BusinessOrderDetailController extends AsyncNotifier<Order> {
  BusinessOrderDetailController(this.orderId);

  final String orderId;

  @override
  Future<Order> build() => ref.read(getBusinessOrderProvider)(orderId);

  /// CA-8, CA-9. Si el pedido ya cambió (CA-10), muestra el actual y relanza
  /// [OrderStatusChanged] para que la pantalla lo explique.
  Future<Order> advance() =>
      _change((order) => ref.read(advanceOrderProvider)(order));

  /// CA-13, CA-13c
  Future<Order> cancel(String reason) =>
      _change((order) => ref.read(cancelOrderProvider)(order, reason));

  Future<Order> _change(Future<Order> Function(Order) action) async {
    final current = state.requireValue;
    try {
      final updated = await action(current);
      _settle(updated);
      return updated;
    } on OrderStatusChanged catch (changed) {
      _settle(changed.order);
      rethrow;
    }
  }

  void _settle(Order order) {
    state = AsyncData(order);
    // CA-3: la insignia y las listas reflejan el cambio.
    ref
      ..invalidate(pendingOrdersCountProvider)
      ..invalidate(businessOrdersProvider);
  }
}

/// CA-6: abre la app de teléfono. Se reemplaza en las pruebas.
final phoneDialerProvider = Provider<Future<bool> Function(String phone)>(
  (_) =>
      (phone) => launchUrl(
        Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), '')),
      ),
);

/// CA-6: copiar al portapapeles.
Future<void> copyToClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));
