/// Permite cancelar una subida en curso (p. ej. al eliminar el agente).
/// Dart puro; la capa de datos lo conecta con el mecanismo de su cliente HTTP.
class UploadCancellation {
  final List<void Function()> _listeners = [];
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final listener in List.of(_listeners)) {
      listener();
    }
    _listeners.clear();
  }

  void onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
  }
}

/// Se lanza cuando una subida se cancela a propósito (no es un error para el usuario).
class UploadCancelled implements Exception {
  const UploadCancelled();
}
