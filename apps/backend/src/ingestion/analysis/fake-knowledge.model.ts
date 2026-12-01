import { Injectable } from '@nestjs/common';
import { RawAnalysis } from './analysis.schema.js';
import {
  KnowledgeDocument,
  KnowledgeModel,
  ModelAnalysis,
} from './knowledge-model.js';

/** "Jabón de avena — Q25.00", "Champú - $10", "Crema: 12,50" */
const PRODUCT_LINE =
  /^\s*(?:[-*•]\s*)?(?<name>[^\n:—–-][^\n:—–]*?)\s*[—–:-]\s*(?<symbol>Q|\$|USD|GTQ)?\s*(?<price>\d+(?:[.,]\d{1,2})?)\s*$/i;
const MCP_URL = /MCP[^\n]*?(https?:\/\/[^\s)>"']+)/gi;

/**
 * Modelo determinista y sin costo (AI_PROVIDER=fake): para tests e integración en simulador.
 * El comportamiento real de Claude se valida con la evaluación (plan 003 §10.3).
 */
@Injectable()
export class FakeKnowledgeModel extends KnowledgeModel {
  analyze(documents: KnowledgeDocument[]): Promise<ModelAnalysis> {
    const text = documents.map((d) => d.text).join('\n\n');
    const products: RawAnalysis['products'] = [];
    let symbol: string | undefined;

    for (const line of text.split('\n')) {
      const csv = line.split(',');
      const match = PRODUCT_LINE.exec(line);
      if (match?.groups) {
        symbol ??= match.groups.symbol;
        products.push(product(match.groups.name, match.groups.price));
      } else if (csv.length >= 2 && /^\d+(\.\d{1,2})?$/.test(csv[1].trim())) {
        products.push(product(csv[0], csv[1]));
      }
    }

    const mcpServers = [...text.matchAll(MCP_URL)].map((m) => ({
      url: m[1],
      description: 'Servidor MCP declarado en la documentación',
    }));
    const firstLines = text
      .split('\n')
      .filter((l) => l.trim())
      .slice(0, 2)
      .join(' ');

    return Promise.resolve({
      analysis: {
        summary: firstLines.slice(0, 300) || 'Documentación sin texto',
        language: 'es',
        currency: symbol ? (/^(q|gtq)$/i.test(symbol) ? 'GTQ' : 'USD') : null,
        products,
        mcpServers,
      },
      usage: { model: 'fake', inputTokens: text.length, outputTokens: 0 },
    });
  }

  transcribePdf(): Promise<string> {
    return Promise.resolve('Transcripción simulada de un PDF escaneado.');
  }
}

function product(name: string, price: string): RawAnalysis['products'][number] {
  return {
    name: name.trim(),
    price: Number(price.replace(',', '.')),
    currency: null,
    description: null,
    uses: null,
    precautions: null,
  };
}
