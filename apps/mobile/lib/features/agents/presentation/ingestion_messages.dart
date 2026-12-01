// Textos de la spec 003 para los motivos de fallo (plan 003 §6.5 y §7.1).

/// Motivo por el que una fuente quedó Con error (CA-6, CA-7, CA-8).
String sourceFailureMessage(String? code) => switch (code) {
  'URL_NOT_ALLOWED' => 'Esta dirección no está permitida',
  'NOT_FOUND' => 'La página no existe',
  'FETCH_FAILED' => 'No pudimos descargar la página. Puede que no responda',
  'NO_CONTENT' => 'No pudimos leer contenido en esta página',
  'UNSUPPORTED_CONTENT' =>
    'La dirección no apunta a una página o documento legible',
  'PDF_UNREADABLE' => 'El PDF está dañado o protegido con contraseña',
  'PDF_TOO_MANY_PAGES' => 'El PDF tiene más de 100 páginas',
  'KNOWLEDGE_LIMIT' => 'La documentación del agente supera el máximo permitido',
  'TRANSCRIPTION_FAILED' => 'No pudimos leer el PDF escaneado',
  _ => 'No pudimos procesar esta fuente',
};

/// Motivo por el que el análisis del agente falló (CA-19).
String analysisFailureMessage(String? code) => switch (code) {
  'AI_NOT_CONFIGURED' =>
    'El servicio de inteligencia artificial no está configurado',
  'AI_UNAVAILABLE' => 'El servicio de inteligencia artificial no respondió',
  'ANALYSIS_REFUSED' => 'El servicio no pudo analizar esta documentación',
  'ANALYSIS_TOO_LARGE' =>
    'La documentación es demasiado extensa para analizarla',
  _ => 'No pudimos completar el análisis',
};
