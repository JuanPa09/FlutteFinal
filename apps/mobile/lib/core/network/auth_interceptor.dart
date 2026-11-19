import 'dart:async';

import 'package:dio/dio.dart';

import '../errors/failure.dart';
import '../session/session_events.dart';
import 'access_token_holder.dart';
import 'request_flags.dart';

/// Renueva la sesión con el servidor y deja el nuevo access token en el holder.
/// Lanza `SessionExpiredFailure` si la sesión ya no es válida.
typedef SessionRefresher = Future<void> Function();

enum _RefreshResult { refreshed, expired, unreachable }

/// Agrega `Authorization: Bearer` y, ante un 401 en una ruta protegida,
/// renueva la sesión UNA vez y reintenta la petición (plan 001 §6.4).
///
/// Si varias peticiones reciben 401 a la vez, comparten una sola renovación (candado).
/// Si la renovación falla porque la sesión expiró, avisa por [SessionEvents] (CA-12).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required AccessTokenHolder tokens,
    required SessionRefresher refreshSession,
    required SessionEvents events,
  }) : _dio = dio,
       _tokens = tokens,
       _refreshSession = refreshSession,
       _events = events;

  static const String _retriedFlag = 'authRetried';

  final Dio _dio;
  final AccessTokenHolder _tokens;
  final SessionRefresher _refreshSession;
  final SessionEvents _events;

  /// Renovación en curso, compartida por todas las peticiones que esperan.
  Future<_RefreshResult>? _inFlightRefresh;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokens.token;
    if (!_isPublic(options) && token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final shouldTryRefresh =
        err.response?.statusCode == 401 &&
        !_isPublic(request) &&
        request.extra[_retriedFlag] != true;
    if (!shouldTryRefresh) return handler.next(err);

    // Si otra petición ya renovó el token mientras esta viajaba, basta con reintentar.
    final sentToken = request.headers['Authorization'];
    final currentToken = _tokens.token;
    final alreadyRefreshed =
        currentToken != null && sentToken != 'Bearer $currentToken';

    if (!alreadyRefreshed) {
      switch (await _refreshOnce()) {
        case _RefreshResult.refreshed:
          break;
        case _RefreshResult.expired:
          return handler.next(err);
        case _RefreshResult.unreachable:
          return handler.next(
            DioException.connectionError(
              requestOptions: request,
              reason: 'No se pudo renovar la sesión',
            ),
          );
      }
    }

    try {
      request.extra[_retriedFlag] = true;
      handler.resolve(await _dio.fetch<Object?>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<_RefreshResult> _refreshOnce() {
    return _inFlightRefresh ??= _refresh().whenComplete(
      () => _inFlightRefresh = null,
    );
  }

  Future<_RefreshResult> _refresh() async {
    try {
      await _refreshSession();
      return _RefreshResult.refreshed;
    } on SessionExpiredFailure {
      _events.notifyExpired();
      return _RefreshResult.expired;
    } on NetworkFailure {
      // Sin red no se puede saber si la sesión sigue viva: no se cierra.
      return _RefreshResult.unreachable;
    } on Object {
      _events.notifyExpired();
      return _RefreshResult.expired;
    }
  }

  bool _isPublic(RequestOptions options) =>
      options.extra[RequestFlags.skipAuth] == true;
}
