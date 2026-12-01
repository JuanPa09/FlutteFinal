import '../../../core/errors/failure.dart';
import '../../../core/presentation/failure_messages.dart';
import '../domain/entities/catalog_entities.dart';

/// Textos de la spec 005.

/// CA-4
const emptyCatalogMessage =
    'Todavía no hay agentes disponibles. Vuelve pronto.';

/// CA-11, CA-14
const notAvailableMessage = 'Este agente no está disponible por ahora';

/// CA-8
String noResultsMessage(CatalogQuery query) => switch (query.text) {
  final text? => 'No encontramos agentes para «$text»',
  null => 'No encontramos agentes que tomen pedidos',
};

/// CA-11 y CA-18: un 404 significa que el agente ya no está disponible.
String catalogFailureMessage(Failure failure) => switch (failure) {
  NotFoundFailure() => notAvailableMessage,
  _ => failureMessage(failure),
};

/// CA-15
const emptyFavoritesMessage = 'Toca ♡ en un agente para guardarlo aquí.';

/// CA-14
const unavailableLabel = 'No disponible por ahora';

/// CA-18: el favorito no se guardó.
String favoriteFailureMessage(Failure failure) => switch (failure) {
  NotFoundFailure() => notAvailableMessage,
  NetworkFailure() =>
    'No pudimos guardar el favorito. Revisa tu conexión e inténtalo de nuevo',
  _ => failureMessage(failure),
};
