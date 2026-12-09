import { plainToInstance, Transform } from 'class-transformer';
import {
  IsBoolean,
  IsIn,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsTimeZone,
  Matches,
  Max,
  Min,
  MinLength,
  validateSync,
} from 'class-validator';

/**
 * Variables de entorno requeridas por el backend.
 * La app no arranca si alguna falta o es inválida.
 */
export class EnvironmentVariables {
  @IsString()
  @IsNotEmpty()
  DATABASE_URL!: string;

  @IsString()
  @MinLength(32, {
    message: 'JWT_ACCESS_SECRET debe tener al menos 32 caracteres',
  })
  JWT_ACCESS_SECRET!: string;

  @IsString()
  @Matches(/^\d+[smhd]$/, {
    message: 'JWT_ACCESS_TTL debe tener formato como 15m, 1h',
  })
  JWT_ACCESS_TTL: string = '15m';

  @IsInt()
  @Min(1)
  @Max(365)
  REFRESH_TOKEN_TTL_DAYS: number = 30;

  @IsInt()
  @Min(1)
  LOGIN_MAX_ATTEMPTS: number = 5;

  @IsInt()
  @Min(1)
  LOGIN_LOCK_MINUTES: number = 15;

  /** Peticiones por minuto e IP en /auth/login y /auth/register. */
  @IsInt()
  @Min(1)
  AUTH_THROTTLE_LIMIT: number = 10;

  /** Carpeta de archivos subidos (spec 002). Relativa a apps/backend. */
  @IsString()
  @IsNotEmpty()
  STORAGE_DIR: string = './storage';

  @IsInt()
  @Min(1)
  @Max(100)
  MAX_UPLOAD_MB: number = 20;

  @IsInt()
  @Min(1)
  MAX_AGENTS_PER_ADMIN: number = 20;

  @IsInt()
  @Min(1)
  MAX_SOURCES_PER_AGENT: number = 20;

  /** Spec 004: tamaño máximo de la imagen del agente (RN-4.2). */
  @IsInt()
  @Min(1)
  @Max(20)
  MAX_AVATAR_MB: number = 5;

  // --- Spec 003: ingesta y análisis ---

  /** Opcional: sin credenciales el análisis queda en AI_NOT_CONFIGURED. */
  @IsOptional()
  @IsString()
  ANTHROPIC_API_KEY?: string;

  @IsIn(['anthropic', 'fake'])
  AI_PROVIDER: 'anthropic' | 'fake' = 'anthropic';

  @IsString()
  ANTHROPIC_MODEL: string = 'claude-opus-5-5';

  @IsIn(['low', 'medium', 'high', 'xhigh', 'max'])
  ANTHROPIC_ANALYSIS_EFFORT: string = 'high';

  @IsString()
  ANTHROPIC_TRANSCRIPTION_MODEL: string = 'claude-opus-5-5';

  @IsIn(['low', 'medium', 'high', 'xhigh', 'max'])
  ANTHROPIC_TRANSCRIPTION_EFFORT: string = 'low';

  /**
   * Ojo: la conversión implícita convierte "false" en true ANTES de @Transform,
   * así que se lee el valor original desde `obj[key]`.
   */
  @Transform(({ obj, key }: { obj: Record<string, unknown>; key: string }) => {
    const raw = obj[key];
    return raw === undefined ? true : raw === true || raw === 'true';
  })
  @IsBoolean()
  INGESTION_WORKER_ENABLED: boolean = true;

  @IsInt()
  @Min(200)
  INGESTION_POLL_MS: number = 2000;

  @IsInt()
  @Min(1)
  @Max(16)
  INGESTION_CONCURRENCY: number = 2;

  @IsInt()
  @Min(0)
  ANALYSIS_DEBOUNCE_MS: number = 3000;

  @IsInt()
  @Min(1)
  MAX_PDF_PAGES: number = 100;

  @IsInt()
  @Min(1000)
  MAX_KNOWLEDGE_CHARS: number = 1_500_000;

  @IsInt()
  @Min(1000)
  FETCH_TIMEOUT_MS: number = 15_000;

  @IsInt()
  @Min(1024)
  FETCH_MAX_BYTES: number = 5 * 1024 * 1024;

  // --- Spec 006: chat (plan 006 §3) ---

  /** RN-6.4: mensajes con respuesta por usuario y día. */
  @IsInt()
  @Min(1)
  CHAT_DAILY_LIMIT: number = 50;

  /** Zona horaria en la que empieza y termina el "día" del límite (RN-6.4). */
  @IsTimeZone()
  CHAT_DAY_TIMEZONE: string = 'America/Guatemala';

  /** Spec 007, CA-10: consultas al catálogo por respuesta. */
  @IsInt()
  @Min(0)
  @Max(10)
  CHAT_MAX_TOOL_CALLS: number = 5;

  /** Opcional: por defecto se usa ANTHROPIC_MODEL. Vacío (como en .env.example) = no definido. */
  @Transform(({ value }: { value: unknown }) =>
    value === '' ? undefined : value,
  )
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  ANTHROPIC_CHAT_MODEL?: string;

  /** Bajo para que el primer texto llegue rápido (RNF-4). */
  @IsIn(['low', 'medium', 'high', 'xhigh', 'max'])
  ANTHROPIC_CHAT_EFFORT: string = 'low';

  @IsInt()
  @Min(256)
  @Max(64_000)
  ANTHROPIC_CHAT_MAX_TOKENS: number = 8192;

  @IsOptional()
  @IsInt()
  PORT: number = 3000;
}

export function validateEnv(
  config: Record<string, unknown>,
): EnvironmentVariables {
  const validated = plainToInstance(EnvironmentVariables, config, {
    enableImplicitConversion: true,
  });
  const errors = validateSync(validated, { skipMissingProperties: false });
  if (errors.length > 0) {
    const detail = errors
      .map((e) => Object.values(e.constraints ?? {}).join(', '))
      .join('\n - ');
    throw new Error(`Configuración inválida:\n - ${detail}`);
  }
  return validated;
}
