import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/domain/repositories/orders_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockOrdersRepository extends Mock implements OrdersRepository {}

void registerOrdersFallbacks() {
  registerFallbackValue(const DeliveryDetails(phone: '', address: ''));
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
}) => OrderSummary(
  id: id,
  number: number,
  agentId: 'a1',
  agentName: 'Velas Aurora',
  businessName: 'Velas del Lago',
  createdAt: createdAt ?? DateTime.utc(2026, 12, 8, 16),
  total: total,
  currency: 'GTQ',
  status: status,
);

Order order({
  OrderSummary? summary,
  String? note = 'Tocar el timbre',
  String? fallbackContact = 'WhatsApp 5555-1234',
}) => Order(
  summary: summary ?? orderSummary(),
  items: const [lavanda],
  customerName: 'Ana Pérez',
  phone: '+502 5555-1234',
  address: 'Zona 10, Ciudad de Guatemala',
  note: note,
  fallbackContact: fallbackContact,
);
