import { Transform } from 'class-transformer';
import {
  IsOptional,
  IsString,
  IsUUID,
  Length,
  Matches,
  MaxLength,
} from 'class-validator';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** CA-6b: de 7 a 20 dígitos; se permiten espacios, guiones, paréntesis y un "+" al inicio. */
export const PHONE_PATTERN = /^(?=(?:\D*\d){7,20}\D*$)\+?[0-9 ()-]{7,30}$/;

/** `POST /orders` (plan 008 §5). */
export class ConfirmOrderDto {
  @IsUUID('all', { message: 'La propuesta no es válida' })
  proposalId!: string;

  @Transform(trim)
  @IsString({ message: 'Escribe un teléfono válido (de 7 a 20 dígitos)' })
  @Matches(PHONE_PATTERN, {
    message: 'Escribe un teléfono válido (de 7 a 20 dígitos)',
  })
  phone!: string;

  @Transform(trim)
  @IsString({ message: 'Escribe la dirección de entrega' })
  @Length(1, 300, {
    message: 'Escribe la dirección de entrega (hasta 300 caracteres)',
  })
  address!: string;

  @IsOptional()
  @Transform(trim)
  @IsString({ message: 'La nota debe ser texto' })
  @MaxLength(300, { message: 'La nota puede tener hasta 300 caracteres' })
  note?: string;
}

/** CA-13: páginas hacia atrás. */
export class ListOrdersQueryDto {
  @IsOptional()
  @IsUUID('all', { message: 'El cursor no es válido' })
  before?: string;
}
