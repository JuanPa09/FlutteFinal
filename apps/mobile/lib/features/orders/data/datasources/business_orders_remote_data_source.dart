import 'package:dio/dio.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../../domain/entities/order_entities.dart';
import '../models/order_dtos.dart';

/// Llamadas HTTP a `/business/orders/*` (plan 009 §5.1). Los errores son `Failure`; si el
/// pedido ya cambió de estado, llega [OrderStatusChanged] con el pedido actual.
class BusinessOrdersRemoteDataSource {
  BusinessOrdersRemoteDataSource(this._dio);

  final Dio _dio;

  static String _path(String id) =>
      '/business/orders/${Uri.encodeComponent(id)}';

  Future<OrdersPage> listOrders({
    OrderFilter filter = const OrderFilter(),
    String? before,
  }) => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/business/orders',
      queryParameters: {
        'status': ?filter.status?.name,
        'agentId': ?filter.agentId,
        'before': ?before,
      },
    );
    return OrdersPageDto.fromJson(_body(response)).toDomain();
  });

  Future<int> pendingCount() => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/business/orders/pending-count',
    );
    return switch (_body(response)['pending']) {
      final int pending => pending,
      _ => throw const FormatException('Conteo de pendientes inválido'),
    };
  });

  Future<Order> getOrder(String id) => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(_path(id));
    return OrderDto.fromJson(_body(response)).toDomain();
  });

  Future<Order> advance(String id, OrderStatus from) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${_path(id)}/advance',
      data: {'from': from.name},
    );
    return OrderDto.fromJson(_body(response)).toDomain();
  });

  Future<Order> cancel(String id, OrderStatus from, String reason) =>
      _guard(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          '${_path(id)}/cancel',
          data: {'from': from.name, 'reason': reason},
        );
        return OrderDto.fromJson(_body(response)).toDomain();
      });

  static Map<String, dynamic> _body(Response<Map<String, dynamic>> response) =>
      response.data ??
      (throw const Failure.unknown(message: 'Respuesta vacía del servidor'));

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      final failure = mapDioException(e);
      if (failure case RejectedFailure(
        code: 'ORDER_STATUS_CHANGED',
        :final message,
        :final details,
      ) when details['order'] is Map<String, dynamic>) {
        throw OrderStatusChanged(
          message: message ?? 'Este pedido ya cambió de estado.',
          order: OrderDto.fromJson(
            details['order'] as Map<String, dynamic>,
          ).toDomain(),
        );
      }
      throw failure;
    } on Failure {
      rethrow;
    } on FormatException catch (e) {
      throw Failure.unknown(message: e.message);
    }
  }
}
