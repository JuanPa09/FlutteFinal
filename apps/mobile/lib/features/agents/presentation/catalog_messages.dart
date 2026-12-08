// Textos de la spec 011 (corrección del catálogo).

import '../domain/entities/catalog.dart';

/// CA-9
String duplicatesBanner(int count) => count == 1
    ? '1 producto aparece con precios distintos en tu documentación. Elige su '
          'precio; mientras tanto, el agente no lo da.'
    : '$count productos aparecen con precios distintos en tu documentación. '
          'Elige su precio; mientras tanto, el agente no lo da.';

/// CA-13
String conflictsBanner(int count) => count == 1
    ? 'Cambió en tu documentación el precio de 1 producto que corregiste.'
    : 'Cambió en tu documentación el precio de $count productos que corregiste.';

/// CA-14
String waitingBanner(int count) => count == 1
    ? '1 corrección es de un producto que ya no está en tu documentación.'
    : '$count correcciones son de productos que ya no están en tu documentación.';

/// CA-14
String waitingMessage(String name) =>
    'Ya no encontramos «$name» en tu documentación. Si vuelve a aparecer, se '
    'aplica de nuevo.';

const correctedLabel = 'Precio corregido';
const withdrawnLabel = 'Retirado';
const pendingPriceLabel = 'Por confirmar';
const discardPriceTitle = '¿Descartar el cambio?';
const discardPriceMessage = 'El precio que escribiste no se guardará.';

/// CA-9, CA-13, CA-14: resumen de lo pendiente en "Lo que aprendió el agente".
String catalogReviewNotice(CatalogReview review) {
  final parts = [
    if (review.duplicates > 0)
      review.duplicates == 1
          ? '1 producto con precios distintos'
          : '${review.duplicates} productos con precios distintos',
    if (review.conflicts > 0)
      review.conflicts == 1
          ? '1 precio que cambió en tu documentación'
          : '${review.conflicts} precios que cambiaron en tu documentación',
    if (review.waiting > 0)
      review.waiting == 1
          ? '1 corrección en espera'
          : '${review.waiting} correcciones en espera',
  ];
  return 'Revisa tu catálogo: ${parts.join(', ')}.';
}
