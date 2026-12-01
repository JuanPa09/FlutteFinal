import { IsIn } from 'class-validator';
import { SUPPORTED_CURRENCIES } from '../../ingestion/analysis/analysis.postprocessor.js';

/** CA-12 / CA-13: INFORMATIVE anula Ventas; SUGGESTED vuelve a la sugerencia del sistema. */
export class SetTypeDto {
  @IsIn(['INFORMATIVE', 'SUGGESTED'], {
    message: 'El tipo debe ser INFORMATIVE o SUGGESTED',
  })
  type!: 'INFORMATIVE' | 'SUGGESTED';
}

/** CA-21 */
export class SetCurrencyDto {
  @IsIn(SUPPORTED_CURRENCIES, { message: 'Elige una moneda de la lista' })
  currency!: string;
}
