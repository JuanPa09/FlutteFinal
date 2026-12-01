import { Transform } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayUnique,
  IsArray,
  IsIn,
  IsOptional,
  IsString,
  Length,
  MaxLength,
} from 'class-validator';
import type { AgentTone } from '../../generated/prisma/client.js';

/** RN-4.2: límites de la configuración. La app usa los mismos. */
export const CONFIG_LIMITS = {
  welcomeMessage: 300,
  extraInstructions: 1000,
  suggestedQuestions: 4,
  questionLength: 100,
  fallbackContact: 200,
} as const;

export const AGENT_TONES: readonly AgentTone[] = [
  'PROFESSIONAL',
  'FRIENDLY',
  'CONCISE',
];

/** RN-4.2: sin espacios alrededor; un texto vacío cuenta como "no escrito". */
const trimToNull = ({ value }: { value: unknown }) => {
  if (typeof value !== 'string') return value;
  const trimmed = value.trim();
  return trimmed === '' ? null : trimmed;
};

const trimEach = ({ value }: { value: unknown }) =>
  Array.isArray(value)
    ? value.map((item) => (typeof item === 'string' ? item.trim() : item))
    : value;

/**
 * `PUT /agents/:id/config` reemplaza toda la configuración (plan 004 §5):
 * un campo de texto que no se envía queda en null.
 */
export class UpdateAgentConfigDto {
  @IsOptional()
  @Transform(trimToNull)
  @IsString({ message: 'El mensaje de bienvenida debe ser texto' })
  @MaxLength(CONFIG_LIMITS.welcomeMessage, {
    message: 'El mensaje de bienvenida puede tener hasta 300 caracteres',
  })
  welcomeMessage?: string | null;

  @IsIn(AGENT_TONES, { message: 'Elige un tono de la lista' })
  tone!: AgentTone;

  @IsOptional()
  @Transform(trimToNull)
  @IsString({ message: 'Las instrucciones deben ser texto' })
  @MaxLength(CONFIG_LIMITS.extraInstructions, {
    message: 'Las instrucciones pueden tener hasta 1.000 caracteres',
  })
  extraInstructions?: string | null;

  /** CA-5: hasta 4, sin vacías ni repetidas (sin distinguir mayúsculas). */
  @Transform(trimEach)
  @IsArray({ message: 'Las preguntas sugeridas deben ser una lista' })
  @ArrayMaxSize(CONFIG_LIMITS.suggestedQuestions, {
    message: 'Puedes agregar hasta 4 preguntas sugeridas',
  })
  @IsString({ each: true, message: 'Cada pregunta debe ser texto' })
  @Length(1, CONFIG_LIMITS.questionLength, {
    each: true,
    message: 'Cada pregunta debe tener entre 1 y 100 caracteres',
  })
  @ArrayUnique((q: unknown) => (typeof q === 'string' ? q.toLowerCase() : q), {
    message: 'Las preguntas sugeridas no pueden repetirse',
  })
  suggestedQuestions!: string[];

  @IsOptional()
  @Transform(trimToNull)
  @IsString({ message: 'El contacto debe ser texto' })
  @MaxLength(CONFIG_LIMITS.fallbackContact, {
    message: 'El contacto puede tener hasta 200 caracteres',
  })
  fallbackContact?: string | null;
}
