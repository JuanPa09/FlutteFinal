import { Transform } from 'class-transformer';
import {
  IsEmail,
  IsEnum,
  IsString,
  Length,
  Matches,
  MaxLength,
  ValidateIf,
} from 'class-validator';
import { Role } from '../../generated/prisma/enums.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;
const trimLower = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim().toLowerCase() : value;

/** RN-1.2: mínimo 8 caracteres, al menos una letra y un número. */
export const PASSWORD_PATTERN = /^(?=.*[A-Za-z])(?=.*\d).{8,}$/;

export class RegisterDto {
  @Transform(trim)
  @IsString({ message: 'El nombre es obligatorio' })
  @Length(2, 80, { message: 'El nombre debe tener entre 2 y 80 caracteres' })
  fullName!: string;

  @Transform(trimLower)
  @IsEmail({}, { message: 'Ingresa un correo válido' })
  @MaxLength(254, { message: 'El correo es demasiado largo' })
  email!: string;

  @IsString({ message: 'La contraseña es obligatoria' })
  @MaxLength(128, { message: 'La contraseña es demasiado larga' })
  @Matches(PASSWORD_PATTERN, {
    message:
      'La contraseña debe tener al menos 8 caracteres, una letra y un número',
  })
  password!: string;

  @IsEnum(Role, { message: 'El rol debe ser ADMIN o CONSUMER' })
  role!: Role;

  @ValidateIf((dto: RegisterDto) => dto.role === Role.ADMIN)
  @Transform(trim)
  @IsString({ message: 'El nombre del negocio es obligatorio' })
  @Length(2, 80, {
    message: 'El nombre del negocio debe tener entre 2 y 80 caracteres',
  })
  businessName?: string;
}
