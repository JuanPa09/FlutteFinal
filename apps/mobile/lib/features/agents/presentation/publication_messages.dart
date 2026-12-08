import '../domain/entities/publication.dart';

/// Textos de la publicación (spec 004, CA-13 a CA-19).

/// CA-13: nombre de cada requisito.
String requirementLabel(RequirementKey key) => switch (key) {
  RequirementKey.description => 'Descripción',
  RequirementKey.knowledge => 'Conocimiento listo',
  RequirementKey.idle => 'Sin procesos en curso',
  RequirementKey.currency => 'Moneda de los precios',
  RequirementKey.unknown => 'Otro requisito',
};

/// CA-13: por qué no se cumple.
String requirementReasonMessage(RequirementReason reason) => switch (reason) {
  RequirementReason.descriptionMissing =>
    'Agrega una descripción: es lo que los clientes leen en el catálogo.',
  RequirementReason.noReadySources =>
    'Agrega al menos una fuente que se pueda leer.',
  RequirementReason.analysisFailed =>
    'El análisis de la documentación no se pudo completar.',
  RequirementReason.analysisMissing =>
    'Todavía no se analizó la documentación.',
  RequirementReason.processing =>
    'Espera a que termine de procesarse la documentación.',
  RequirementReason.currencyMissing => 'Elige la moneda de los precios.',
  RequirementReason.unknown => 'Revisa este requisito más tarde.',
};

/// CA-19, RN-4.8
String attentionMessage(AttentionReason reason) => switch (reason) {
  AttentionReason.analysisFailed =>
    'El último análisis falló. El agente responde con lo que aprendió antes.',
  AttentionReason.noReadySources =>
    'No le quedan fuentes que se puedan leer. El agente responde con lo que '
        'aprendió antes.',
  AttentionReason.currencyMissing =>
    'Elige la moneda de los precios para que el catálogo se muestre bien.',
  AttentionReason.catalogReview =>
    'Hay productos con precios por revisar en el catálogo. Mientras tanto, el '
        'agente no da el precio de los repetidos.',
  AttentionReason.noProductsOffered =>
    'Todos los productos están retirados. Vuelve a ofrecer alguno o cambia el '
        'agente a Informativo.',
  AttentionReason.unknown => 'Revisa la configuración del agente.',
};

/// CA-15
String failedSourcesWarning(int count) => count == 1
    ? '1 fuente con error no forma parte del conocimiento del agente.'
    : '$count fuentes con error no forman parte del conocimiento del agente.';

/// CA-15
String pendingMcpWarning(int count) => count == 1
    ? 'Se publicará sin conectarse al servidor MCP detectado (pendiente de '
          'aprobación).'
    : 'Se publicará sin conectarse a los $count servidores MCP detectados '
          '(pendientes de aprobación).';

/// Spec 011 (P5): no bloquea publicar.
String catalogReviewWarning(int count) => count == 1
    ? '1 producto del catálogo tiene el precio por revisar.'
    : '$count productos del catálogo tienen el precio por revisar.';

/// CA-16
String publishMessage(String name) =>
    'Los consumidores podrán encontrar a $name y conversar con él.';

/// CA-17 (RN-4.7)
String unpublishMessage(String name) =>
    '$name dejará de aparecer en el catálogo y no responderá mensajes nuevos. '
    'Las conversaciones y los pedidos se conservan.';
