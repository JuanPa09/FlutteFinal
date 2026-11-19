/// Marcas que se adjuntan a `RequestOptions.extra`.
abstract final class RequestFlags {
  /// La petición no lleva access token y un 401 NO dispara renovación de sesión
  /// (login, registro y refresh). Lo usa el `AuthInterceptor` (T13).
  static const String skipAuth = 'skipAuth';

  static const Map<String, Object> public = {skipAuth: true};
}
