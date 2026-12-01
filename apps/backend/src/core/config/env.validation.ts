import { plainToInstance } from 'class-transformer';
import {
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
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
