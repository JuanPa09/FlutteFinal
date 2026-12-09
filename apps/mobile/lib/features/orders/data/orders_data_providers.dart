import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/repositories/orders_repository.dart';
import 'datasources/orders_remote_data_source.dart';
import 'repositories/orders_repository_impl.dart';

final ordersRemoteDataSourceProvider = Provider<OrdersRemoteDataSource>(
  (ref) => OrdersRemoteDataSource(ref.watch(dioProvider)),
);

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepositoryImpl(ref.watch(ordersRemoteDataSourceProvider)),
);
