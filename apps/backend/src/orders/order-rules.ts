import { productKey } from '../core/catalog/product-key.js';
import type { CatalogItem } from '../agents/products/effective-catalog.js';

/** Reglas de la spec 008 (plan §4.2, §5): funciones puras, sin base ni modelo. */

/** CA-4 */
export const MAX_QUANTITY = 99;
export const MAX_LINES = 20;
/** CA-9 */
export const PROPOSAL_TTL_MS = 24 * 60 * 60 * 1000;
/** RN-8.6 */
export const MAX_PENDING_ORDERS = 10;

/** Una línea de la propuesta o del pedido. Los precios, como texto con 2 decimales. */
export interface ProposalLine {
  productKey: string;
  name: string;
  quantity: number;
  unitPrice: string;
}

/** Lo que pide el modelo: un id de search_products o el nombre exacto. */
export interface RequestedItem {
  product: string;
  quantity: number;
}

export type BuildResult =
  | { ok: true; lines: ProposalLine[]; total: string }
  | { ok: false; problems: string[] };

const toCents = (price: string): number => {
  const [whole, decimals = ''] = price.split('.');
  return Number(whole) * 100 + Number(decimals.padEnd(2, '0').slice(0, 2));
};
const fromCents = (cents: number): string =>
  `${Math.trunc(cents / 100)}.${String(cents % 100).padStart(2, '0')}`;

/** RN-8.3: suma exacta, en centavos. */
export function totalOf(lines: ProposalLine[]): string {
  return fromCents(
    lines.reduce((sum, l) => sum + toCents(l.unitPrice) * l.quantity, 0),
  );
}

export function subtotalOf(line: ProposalLine): string {
  return fromCents(toCents(line.unitPrice) * line.quantity);
}

const SYMBOLS: Record<string, string> = {
  GTQ: 'Q',
  USD: 'US$',
  MXN: 'MX$',
  EUR: '€',
  COP: 'COL$',
  PEN: 'S/',
  CLP: 'CLP$',
  ARS: 'AR$',
  HNL: 'L',
  CRC: '₡',
  NIO: 'C$',
  DOP: 'RD$',
  BRL: 'R$',
  CAD: 'CA$',
  GBP: '£',
};

/** "Q1.250,50": para los textos que ven el consumidor y el modelo. */
export function formatMoney(price: string, currency: string): string {
  const [whole, decimals = '00'] = price.split('.');
  const grouped = whole.replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  return `${SYMBOLS[currency] ?? `${currency} `}${grouped},${decimals.padEnd(2, '0')}`;
}

function resolve(items: CatalogItem[], product: string): CatalogItem | null {
  const text = product.trim();
  return (
    items.find((i) => i.key === text) ??
    items.find((i) => i.key === productKey(text)) ??
    null
  );
}

/**
 * CA-3, CA-4: arma la propuesta con el catálogo vigente. Repetidos se suman. Cualquier
 * producto que no exista, esté retirado o tenga el precio por confirmar la invalida entera.
 */
export function buildProposal(
  catalog: CatalogItem[],
  requested: RequestedItem[],
): BuildResult {
  const problems: string[] = [];
  const lines = new Map<string, ProposalLine>();
  for (const { product, quantity } of requested) {
    const item = resolve(catalog, product);
    if (!item) {
      problems.push(`"${product}" no está en el catálogo`);
      continue;
    }
    if (item.withdrawn) {
      problems.push(`"${item.name}" no está disponible`);
      continue;
    }
    if (item.price === null) {
      problems.push(`"${item.name}" tiene el precio por confirmar`);
      continue;
    }
    const line = lines.get(item.key);
    lines.set(item.key, {
      productKey: item.key,
      name: item.name,
      quantity: (line?.quantity ?? 0) + quantity,
      unitPrice: item.price,
    });
  }
  for (const line of lines.values()) {
    if (!Number.isInteger(line.quantity) || line.quantity < 1) {
      problems.push(
        `La cantidad de "${line.name}" debe ser un entero de 1 o más`,
      );
    } else if (line.quantity > MAX_QUANTITY) {
      problems.push(
        `La cantidad de "${line.name}" no puede pasar de ${MAX_QUANTITY}`,
      );
    }
  }
  if (lines.size > MAX_LINES) {
    problems.push(
      `Un pedido puede tener hasta ${MAX_LINES} productos distintos`,
    );
  }
  if (requested.length === 0) problems.push('El pedido no tiene productos');
  if (problems.length > 0) return { ok: false, problems };
  const result = [...lines.values()];
  return { ok: true, lines: result, total: totalOf(result) };
}

export interface Revalidation {
  lines: ProposalLine[];
  total: string;
  /** Qué cambió, en español; vacío si nada. */
  changes: string[];
}

/**
 * CA-7: compara la propuesta con el catálogo vigente. Actualiza precios y quita lo que ya no
 * se ofrece; `changes` dice qué cambió para mostrarlo en la tarjeta.
 */
export function revalidate(
  lines: ProposalLine[],
  catalog: CatalogItem[],
  currency: string,
): Revalidation {
  const changes: string[] = [];
  const gone: string[] = [];
  const updated: ProposalLine[] = [];
  for (const line of lines) {
    const item = catalog.find((i) => i.key === line.productKey);
    if (!item || item.withdrawn || item.price === null) {
      gone.push(line.name);
      continue;
    }
    if (item.price !== line.unitPrice) {
      changes.push(
        `El precio de ${line.name} cambió de ${formatMoney(line.unitPrice, currency)} a ${formatMoney(item.price, currency)}.`,
      );
    }
    updated.push({ ...line, unitPrice: item.price });
  }
  if (gone.length > 0) {
    changes.push(`Ya no está disponible: ${gone.join(', ')}.`);
  }
  return { lines: updated, total: totalOf(updated), changes };
}

/** RN-8.7 */
export const orderNumberLabel = (n: number): string =>
  `P-${String(n).padStart(6, '0')}`;

/** "P-000123", "p-123" o "123" → 123; null si no es un número de pedido. */
export function parseOrderNumber(text: string): number | null {
  const match = /^\s*(?:p-?)?0*(\d{1,9})\s*$/i.exec(text);
  return match ? Number(match[1]) : null;
}
