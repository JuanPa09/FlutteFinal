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
    _ => null,
  };
}

/// El código de error que corresponde a un campo del formulario de agente.
bool isNameTaken(Failure failure) =>
    failure is RejectedFailure && failure.code == 'AGENT_NAME_TAKEN';
