import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/orders_data_providers.dart';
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
