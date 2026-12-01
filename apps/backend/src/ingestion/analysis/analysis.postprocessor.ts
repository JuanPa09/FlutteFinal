import { Injectable } from '@nestjs/common';
import {
  InvalidUrlError,
  normalizeUrl,
} from '../../core/security/url-normalizer.js';
import { UrlSafetyPolicy } from '../../core/security/url-safety-policy.js';
import { RawAnalysis } from './analysis.schema.js';

/** Monedas que se aceptan (CA-21). Lo que no esté aquí se trata como "sin moneda". */
export const SUPPORTED_CURRENCIES = [
  'GTQ',
  'USD',
  'MXN',
  'EUR',
  'COP',
  'PEN',
  'CLP',
  'ARS',
  'HNL',
  'CRC',
  'NIO',
  'DOP',
  'BRL',
  'CAD',
  'GBP',
] as const;
export type Currency = (typeof SUPPORTED_CURRENCIES)[number];

export type AgentTypeValue = 'INFORMATIVE' | 'SALES';

export interface ProcessedProduct {
  position: number;
  name: string;
  /** Con 2 decimales, listo para el Decimal(12,2) de la base. */
  price: string;
  currency: Currency | null;
  description: string | null;
  uses: string | null;
  precautions: string | null;
  possibleDuplicate: boolean;
}

export interface ProcessedMcpServer {
  url: string;
  description: string;
  allowed: boolean;
  rejectionReason: string | null;
}

export interface ProcessedAnalysis {
  summary: string;
  suggestedType: AgentTypeValue;
  typeReason: string;
  detectedCurrency: Currency | null;
  products: ProcessedProduct[];
  mcpServers: ProcessedMcpServer[];
}

const MAX_PRODUCTS = 1000;
const MAX_PRICE = 1e9;

/**
 * Reglas del SERVIDOR sobre la salida del modelo (plan 003 §7.4). Defensa en profundidad:
 * el tipo, los precios, la moneda y las URLs de MCP no dependen de lo que "diga" el modelo.
 */
@Injectable()
export class AnalysisPostprocessor {
  constructor(private readonly urlPolicy: UrlSafetyPolicy) {}

  async process(raw: RawAnalysis): Promise<ProcessedAnalysis> {
    const products = markDuplicates(validProducts(raw.products));
    const suggestedType: AgentTypeValue =
      products.length > 0 ? 'SALES' : 'INFORMATIVE'; // RN-3.3, CA-10

    return {
      summary: clip(raw.summary, 2000) ?? '',
      suggestedType,
      typeReason: typeReason(products.length),
      detectedCurrency: detectCurrency(raw.currency, products),
      products,
      mcpServers: await this.checkMcpServers(raw.mcpServers),
    };
  }

  /** CA-14: https público (ADR-0005), sin repetidos. */
  private async checkMcpServers(
    servers: RawAnalysis['mcpServers'],
  ): Promise<ProcessedMcpServer[]> {
    const result: ProcessedMcpServer[] = [];
    const seen = new Set<string>();
    for (const server of servers.slice(0, 20)) {
      const description =
        clip(server.description, 300) ??
        'Servidor MCP declarado en la documentación';
      let url: string;
      try {
        url = normalizeUrl(server.url);
      } catch (error) {
        if (!(error instanceof InvalidUrlError)) throw error;
        const raw = server.url.trim().slice(0, 2048);
        if (raw && !seen.has(raw)) {
          seen.add(raw);
          result.push({
            url: raw,
            description,
            allowed: false,
            rejectionReason: 'La dirección no es válida',
          });
        }
        continue;
      }
      if (seen.has(url)) continue;
      seen.add(url);

      let rejectionReason: string | null = null;
      if (!url.startsWith('https://')) {
        rejectionReason = 'Debe usar una conexión segura (https)';
      } else if (!(await this.urlPolicy.check(url)).allowed) {
        rejectionReason = 'Esta dirección no está permitida';
      }
      result.push({
        url,
        description,
        allowed: rejectionReason === null,
        rejectionReason,
      });
    }
    return result;
  }
}

function validProducts(products: RawAnalysis['products']): ProcessedProduct[] {
  const valid: ProcessedProduct[] = [];
  for (const product of products) {
    const name = clip(product.name, 200);
    const price = product.price;
    if (!name || !Number.isFinite(price) || price <= 0 || price >= MAX_PRICE)
      continue;
    valid.push({
      position: valid.length,
      name,
      price: (Math.round(price * 100) / 100).toFixed(2),
      currency: toCurrency(product.currency),
      description: clip(product.description, 1000),
      uses: clip(product.uses, 1000),
      precautions: clip(product.precautions, 1000),
      possibleDuplicate: false,
    });
    if (valid.length >= MAX_PRODUCTS) break;
  }
  return valid;
}

/**
 * Caso borde: mismo producto con precios distintos → ambos marcados como posible duplicado.
 * El mismo producto con el mismo precio (p. ej. en dos fuentes) se deja una sola vez.
 */
function markDuplicates(products: ProcessedProduct[]): ProcessedProduct[] {
  const byName = new Map<string, ProcessedProduct[]>();
  const unique: ProcessedProduct[] = [];
  for (const product of products) {
    const key = normalizeName(product.name);
    const group = byName.get(key) ?? [];
    if (
      group.some(
        (p) => p.price === product.price && p.currency === product.currency,
      )
    )
      continue;
    group.push(product);
    byName.set(key, group);
    unique.push(product);
  }
  for (const group of byName.values()) {
    if (group.length > 1) group.forEach((p) => (p.possibleDuplicate = true));
  }
  return unique.map((p, position) => ({ ...p, position }));
}

/** RN-3.4: la moneda general si es válida; si no, la que compartan todos los productos. */
function detectCurrency(
  raw: string | null,
  products: ProcessedProduct[],
): Currency | null {
  const general = toCurrency(raw);
  if (general) return general;
  const currencies = new Set(products.map((p) => p.currency));
  const [only] = [...currencies];
  return currencies.size === 1 && only ? only : null;
}

function toCurrency(value: string | null): Currency | null {
  const code = value?.trim().toUpperCase();
  return (SUPPORTED_CURRENCIES as readonly string[]).includes(code ?? '')
    ? (code as Currency)
    : null;
}

export function typeReason(productCount: number): string {
  if (productCount === 0) return 'No encontramos productos con precio';
  return `Encontramos ${productCount} ${productCount === 1 ? 'producto' : 'productos'} con precio`;
}

function normalizeName(name: string): string {
  return name
    .normalize('NFD')
    .replace(/\p{Diacritic}/gu, '')
    .toLowerCase()
    .replace(/\s+/g, ' ')
    .trim();
}

function clip(value: string | null | undefined, max: number): string | null {
  const text = value?.trim();
  return text ? text.slice(0, max) : null;
}
