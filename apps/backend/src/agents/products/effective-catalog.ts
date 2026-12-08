import { productKey } from '../../core/catalog/product-key.js';

/**
 * Catálogo vigente (plan 011 §4): los productos del análisis con las correcciones del admin.
 * Función pura: se calcula en cada lectura, así un análisis nuevo no tiene que "reaplicar"
 * nada (CA-12) y el resultado nunca queda desactualizado.
 */

/** Lo que hace falta de un producto del análisis. Los precios, como texto con 2 decimales. */
export interface CatalogProductInput {
  name: string;
  price: string;
  position: number;
  currency?: string | null;
  description?: string | null;
  uses?: string | null;
  precautions?: string | null;
}

export interface CorrectionInput {
  nameKey: string;
  name: string;
  /** null = sin corrección de precio. */
  price: string | null;
  documentPrices: string[];
  withdrawn: boolean;
}

/** CA-7 y CA-13/CA-15: lo que el admin tiene que revisar. */
export type CatalogReview = 'NONE' | 'DUPLICATE' | 'CONFLICT';

export interface CatalogItem {
  key: string;
  name: string;
  /** Precio vigente; null = posible duplicado sin resolver (CA-19). */
  price: string | null;
  /** Lo que dice la documentación (CA-2, CA-7, CA-13), sin repetir y ordenados. */
  documentPrices: string[];
  corrected: boolean;
  withdrawn: boolean;
  review: CatalogReview;
  currency: string | null;
  description: string | null;
  uses: string | null;
  precautions: string | null;
}

/** CA-14: corrección de un producto que ya no aparece en la documentación. */
export interface WaitingCorrection {
  key: string;
  name: string;
  price: string | null;
  withdrawn: boolean;
}

export interface CatalogSummary {
  offered: number;
  duplicates: number;
  conflicts: number;
  waiting: number;
}

export interface EffectiveCatalog {
  items: CatalogItem[];
  waiting: WaitingCorrection[];
  summary: CatalogSummary;
}

/** Ordena precios con 2 decimales por su valor, sin pasar por flotantes. */
export function comparePrices(a: string, b: string): number {
  const [ai, ad = ''] = a.split('.');
  const [bi, bd = ''] = b.split('.');
  if (ai.length !== bi.length) return ai.length - bi.length;
  if (ai !== bi) return ai < bi ? -1 : 1;
  const ap = ad.padEnd(2, '0');
  const bp = bd.padEnd(2, '0');
  return ap === bp ? 0 : ap < bp ? -1 : 1;
}

export function uniquePrices(prices: string[]): string[] {
  return [...new Set(prices)].sort(comparePrices);
}

const samePrices = (a: string[], b: string[]) =>
  a.length === b.length && a.every((price, i) => price === b[i]);

const firstOf = (
  group: CatalogProductInput[],
  field: 'currency' | 'description' | 'uses' | 'precautions',
): string | null => group.find((p) => p[field])?.[field] ?? null;

export function effectiveCatalog(
  products: CatalogProductInput[],
  corrections: CorrectionInput[],
): EffectiveCatalog {
  const groups = new Map<string, CatalogProductInput[]>();
  for (const product of [...products].sort((a, b) => a.position - b.position)) {
    const key = productKey(product.name);
    groups.set(key, [...(groups.get(key) ?? []), product]);
  }
  const byKey = new Map(corrections.map((c) => [c.nameKey, c]));

  const items: CatalogItem[] = [];
  for (const [key, group] of groups) {
    const documentPrices = uniquePrices(group.map((p) => p.price));
    const correction = byKey.get(key);
    const corrected = correction?.price ?? null;

    let price: string | null;
    let review: CatalogReview;
    if (corrected !== null) {
      price = corrected;
      const unchanged =
        samePrices(documentPrices, uniquePrices(correction!.documentPrices)) ||
        samePrices(documentPrices, [corrected]);
      review = unchanged ? 'NONE' : 'CONFLICT';
    } else if (documentPrices.length > 1) {
      price = null;
      review = 'DUPLICATE';
    } else {
      price = documentPrices[0];
      review = 'NONE';
    }

    items.push({
      key,
      name: group[0].name,
      price,
      documentPrices,
      corrected: corrected !== null,
      withdrawn: correction?.withdrawn ?? false,
      review,
      currency: firstOf(group, 'currency'),
      description: firstOf(group, 'description'),
      uses: firstOf(group, 'uses'),
      precautions: firstOf(group, 'precautions'),
    });
  }

  const waiting = corrections
    .filter((c) => !groups.has(c.nameKey))
    .map((c) => ({
      key: c.nameKey,
      name: c.name,
      price: c.price,
      withdrawn: c.withdrawn,
    }));

  // Un producto retirado no queda pendiente de revisión.
  const pending = items.filter((i) => !i.withdrawn);
  return {
    items,
    waiting,
    summary: {
      offered: pending.length,
      duplicates: pending.filter((i) => i.review === 'DUPLICATE').length,
      conflicts: pending.filter((i) => i.review === 'CONFLICT').length,
      waiting: waiting.length,
    },
  };
}
