import { Transform } from 'class-transformer';
import { IsOptional, IsString, Length, MaxLength } from 'class-validator';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

const NAME_MESSAGE = 'El nombre debe tener entre 3 y 60 caracteres';
const DESCRIPTION_MESSAGE = 'La descripción puede tener hasta 300 caracteres';

/** RN-2.3 */
export class CreateAgentDto {
  @Transform(trim)
  @IsString({ message: 'El nombre es obligatorio' })
  @Length(3, 60, { message: NAME_MESSAGE })
  name!: string;

  @IsOptional()
  @Transform(trim)
  @IsString({ message: DESCRIPTION_MESSAGE })
  @MaxLength(300, { message: DESCRIPTION_MESSAGE })
  description?: string | null;
}

export class UpdateAgentDto {
  @IsOptional()
  @Transform(trim)
  @IsString({ message: 'El nombre es obligatorio' })
  @Length(3, 60, { message: NAME_MESSAGE })
  name?: string;

  /** `null` o `""` borran la descripción. */
  @IsOptional()
  @Transform(trim)
  @IsString({ message: DESCRIPTION_MESSAGE })
  @MaxLength(300, { message: DESCRIPTION_MESSAGE })
  description?: string | null;
}
