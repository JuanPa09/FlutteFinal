/// Guarda el access token SOLO en memoria (plan 001 §6.4).
/// El refresh token vive en almacenamiento seguro.
class AccessTokenHolder {
  String? token;

  void clear() => token = null;
}
