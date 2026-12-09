import 'package:dio/dio.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../../domain/entities/order_entities.dart';
import '../models/order_dtos.dart';

/// Llamadas HTTP a `/orders/*` (plan 008 §5). Los errores son `Failure`; al confirmar, los
/// rechazos sobre la propuesta llegan como [ProposalOutdated] con la propuesta actualizada.
class OrdersRemoteDataSource {
  OrdersRemoteDataSource(this._dio);

  final Dio _dio;

  static const _outdatedCodes = {
    'PROPOSAL_CHANGED',
    'PROPOSAL_CLOSED',
    'AGENT_NOT_TAKING_ORDERS',
    'PENDING_LIMIT',
  };

  Future<OrdersPage> listOrders({String? before}) => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/orders',
      queryParameters: {'before': ?before},
    );
    return OrdersPageDto.fromJson(_body(response)).toDomain();
  });

  Future<Order> getOrder(String id) => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/orders/${Uri.encodeComponent(id)}',
    );
    return OrderDto.fromJson(_body(response)).toDomain();
  });

  Future<Order> confirm(String proposalId, DeliveryDetails delivery) =>
      _guard(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/orders',
          data: {
            'proposalId': proposalId,
            'phone': delivery.phone,
            'address': delivery.address,
            'note': ?delivery.note,
          },
        );
        return OrderDto.fromJson(_body(response)).toDomain();
      });

  Future<OrderProposal> discard(String proposalId) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/orders/proposals/${Uri.encodeComponent(proposalId)}/discard',
    );
    return OrderProposalDto.fromJson(_body(response)).toDomain();
  });

  Future<DeliveryDefaults> deliveryDefaults() => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/orders/delivery-defaults',
    );
    final body = _body(response);
    return DeliveryDefaults(
      phone: body['phone'] as String?,
      address: body['address'] as String?,
    );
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
        :final code,
        :final message,
        :final details,
      ) when _outdatedCodes.contains(code)) {
        throw ProposalOutdated(
          code: code,
          message: message ?? 'Esta propuesta ya no se puede confirmar.',
          proposal: switch (details['proposal']) {
            final Map<String, dynamic> json => OrderProposalDto.fromJson(
              json,
            ).toDomain(),
            _ => null,
          },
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
