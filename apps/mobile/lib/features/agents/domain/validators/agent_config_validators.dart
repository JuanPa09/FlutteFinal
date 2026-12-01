import '../entities/agent_config.dart';

/// Reglas del formulario "Comportamiento" (RN-4.2, CA-5, CA-6). Son las mismas del
/// servidor, que sigue siendo la autoridad. Devuelven el mensaje de error o null.
abstract final class AgentConfigValidators {
  static const welcomeTooLong =
      'El mensaje de bienvenida puede tener hasta 300 caracteres';
  static const instructionsTooLong =
      'Las instrucciones pueden tener hasta 1.000 caracteres';
  static const contactTooLong = 'El contacto puede tener hasta 200 caracteres';
  static const questionLength =
      'Cada pregunta debe tener entre 1 y 100 caracteres';
  static const tooManyQuestions = 'Puedes agregar hasta 4 preguntas sugeridas';
  static const repeatedQuestion = 'Las preguntas sugeridas no pueden repetirse';

  static String? welcomeMessage(String? value) =>
      _maxLength(value, AgentConfigLimits.welcomeMessage, welcomeTooLong);

  static String? extraInstructions(String? value) => _maxLength(
    value,
    AgentConfigLimits.extraInstructions,
    instructionsTooLong,
  );

  static String? fallbackContact(String? value) =>
      _maxLength(value, AgentConfigLimits.fallbackContact, contactTooLong);

  /// CA-5: una pregunta, sin espacios alrededor.
  static String? question(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty || text.length > AgentConfigLimits.questionLength
        ? questionLength
        : null;
  }

  /// CA-5: la lista completa (cantidad, cada una y repetidas sin distinguir mayúsculas).
  static String? questions(List<String> values) {
    if (values.length > AgentConfigLimits.suggestedQuestions) {
      return tooManyQuestions;
    }
    for (final value in values) {
      if (question(value) case final error?) return error;
    }
    final keys = values.map((q) => q.trim().toLowerCase()).toSet();
    return keys.length < values.length ? repeatedQuestion : null;
  }

  /// CA-5: si [candidate] repite una de [others] (al agregar o editar una pregunta).
  static bool isRepeated(String candidate, Iterable<String> others) {
    final key = candidate.trim().toLowerCase();
    return others.any((q) => q.trim().toLowerCase() == key);
  }

  /// Todos los errores del formulario por campo, con las claves que usa el servidor.
  static Map<String, List<String>> validate(AgentConfigInput input) => {
    if (welcomeMessage(input.welcomeMessage) case final e?)
      'welcomeMessage': [e],
    if (extraInstructions(input.extraInstructions) case final e?)
      'extraInstructions': [e],
    if (questions(input.suggestedQuestions) case final e?)
      'suggestedQuestions': [e],
    if (fallbackContact(input.fallbackContact) case final e?)
      'fallbackContact': [e],
  };

  static String? _maxLength(String? value, int max, String message) =>
      (value?.trim().length ?? 0) > max ? message : null;
}
