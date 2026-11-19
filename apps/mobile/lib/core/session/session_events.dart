import 'dart:async';

/// Canal para avisar que la sesión expiró desde capas que no conocen la UI
/// (p. ej. el interceptor HTTP). El `SessionController` lo escucha (T14) → CA-12.
class SessionEvents {
  final _expired = StreamController<void>.broadcast();

  Stream<void> get onExpired => _expired.stream;

  void notifyExpired() {
    if (!_expired.isClosed) _expired.add(null);
  }

  Future<void> dispose() => _expired.close();
}
