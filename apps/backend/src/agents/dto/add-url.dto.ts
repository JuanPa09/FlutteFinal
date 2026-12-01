import { Transform } from 'class-transformer';
import { IsString, MaxLength } from 'class-validator';

const MESSAGE = 'Ingresa una URL válida (https://…)';

export class AddUrlDto {
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString({ message: MESSAGE })
  @MaxLength(2048, { message: MESSAGE })
  url!: string;
}
