import { Transform } from 'class-transformer';
import {
  IsIn,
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

/** Spec 009: los estados como los ve la app. */
export const ORDER_STATUS_VALUES = [
  'pending',
  'confirmed',
  'shipped',
  'delivered',
  'cancelled',
] as const;
export type OrderStatusValue = (typeof ORDER_STATUS_VALUES)[number];

/** Spec 009 (CA-1, CA-2): lista del admin con filtros. */
export class ListBusinessOrdersQueryDto extends ListOrdersQueryDto {
  @IsOptional()
  @IsIn(ORDER_STATUS_VALUES, { message: 'El estado no es válido' })
  status?: OrderStatusValue;

  @IsOptional()
  @IsUUID('all', { message: 'El agente no es válido' })
  agentId?: string;
}

/** Spec 009 (ADR-0011): el estado que ve la app; el cambio solo se aplica si sigue igual. */
export class AdvanceOrderDto {
  @IsIn(ORDER_STATUS_VALUES, { message: 'El estado no es válido' })
  from!: OrderStatusValue;
}

/** Spec 009 (CA-13): cancelar con un motivo que ve el consumidor. */
export class CancelOrderDto extends AdvanceOrderDto {
  @Transform(trim)
  @IsString({ message: 'Escribe el motivo de la cancelación' })
  @Length(1, 300, {
    message: 'Escribe el motivo de la cancelación (hasta 300 caracteres)',
  })
  reason!: string;
}
