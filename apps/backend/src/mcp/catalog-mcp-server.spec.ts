import type { CatalogItem } from '../agents/products/effective-catalog.js';
import { CatalogTools } from './catalog-tools.js';
import type { CatalogToolsService } from './catalog-tools.service.js';
import { McpClientFactory } from './mcp-client.factory.js';

const item = (name: string, price: string): CatalogItem => ({
  key: name.toLowerCase(),
  name,
  price,
  documentPrices: [price],
  corrected: false,
  withdrawn: false,
  review: 'NONE',
  currency: null,
  description: null,
  uses: null,
  precautions: 'No dejar encendida sin supervisión',
});

/** Dos agentes de Ventas con productos distintos y uno sin catálogo. */
const tools = new CatalogTools((agentId) =>
  Promise.resolve(
    agentId === 'velas'
      ? { currency: 'GTQ', items: [item('Vela de lavanda', '45.00')] }
      : agentId === 'jabones'
        ? { currency: 'GTQ', items: [item('Jabón de avena', '25.00')] }
        : null,
  ),
);
const factory = new McpClientFactory(tools as CatalogToolsService);
const signal = new AbortController().signal;

describe('MCP interno por agente (spec 007, plan §4.2, §4.3)', () => {
  it('CA-1, CA-2, CA-17: lista las dos herramientas, de solo lectura', async () => {
    const agent = (await factory.connect({
      kind: 'external',
      agentId: 'velas',
    }))!;
    try {
      expect(agent.definitions.map((d) => d.name)).toEqual([
        'search_products',
        'get_product',
      ]);
      const search = agent.definitions[0];
      expect(search.input_schema).toMatchObject({
        type: 'object',
        properties: { query: { type: 'string', maxLength: 200 } },
        required: ['query'],
      });
      // Ninguna herramienta acepta el agente, el negocio ni el usuario (CA-6).
      for (const definition of agent.definitions) {
        expect(
          Object.keys(definition.input_schema.properties ?? {}),
        ).not.toEqual(
          expect.arrayContaining(['agentId', 'agent_id', 'userId', 'business']),
        );
      }
    } finally {
      await agent.close();
    }
  });

  it('CA-1, CA-2: busca y devuelve el detalle del catálogo de su agente', async () => {
    const agent = (await factory.connect({
      kind: 'external',
      agentId: 'velas',
    }))!;
    try {
      const found = await agent.call(
        'search_products',
        { query: 'lavanda' },
        signal,
      );
      expect(found.isError).toBe(false);
      expect(JSON.parse(found.text)).toEqual({
        total: 1,
        products: [
          {
            id: 'vela de lavanda',
            name: 'Vela de lavanda',
            price: '45.00',
            currency: 'GTQ',
            availability: 'disponible',
          },
        ],
      });
      const detail = await agent.call(
        'get_product',
        { product_id: 'vela de lavanda' },
        signal,
      );
      expect(JSON.parse(detail.text)).toMatchObject({
        precautions: 'No dejar encendida sin supervisión',
      });
    } finally {
      await agent.close();
    }
  });

  it('CA-6: nunca ve productos de otro agente', async () => {
    const agent = (await factory.connect({
      kind: 'external',
      agentId: 'velas',
    }))!;
    try {
      const found = await agent.call(
        'search_products',
        { query: 'jabón' },
        signal,
      );
      expect(JSON.parse(found.text).total).toBe(0);
      const other = await agent.call(
        'get_product',
        { product_id: 'jabón de avena' },
        signal,
      );
      expect(other).toEqual({ text: 'Producto no encontrado', isError: true });
    } finally {
      await agent.close();
    }
  });

  it.each([
    ['un texto de más de 200', 'search_products', { query: 'a'.repeat(201) }],
    ['sin argumentos', 'search_products', {}],
    ['un id vacío', 'get_product', { product_id: '' }],
    ['una herramienta que no existe', 'delete_products', {}],
  ])('CA-7: %s → error que el agente entiende', async (_, name, input) => {
    const agent = (await factory.connect({
      kind: 'external',
      agentId: 'velas',
    }))!;
    try {
      const result = await agent.call(name, input, signal);
      expect(result.isError).toBe(true);
      expect(result.text).not.toBe('');
    } finally {
      await agent.close();
    }
  });

  it('CA-5: un agente sin catálogo no tiene herramientas', async () => {
    expect(
      await factory.connect({ kind: 'external', agentId: 'informativo' }),
    ).toBeNull();
  });

  it('CA-12: una consulta detenida no se convierte en un resultado', async () => {
    const slow = new McpClientFactory(
      new CatalogTools(async (agentId) => {
        if (agentId === 'lento') await new Promise((r) => setTimeout(r, 30));
        return { currency: null, items: [item('Vela', '1.00')] };
      }) as CatalogToolsService,
    );
    const agent = (await slow.connect({ kind: 'external', agentId: 'x' }))!;
    const controller = new AbortController();
    try {
      const pending = agent.call(
        'search_products',
        { query: 'vela' },
        controller.signal,
      );
      controller.abort();
      await expect(pending).rejects.toThrow();
    } finally {
      await agent.close();
    }
  });
});
