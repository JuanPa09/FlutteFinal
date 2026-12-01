import { Transform } from 'class-transformer';
import {
  IsBoolean,
  IsOptional,
  IsString,
  Length,
  MaxLength,
} from 'class-validator';
import {
  MAX_SEARCH_LENGTH,
  MIN_SEARCH_LENGTH,
  normalizeSearch,
} from '../catalog-query.js';

/** `GET /catalog/agents` (plan 005 §4.1). */
export class SearchCatalogDto {
  /** RN-5.3: un texto vacío equivale a no buscar. */
  @IsOptional()
  @Transform(({ value }: { value: unknown }) => {
    if (typeof value !== 'string') return value;
    const text = normalizeSearch(value);
    return text === '' ? undefined : text;
  })
  @IsString({ message: 'La búsqueda debe ser texto' })
  @Length(MIN_SEARCH_LENGTH, MAX_SEARCH_LENGTH, {
    message: 'Escribe entre 2 y 100 caracteres para buscar',
  })
  q?: string;

  /** CA-7: "Toman pedidos". Se lee el valor original (ver la nota de env.validation). */
  @IsOptional()
  @Transform(({ obj, key }: { obj: Record<string, unknown>; key: string }) => {
    const raw = obj[key];
    if (raw === 'true') return true;
    if (raw === 'false') return false;
    return raw;
  })
  @IsBoolean({ message: 'takesOrders debe ser true o false' })
  takesOrders?: boolean;

  @IsOptional()
  @IsString()
  @MaxLength(200)
  cursor?: string;
}
