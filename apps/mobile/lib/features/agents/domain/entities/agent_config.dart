import 'package:freezed_annotation/freezed_annotation.dart';

part 'agent_config.freezed.dart';

/// Spec 004, CA-3: Profesional (predeterminado), Cercano, Breve y directo.
enum AgentTone { professional, friendly, concise }

/// RN-4.2: los mismos límites que valida el servidor.
abstract final class AgentConfigLimits {
  static const welcomeMessage = 300;
  static const extraInstructions = 1000;
  static const suggestedQuestions = 4;
  static const questionLength = 100;
  static const fallbackContact = 200;

  /// CA-9
  static const maxAvatarBytes = 5 * 1024 * 1024;
  static const maxAvatarMb = 5;
}

/// Comportamiento del agente tal como lo guardó el admin (RN-4.2).
@freezed
abstract class AgentConfig with _$AgentConfig {
  const factory AgentConfig({
    /// La que se usa si [welcomeMessage] es null (CA-2). La calcula el servidor con el nombre.
    required String defaultWelcomeMessage,
    String? welcomeMessage,
    @Default(AgentTone.professional) AgentTone tone,

    /// Nunca se muestra a los consumidores (CA-21).
    String? extraInstructions,
    @Default([]) List<String> suggestedQuestions,
    String? fallbackContact,
  }) = _AgentConfig;

  const AgentConfig._();

  /// Respuestas anteriores a la spec 004, sin configuración.
  static const empty = AgentConfig(defaultWelcomeMessage: '');

  /// CA-2, CA-11: la bienvenida que verá el consumidor.
  String get effectiveWelcome => welcomeMessage ?? defaultWelcomeMessage;

  /// Lo que el formulario edita, listo para guardar.
  AgentConfigInput toInput() => AgentConfigInput(
    welcomeMessage: welcomeMessage,
    tone: tone,
    extraInstructions: extraInstructions,
    suggestedQuestions: suggestedQuestions,
    fallbackContact: fallbackContact,
  );
}

/// Lo que se envía al guardar (CA-7): reemplaza toda la configuración.
@freezed
abstract class AgentConfigInput with _$AgentConfigInput {
  const factory AgentConfigInput({
    String? welcomeMessage,
    @Default(AgentTone.professional) AgentTone tone,
    String? extraInstructions,
    @Default([]) List<String> suggestedQuestions,
    String? fallbackContact,
  }) = _AgentConfigInput;
}
