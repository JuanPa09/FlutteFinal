/// Desactiva el reintento automático de Riverpod 3 en un provider.
///
/// Por defecto Riverpod reintenta hasta 10 veces con espera creciente. Con un
/// `NotFoundFailure` o un error de validación eso solo retrasa el mensaje; la UI
/// ofrece un botón "Reintentar" explícito cuando tiene sentido.
Duration? noRetry(int retryCount, Object error) => null;
