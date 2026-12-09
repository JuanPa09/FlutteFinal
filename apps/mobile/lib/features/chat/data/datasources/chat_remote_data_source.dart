import 'package:dio/dio.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../../../../core/network/sse_client.dart';
import '../../../orders/data/models/order_dtos.dart';
import '../../domain/entities/chat_entities.dart';
import '../models/chat_dtos.dart';

/// Llamadas HTTP del chat (plan 006 §4).
class ChatRemoteDataSource {
  ChatRemoteDataSource(this._dio);

  final Dio _dio;

  static String _id(String value) => Uri.encodeComponent(value);

  Future<List<ConversationSummaryDto>> listConversations() => _guard(() async {
    final response = await _dio.get<List<dynamic>>('/chat/conversations');
    return (response.data ?? const [])
        .cast<Map<String, dynamic>>()
        .map(ConversationSummaryDto.fromJson)
        .toList();
  });

  Future<ChatThreadDto> getThread(String agentId, {String? before}) =>
      _guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/chat/conversations/${_id(agentId)}',
          queryParameters: {'before': ?before},
        );
        return ChatThreadDto.fromJson(
          response.data ??
              (throw const Failure.unknown(message: 'Respuesta vacía')),
        );
      });

  Stream<ReplyEvent> sendMessage(
    String agentId, {
    required String clientMessageId,
    required String text,
  }) => _events(
    openSse(
      _dio,
      '/chat/conversations/${_id(agentId)}/messages',
      method: 'POST',
      body: {'clientMessageId': clientMessageId, 'text': text},
    ),
  );

  Stream<ReplyEvent> resumeReply(String messageId) =>
      _events(openSse(_dio, '/chat/messages/${_id(messageId)}/stream'));

  Future<ChatMessageDto> stopReply(String messageId) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/chat/messages/${_id(messageId)}/stop',
    );
    return ChatMessageDto.fromJson(
      response.data ??
          (throw const Failure.unknown(message: 'Respuesta vacía')),
    );
  });

  Stream<ReplyEvent> retryReply(String messageId) => _events(
    openSse(_dio, '/chat/messages/${_id(messageId)}/retry', method: 'POST'),
  );

  Future<void> restartConversation(String agentId) =>
      _guard(() => _dio.delete<void>('/chat/conversations/${_id(agentId)}'));

  Stream<ReplyEvent> testChat(String agentId, List<ChatTurn> turns) => _events(
    openSse(
      _dio,
      '/agents/${_id(agentId)}/test-chat',
      method: 'POST',
      body: {
        'messages': [
          for (final turn in turns)
            {
              'role': turn.role == ChatRole.user ? 'user' : 'assistant',
              'text': turn.text,
            },
        ],
      },
    ),
  );

  /// Traduce los eventos SSE y convierte cualquier error en `Failure`. Un corte a mitad
  /// de la respuesta es un error de conexión (CA-7).
  Stream<ReplyEvent> _events(Stream<SseEvent> events) async* {
    try {
      await for (final event in events) {
        final mapped = _toReplyEvent(event);
        if (mapped != null) yield mapped;
      }
    } on DioException catch (e) {
      throw mapDioException(e);
    } on Failure {
      rethrow;
    } on Object {
      throw const Failure.network();
    }
  }

  static ReplyEvent? _toReplyEvent(SseEvent event) {
    final data = event.data;
    if (data is! Map<String, dynamic>) return null;
    try {
      return switch (event.event) {
        'message' => MessageSaved(ChatMessageDto.fromJson(data).toDomain()),
        'reply' => ReplyStarted(ChatMessageDto.fromJson(data).toDomain()),
        'snapshot' => ReplySnapshot(data['text'] as String? ?? ''),
        'delta' => ReplyDelta(data['text'] as String? ?? ''),
        // Spec 007: un estado desconocido se trata como "escribiendo".
        'activity' => ReplyActivity(searching: data['state'] == 'searching'),
        // Spec 008, CA-2
        'proposal' => ReplyProposal(OrderProposalDto.fromJson(data).toDomain()),
        'done' => ReplyDone(_doneMessage(data)),
        'error' => ReplyFailed(
          code: data['code'] as String? ?? 'AI_ERROR',
          message:
              data['message'] as String? ??
              'No pudimos generar la respuesta. Inténtalo de nuevo en unos minutos.',
          reply: switch (data['reply']) {
            final Map<String, dynamic> reply => ChatMessageDto.fromJson(
              reply,
            ).toDomain(),
            _ => null,
          },
        ),
        _ => null,
      };
    } on Object catch (e) {
      throw Failure.unknown(message: 'Evento inválido: $e');
    }
  }

  /// En la prueba del admin, `done` trae solo `{ status, text }` (no hay nada guardado).
  static ChatMessage _doneMessage(Map<String, dynamic> data) =>
      data.containsKey('id')
      ? ChatMessageDto.fromJson(data).toDomain()
      : ChatMessage(
          id: '',
          role: ChatRole.assistant,
          text: data['text'] as String? ?? '',
          status: data['status'] == 'stopped'
              ? MessageStatus.stopped
              : MessageStatus.complete,
          createdAt: DateTime.now(),
        );

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw mapDioException(e);
    } on Failure {
      rethrow;
    } on Object catch (e) {
      throw Failure.unknown(message: 'Respuesta inválida: $e');
    }
  }
}
