import '../domain/entities/agent_config.dart';

/// Textos de la pantalla "Comportamiento" (spec 004, CA-3, CA-4).

String agentToneLabel(AgentTone tone) => switch (tone) {
  AgentTone.professional => 'Profesional',
  AgentTone.friendly => 'Cercano',
  AgentTone.concise => 'Breve y directo',
};

/// CA-3: un ejemplo corto de cómo responde con cada tono.
String agentToneExample(AgentTone tone) => switch (tone) {
  AgentTone.professional =>
    '«Con gusto le ayudo. El jabón de avena cuesta Q 25,00 y es ideal para piel sensible.»',
  AgentTone.friendly =>
    '«¡Claro! El jabón de avena cuesta Q 25,00 y te va a encantar si tienes la piel sensible.»',
  AgentTone.concise => '«Jabón de avena: Q 25,00. Ideal para piel sensible.»',
};

/// CA-4 (RN-4.3)
const instructionsNotice =
    'Estas instrucciones orientan al agente, pero no cambian las reglas de '
    'DocAgents: no puede inventar información ni precios, ni crear pedidos sin '
    'que el cliente los confirme. No escribas datos privados aquí: el agente '
    'podría repetirlos.';

/// Resumen en una línea para el detalle del agente.
String behaviorSummary(AgentConfig config) {
  final count = config.suggestedQuestions.length;
  final questions = switch (count) {
    0 => 'sin preguntas sugeridas',
    1 => '1 pregunta sugerida',
    _ => '$count preguntas sugeridas',
  };
  return 'Tono ${agentToneLabel(config.tone).toLowerCase()} · $questions';
}
