import { Transform } from 'class-transformer';
import { IsOptional, IsString, IsUUID, Length } from 'class-validator';
import { MAX_MESSAGE_CHARS } from '../chat.types.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** CA-6: el texto se guarda sin espacios alrededor; vacío o de más de 2.000 no se envía. */
export class SendMessageDto {
  @IsUUID('all', { message: 'El identificador del mensaje no es válido' })
  clientMessageId!: string;

  @Transform(trim)
  @IsString({ message: 'El mensaje debe ser texto' })
  @Length(1, MAX_MESSAGE_CHARS, {
    message: 'El mensaje debe tener entre 1 y 2.000 caracteres',
  })
  text!: string;
}

/** CA-21: cargar mensajes anteriores. */
export class HistoryQueryDto {
  @IsOptional()
  @IsUUID('all', { message: 'El cursor no es válido' })
  before?: string;
}
