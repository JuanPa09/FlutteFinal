import { productKey } from '../core/catalog/product-key.js';
import type { CatalogItem } from '../agents/products/effective-catalog.js';

/**
 * Herramientas de catálogo del MCP interno (spec 007, plan §4.1). Lógica pura sobre el
 * catálogo vigente (011); de dónde sale el catálogo lo decide quien construye la clase.
 */

/** RN-7.5 */
export const MAX_SEARCH_RESULTS = 10;
export const MAX_QUERY_CHARS = 200;
export const MAX_PRODUCT_ID_CHARS = 300;

/** El catálogo vigente de un agente, o null si no existe o no tiene análisis. */
export interface AgentCatalog {
  currency: string | null;
  items: CatalogItem[];
}

export type CatalogLoader = (agentId: string) => Promise<AgentCatalog | null>;

export type Availability =
  'disponible' | 'no disponible' | 'precio por confirmar';

export interface ProductSummary {
  id: string;
  name: string;
  /** null = precio por confirmar (011, CA-19). */
  price: string | null;
  currency: string | null;
  availability: Availability;
}

export interface ProductDetail extends ProductSummary {
  description: string | null;
  uses: string | null;
  precautions: string | null;
}

export interface SearchResult {
  /** Cuántos coinciden en total (se devuelven a lo sumo 10). */
  total: number;
  products: ProductSummary[];
  note?: string;
}

/** CA-3: retirado → "no disponible"; duplicado sin resolver → "precio por confirmar". */
function availabilityOf(item: CatalogItem): Availability {
  if (item.withdrawn) return 'no disponible';
  if (item.price === null) return 'precio por confirmar';
  return 'disponible';
}

function summaryOf(item: CatalogItem, currency: string | null): ProductSummary {
  const availability = availabilityOf(item);
  return {
    id: item.key,
    name: item.name,
    price: availability === 'no disponible' ? null : item.price,
    currency: item.currency ?? currency,
    availability,
  };
}

const terms = (text: string) => productKey(text).split(' ').filter(Boolean);

/**
 * CA-1, CA-4: todos los términos deben aparecer en el nombre, la descripción o los usos.
 * Orden: el texto completo en el nombre, luego todos los términos en el nombre, luego el
 * resto; a igualdad, el orden del catálogo. Sin texto: los primeros ofrecidos.
 */
export function searchCatalog(
  catalog: AgentCatalog,
  query: string,
  limit = MAX_SEARCH_RESULTS,
): SearchResult {
  const wanted = terms(query);
  const phrase = wanted.join(' ');
  let matches: CatalogItem[];
  if (wanted.length === 0) {
    matches = catalog.items.filter((item) => !item.withdrawn);
  } else {
    const scored: { item: CatalogItem; score: number; index: number }[] = [];
    catalog.items.forEach((item, index) => {
      const name = productKey(item.name);
      const haystack = productKey(
        [item.name, item.description, item.uses].filter(Boolean).join(' '),
      );
      if (!wanted.every((term) => haystack.includes(term))) return;
      const score = name.includes(phrase)
        ? 0
        : wanted.every((term) => name.includes(term))
          ? 1
          : 2;
      scored.push({ item, score, index });
    });
    scored.sort((a, b) => a.score - b.score || a.index - b.index);
    matches = scored.map((s) => s.item);
  }
  return {
    total: matches.length,
    products: matches
      .slice(0, limit)
      .map((item) => summaryOf(item, catalog.currency)),
    ...(matches.length === 0 && { note: 'No hay productos que coincidan' }),
  };
}

/** CA-2. null si no existe en el catálogo de este agente. */
export function productDetail(
  catalog: AgentCatalog,
  productId: string,
): ProductDetail | null {
  const item = catalog.items.find((i) => i.key === productId);
  if (!item) return null;
  return {
    ...summaryOf(item, catalog.currency),
    description: item.description,
    uses: item.uses,
    precautions: item.precautions,
  };
}

/** Las dos herramientas sobre el catálogo que entrega [load] (RN-7.1). */
export class CatalogTools {
  constructor(private readonly load: CatalogLoader) {}

  async search(agentId: string, query: string): Promise<SearchResult> {
    const catalog = await this.load(agentId);
    return catalog
      ? searchCatalog(catalog, query)
      : { total: 0, products: [], note: 'No hay productos que coincidan' };
  }

  async get(agentId: string, productId: string): Promise<ProductDetail | null> {
    const catalog = await this.load(agentId);
    return catalog ? productDetail(catalog, productId) : null;
  }

  /** CA-5: solo un agente de Ventas con productos tiene herramientas. */
  async hasCatalog(agentId: string): Promise<boolean> {
    const catalog = await this.load(agentId);
    return (catalog?.items.length ?? 0) > 0;
  }
}
