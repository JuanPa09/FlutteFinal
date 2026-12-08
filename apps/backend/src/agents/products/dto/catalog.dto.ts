import {
  IsBoolean,
  IsOptional,
  IsString,
  Length,
  Matches,
  ValidateIf,
} from 'class-validator';

/** RN-11.4: mayor que 0, hasta 2 decimales y menor que 1.000.000.000 (el límite de la 003). */
export const PRICE_PATTERN = /^(?!0+(?:\.0{1,2})?$)\d{1,9}(?:\.\d{1,2})?$/;

/**
 * `PATCH /agents/:id/catalog/items` (plan 011 §5). `price: null` vuelve al precio del documento;
 * `price` y `withdrawn` sin enviar quedan como están.
 */
export class UpdateCatalogItemDto {
  @IsString({ message: 'El producto no es válido' })
  @Length(1, 300, { message: 'El producto no es válido' })
  key!: string;

  @IsOptional()
  @ValidateIf((_, value) => value !== null)
  @IsString({
    message: 'El precio debe ser mayor que 0 y tener hasta 2 decimales',
  })
  @Matches(PRICE_PATTERN, {
    message: 'El precio debe ser mayor que 0 y tener hasta 2 decimales',
  })
  price?: string | null;

  @IsOptional()
  @IsBoolean({ message: 'Indica si el producto se ofrece' })
  withdrawn?: boolean;
}
