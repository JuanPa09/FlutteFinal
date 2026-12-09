import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/domain/repositories/business_orders_repository.dart';
import 'package:docagents/features/orders/domain/repositories/orders_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockOrdersRepository extends Mock implements OrdersRepository {}

/// Spec 009
class MockBusinessOrdersRepository extends Mock
    implements BusinessOrdersRepository {}

void registerOrdersFallbacks() {
  registerFallbackValue(const DeliveryDetails(phone: '', address: ''));
  registerFallbackValue(const OrderFilter());
  registerFallbackValue(OrderStatus.pending);
}

const lavanda = OrderLine(
  name: 'Vela de lavanda',
  quantity: 2,
  unitPrice: '45.00',
  subtotal: '90.00',
);

OrderProposal proposal({
  String id = 'p1',
  ProposalStatus status = ProposalStatus.open,
  List<OrderLine> items = const [lavanda],
  String total = '90.00',
  String? changeNote,
  String? orderId,
  String? orderNumber,
  bool test = false,
}) => OrderProposal(
  id: id,
  status: status,
  items: items,
  currency: 'GTQ',
  total: total,
  expiresAt: DateTime.utc(2026, 12, 9, 18),
  changeNote: changeNote,
  orderId: orderId,
  orderNumber: orderNumber,
  test: test,
);

OrderSummary orderSummary({
  String id = 'o1',
  String number = 'P-000001',
  OrderStatus status = OrderStatus.pending,
  String total = '90.00',
  DateTime? createdAt,
  String? customerName,
  String? agentId = 'a1',
  String agentName = 'Velas Aurora',
}) => OrderSummary(
  id: id,
  number: number,
  agentId: agentId,
  agentName: agentName,
  businessName: 'Velas del Lago',
  createdAt: createdAt ?? DateTime.utc(2026, 12, 8, 16),
  total: total,
  currency: 'GTQ',
  status: status,
  customerName: customerName,
);

Order order({
  OrderSummary? summary,
  String? note = 'Tocar el timbre',
  String? fallbackContact = 'WhatsApp 5555-1234',
  List<OrderStatusChange>? history,
  String? cancelReason,
}) => Order(
  summary: summary ?? orderSummary(),
  items: const [lavanda],
  customerName: 'Ana Pérez',
  phone: '+502 5555-1234',
  address: 'Zona 10, Ciudad de Guatemala',
  note: note,
  fallbackContact: fallbackContact,
  history:
      history ??
      [
        OrderStatusChange(
          status: OrderStatus.pending,
          at: DateTime.utc(2026, 12, 8, 16),
        ),
      ],
  cancelReason: cancelReason,
);

/// Spec 009: un pedido del admin en [status], con el historial que le corresponde.
Order businessOrder({
  String id = 'o1',
  String number = 'P-000001',
  OrderStatus status = OrderStatus.pending,
  String? cancelReason,
}) {
  const flow = [
    OrderStatus.pending,
    OrderStatus.confirmed,
    OrderStatus.shipped,
    OrderStatus.delivered,
  ];
  final reached = status == OrderStatus.cancelled
      ? [OrderStatus.pending, OrderStatus.cancelled]
      : flow.sublist(0, flow.indexOf(status) + 1);
  return order(
    summary: orderSummary(
      id: id,
      number: number,
      status: status,
      customerName: 'Ana Pérez',
    ),
    fallbackContact: null,
    cancelReason: cancelReason,
    history: [
      for (final (i, s) in reached.indexed)
        OrderStatusChange(status: s, at: DateTime.utc(2026, 12, 8, 16 + i)),
    ],
  );
}
