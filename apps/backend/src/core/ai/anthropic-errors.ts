import Anthropic from '@anthropic-ai/sdk';

/**
 * Clasificación de los errores del SDK de Claude, compartida por el análisis (spec 003) y el
 * chat (spec 006, plan §6.1). Cada módulo la traduce a sus propios códigos.
 *
 * - `not_configured`: faltan credenciales o no son válidas.
 * - `unavailable`: transitorio (límite de uso, sobrecarga, red); se puede reintentar.
 * - `error`: cualquier otro error de la API, que no se arregla reintentando.
 * - `unknown`: no viene del SDK.
 */
export type AnthropicErrorKind =
  'not_configured' | 'unavailable' | 'error' | 'unknown';

export interface ClassifiedAnthropicError {
  kind: AnthropicErrorKind;
  retryable: boolean;
  status?: number;
  message: string;
}

/** De la clase más específica a la más general. */
export function classifyAnthropicError(
  error: unknown,
): ClassifiedAnthropicError {
  const message = (error as Error | undefined)?.message ?? String(error);
  if (
    error instanceof Anthropic.AuthenticationError ||
    error instanceof Anthropic.PermissionDeniedError
  ) {
    return { kind: 'not_configured', retryable: false, message };
  }
  if (
    error instanceof Anthropic.RateLimitError ||
    error instanceof Anthropic.InternalServerError ||
    error instanceof Anthropic.APIConnectionError
  ) {
    return { kind: 'unavailable', retryable: true, message };
  }
  if (error instanceof Anthropic.APIError) {
    // 529 (sobrecarga) también es transitorio; el resto de 4xx no se arregla reintentando.
    const status = typeof error.status === 'number' ? error.status : undefined;
    const retryable = status !== undefined && status >= 500;
    return {
      kind: retryable ? 'unavailable' : 'error',
      retryable,
      status,
      message,
    };
  }
  if (error instanceof Anthropic.AnthropicError) {
    // p. ej. faltan credenciales al construir/usar el cliente
    return { kind: 'not_configured', retryable: false, message };
  }
  return { kind: 'unknown', retryable: false, message };
}

/**
 * Crea el cliente. Sin apiKey explícita, el SDK busca ANTHROPIC_API_KEY,
 * ANTHROPIC_AUTH_TOKEN o un perfil de `ant auth login`. Lanza un error del SDK si no hay.
 */
export function createAnthropicClient(apiKey: string | undefined): Anthropic {
  return new Anthropic(apiKey ? { apiKey } : {});
}
