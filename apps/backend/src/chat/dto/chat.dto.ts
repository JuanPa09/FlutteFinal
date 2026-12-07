import { Transform, Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsIn,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  MaxLength,
  ValidateNested,
} from 'class-validator';
import { MAX_MESSAGE_CHARS } from '../chat.types.js';

/** Plan 006 §4.2: tamaño de la conversación de prueba que envía la app. */
export const MAX_TEST_TURNS = 40;
export const MAX_TEST_REPLY_CHARS = 20_000;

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

/** Un turno de la conversación de prueba, tal como lo guarda la app (no el servidor). */
export class TestChatTurnDto {
  @IsIn(['user', 'assistant'], { message: 'El rol no es válido' })
  role!: 'user' | 'assistant';

  @Transform(trim)
  @IsString({ message: 'El mensaje debe ser texto' })
  @MaxLength(MAX_TEST_REPLY_CHARS, { message: 'El mensaje es demasiado largo' })
  text!: string;
}

/**
 * CA-25, CA-26: la conversación de prueba no se guarda; la app envía el historial. Es del
 * propio admin, pero se acota igual y se trata como datos (plan 006 §9).
 */
export class TestChatDto {
  @IsArray({ message: 'La conversación no es válida' })
  @ArrayMinSize(1, { message: 'La conversación no es válida' })
  @ArrayMaxSize(MAX_TEST_TURNS, {
    message: 'La conversación es demasiado larga',
  })
  @ValidateNested({ each: true })
  @Type(() => TestChatTurnDto)
  messages!: TestChatTurnDto[];
}
