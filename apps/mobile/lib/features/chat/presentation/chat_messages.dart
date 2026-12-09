import '../../../core/errors/failure.dart';
import '../../../core/presentation/failure_messages.dart';

/// Textos del chat (spec 006).

const typingLabel = 'Escribiendo…';

/// Spec 007, CA-9: sin detalles de lo que busca.
const catalogSearchLabel = 'Consultando el catálogo…';
const stoppedLabel = 'Respuesta detenida'; // CA-5
const notSentLabel = 'No enviado'; // CA-7
const retryLabel = 'Reintentar';

/// CA-22, CA-23
const chatNotAvailableMessage = 'Este agente no está disponible por ahora';

/// CA-19
const emptyConversationsMessage =
    'Todavía no tienes conversaciones. Explora los agentes y empieza una.';

/// CA-24
const dailyLimitMessage =
    'Llegaste al límite de mensajes de hoy. Vuelve mañana.';

/// RN-6.4
const replyInProgressMessage = 'Espera a que termine la respuesta anterior';

/// CA-7: cuando el servidor no dio un motivo.
const replyFailedMessage =
    'No pudimos generar la respuesta. Inténtalo de nuevo en unos minutos.';

/// CA-26
const testChatNotice = 'Conversación de prueba: no se guarda';

/// CA-27
const noKnowledgeMessage =
    'Tu agente todavía no tiene conocimiento. Agrega fuentes y espera a que '
    'termine el análisis.';

/// CA-20
const restartTitle = 'Reiniciar conversación';
const restartMessage =
    'Se borrarán todos los mensajes de esta conversación y no se podrán '
    'recuperar. El agente empezará sin recordar nada.';

/// Motivo de un error del chat, para mostrar junto al mensaje o en un aviso.
String chatFailureMessage(Object error) => switch (error) {
  NotFoundFailure() => chatNotAvailableMessage,
  RejectedFailure(code: 'DAILY_LIMIT_REACHED') => dailyLimitMessage,
  RejectedFailure(code: 'REPLY_IN_PROGRESS') => replyInProgressMessage,
  RejectedFailure(code: 'NO_KNOWLEDGE') => noKnowledgeMessage,
  RejectedFailure(:final message?) => message,
  ValidationFailure() => 'El mensaje debe tener entre 1 y 2.000 caracteres',
  final Failure failure => failureMessage(failure),
  _ => replyFailedMessage,
};
