import { HttpStatus } from '@nestjs/common';
import { AppException } from '../../core/errors/app-exception.js';
import type { Prisma } from '../../generated/prisma/client.js';
import type {
  CatalogItem,
  CatalogProductInput,
  CatalogSummary,
  CorrectionInput,
  WaitingCorrection,
} from './effective-catalog.js';

/** Respuesta de `GET /agents/:id/catalog` y del `PATCH` (plan 011 §5). */
export interface CatalogView {
  currency: string | null;
  items: CatalogItem[];
  waiting: WaitingCorrection[];
  summary: CatalogSummary;
}

/** Lo que hace falta leer de un producto para el catálogo vigente. */
export const catalogProductSelect = {
  name: true,
  price: true,
  position: true,
  currency: true,
  description: true,
  uses: true,
  precautions: true,
} satisfies Prisma.ProductSelect;

/** Versión acotada para la lista de agentes y la atención (plan 011 §9). */
export const catalogProductMinimalSelect = {
  name: true,
  price: true,
  position: true,
} satisfies Prisma.ProductSelect;

export const correctionSelect = {
  nameKey: true,
  name: true,
  price: true,
  documentPrices: true,
  withdrawn: true,
} satisfies Prisma.ProductCorrectionSelect;

type ProductRow = Prisma.ProductGetPayload<{
  select: typeof catalogProductMinimalSelect;
}> &
  Partial<
    Pick<
      Prisma.ProductGetPayload<{ select: typeof catalogProductSelect }>,
      'currency' | 'description' | 'uses' | 'precautions'
    >
  >;

type CorrectionRow = Prisma.ProductCorrectionGetPayload<{
  select: typeof correctionSelect;
}>;

export function toCatalogProductInput(row: ProductRow): CatalogProductInput {
  return { ...row, price: row.price.toFixed(2) };
}

export function toCorrectionInput(row: CorrectionRow): CorrectionInput {
  return { ...row, price: row.price?.toFixed(2) ?? null };
}

/** Errores de la spec 011 con los textos del plan. */
export const CatalogErrors = {
  productNotFound: () =>
    new AppException(
      'PRODUCT_NOT_FOUND',
      'Este producto ya no está en el catálogo',
      HttpStatus.NOT_FOUND,
    ),
  /** CA-14: de una corrección en espera solo se puede descartar. */
  notInDocument: () =>
    new AppException(
      'PRODUCT_NOT_IN_DOCUMENT',
      'Este producto ya no está en tu documentación. Solo puedes descartar su corrección.',
      HttpStatus.CONFLICT,
    ),
  /** CA-11, RN-11.5 */
  lastProduct: () =>
    new AppException(
      'LAST_PRODUCT',
      'No puedes retirar el último producto. Si ya no quieres vender, cambia el agente a Informativo.',
      HttpStatus.CONFLICT,
    ),
  nothingToChange: () =>
    new AppException(
      'VALIDATION_ERROR',
      'Indica el precio o si el producto se ofrece',
      HttpStatus.BAD_REQUEST,
    ),
};
