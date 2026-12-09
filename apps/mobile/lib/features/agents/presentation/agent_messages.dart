import '../../../core/errors/failure.dart';
import '../../../core/presentation/failure_messages.dart';

/// Textos de la spec 002 para los errores de agentes y fuentes.
/// Si el código no se conoce, se usa el mensaje general (o el del servidor).
String agentFailureMessage(Failure failure) => switch (failure) {
  NotFoundFailure() => 'Este agente ya no existe',
  RejectedFailure(:final code, :final details, :final message) =>
    _rejectedMessage(code, details) ?? message ?? failureMessage(failure),
  _ => failureMessage(failure),
};

String? _rejectedMessage(String code, Map<String, Object?> details) {
  final max = details['max'];
  final maxMb = details['maxMb'];
  return switch (code) {
    'AGENT_NAME_TAKEN' => 'Ya tienes un agente con ese nombre',
    'AGENT_LIMIT_REACHED' =>
      'Alcanzaste el máximo de ${max ?? 20} agentes. Elimina uno para crear otro',
    'AGENT_PUBLISHED' => 'Despublica el agente antes de eliminarlo',
    'SOURCE_LIMIT_REACHED' =>
      'Este agente alcanzó el máximo de ${max ?? 20} fuentes',
    'FILE_TOO_LARGE' => 'El archivo supera el máximo de ${maxMb ?? 20} MB',
    'UNSUPPORTED_FILE_TYPE' =>
      'Formato no permitido. Usa PDF, TXT, Markdown o CSV',
    'FILE_CONTENT_MISMATCH' =>
      'El contenido del archivo no corresponde a su formato',
    'EMPTY_FILE' => 'El archivo está vacío',
    'URL_NOT_ALLOWED' => 'Esta dirección no está permitida',
    'URL_ALREADY_ADDED' => 'Esta URL ya está agregada',
    // Spec 004
    'IMAGE_TOO_LARGE' => 'La imagen supera el máximo de ${maxMb ?? 5} MB',
    'UNSUPPORTED_IMAGE_TYPE' => 'Formato no permitido. Usa JPG, PNG o WebP',
    'IMAGE_UNREADABLE' => 'No pudimos leer esta imagen',
    'IMAGE_PICKER_UNAVAILABLE' =>
      'No pudimos abrir tus fotos. Revisa que DocAgents tenga permiso para verlas',
    'AGENT_NOT_PUBLISHABLE' => 'Todavía faltan requisitos para publicar',
    'LAST_READY_SOURCE' => 'Despublica el agente para quitar su última fuente',
    // Spec 011
    'LAST_PRODUCT' =>
      'No puedes retirar el último producto. Si ya no quieres vender, cambia el '
          'agente a Informativo.',
    'PRODUCT_NOT_FOUND' => 'Este producto ya no está en el catálogo',
    'PRODUCT_NOT_IN_DOCUMENT' =>
      'Este producto ya no está en tu documentación. Solo puedes descartar su '
          'corrección.',
    _ => null,
  };
}

/// El código de error que corresponde a un campo del formulario de agente.
bool isNameTaken(Failure failure) =>
    failure is RejectedFailure && failure.code == 'AGENT_NAME_TAKEN';

/// Spec 002 (CA-9) y 009 (CA-14): el aviso al eliminar, con los pedidos sin entregar.
String deleteAgentMessage(int undeliveredOrders) {
  const base =
      'Se eliminarán el agente y todas sus fuentes. '
      'Esta acción no se puede deshacer.';
  return switch (undeliveredOrders) {
    0 => base,
    1 => '$base\n\nTiene 1 pedido sin entregar; seguirá en Pedidos.',
    _ =>
      '$base\n\nTiene $undeliveredOrders pedidos sin entregar; seguirán en Pedidos.',
  };
}

/// Spec 009 (CA-2)
const agentOrdersTileTitle = 'Pedidos';
String agentOrdersTileSubtitle(int undeliveredOrders) =>
    switch (undeliveredOrders) {
      0 => 'Los pedidos que llegan por el chat',
      1 => '1 pedido sin entregar',
      _ => '$undeliveredOrders pedidos sin entregar',
    };
