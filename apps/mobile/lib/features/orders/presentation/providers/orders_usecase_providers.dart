import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/orders_data_providers.dart';
import '../../domain/usecases/business_orders_usecases.dart';
import '../../domain/usecases/orders_usecases.dart';

final listOrdersProvider = Provider(
  (ref) => ListOrders(ref.watch(ordersRepositoryProvider)),
);
final getOrderProvider = Provider(
  (ref) => GetOrder(ref.watch(ordersRepositoryProvider)),
);
final confirmProposalProvider = Provider(
  (ref) => ConfirmProposal(ref.watch(ordersRepositoryProvider)),
);
final discardProposalProvider = Provider(
  (ref) => DiscardProposal(ref.watch(ordersRepositoryProvider)),
);
final getDeliveryDefaultsProvider = Provider(
  (ref) => GetDeliveryDefaults(ref.watch(ordersRepositoryProvider)),
);

// Spec 009
final listBusinessOrdersProvider = Provider(
  (ref) => ListBusinessOrders(ref.watch(businessOrdersRepositoryProvider)),
);
final countPendingOrdersProvider = Provider(
  (ref) => CountPendingOrders(ref.watch(businessOrdersRepositoryProvider)),
);
final getBusinessOrderProvider = Provider(
  (ref) => GetBusinessOrder(ref.watch(businessOrdersRepositoryProvider)),
);
final advanceOrderProvider = Provider(
  (ref) => AdvanceOrder(ref.watch(businessOrdersRepositoryProvider)),
);
final cancelOrderProvider = Provider(
  (ref) => CancelOrder(ref.watch(businessOrdersRepositoryProvider)),
);
