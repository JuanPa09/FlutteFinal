import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StreamableHTTPClientTransport } from '@modelcontextprotocol/sdk/client/streamableHttp.js';
import { seedAgent } from './catalog-helpers.js';
import { baseUrl } from './chat-helpers.js';
import {
  createTestApp,
  resetDatabase,
  secondAdmin,
  TestContext,
  tokenFor,
  validAdmin,
  validConsumer,
} from './helpers.js';

/** Spec 007, CA-16, CA-17: clientes MCP externos por Streamable HTTP. */
describe('MCP interno por HTTP (e2e)', () => {
  let ctx: TestContext;
  let url: string;
  let admin: string;
  let consumer: string;
  let published: string;
  let draft: string;

  beforeAll(async () => {
    ctx = await createTestApp();
    url = await baseUrl(ctx);
  });

  afterAll(async () => {
    await ctx.app.close();
  });

  beforeEach(async () => {
    await resetDatabase(ctx.prisma);
    admin = await tokenFor(ctx, validAdmin);
    consumer = await tokenFor(ctx, validConsumer);
    published = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Velas',
      detectedCurrency: 'GTQ',
      products: [
        { name: 'Vela de lavanda', price: '45.00' },
        { name: 'Vela de vainilla', price: '40.00' },
      ],
    });
    draft = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Jabones',
      status: 'DRAFT',
      products: [{ name: 'Jabón de avena', price: '25.00' }],
    });
  });

  /** Conecta el cliente oficial del SDK, como lo haría MCP Inspector. */
  async function connect(token: string | null, agentId: string) {
    const client = new Client({ name: 'prueba', version: '1.0.0' });
    const transport = new StreamableHTTPClientTransport(
      new URL(`${url}/mcp/agents/${agentId}`),
      token
        ? { requestInit: { headers: { Authorization: `Bearer ${token}` } } }
        : undefined,
    );
    await client.connect(transport);
    return client;
  }

  const text = (result: Awaited<ReturnType<Client['callTool']>>) =>
    (result.content as { text: string }[])[0].text;

  it('CA-16, CA-17: el consumidor consulta un agente Publicado con el catálogo vigente', async () => {
    await ctx.prisma.productCorrection.create({
      data: {
        agentId: published,
        nameKey: 'vela de lavanda',
        name: 'Vela de lavanda',
        price: '42.00',
        documentPrices: ['45.00'],
      },
    });
    const client = await connect(consumer, published);
    try {
      const { tools } = await client.listTools();
      expect(tools.map((t) => t.name)).toEqual([
        'search_products',
        'get_product',
      ]);
      expect(tools.every((t) => t.annotations?.readOnlyHint)).toBe(true);

      const found = JSON.parse(
        text(
          await client.callTool({
            name: 'search_products',
            arguments: { query: 'lavanda' },
          }),
        ),
      );
      expect(found.products).toEqual([
        {
          id: 'vela de lavanda',
          name: 'Vela de lavanda',
          price: '42.00',
          currency: 'GTQ',
          availability: 'disponible',
        },
      ]);
    } finally {
      await client.close();
    }
  });

  it('CA-16: el admin, a sus agentes también en Borrador', async () => {
    const client = await connect(admin, draft);
    try {
      const found = JSON.parse(
        text(
          await client.callTool({
            name: 'search_products',
            arguments: { query: '' },
          }),
        ),
      );
      expect(found.products.map((p: { name: string }) => p.name)).toEqual([
        'Jabón de avena',
      ]);
    } finally {
      await client.close();
    }
  });

  it('CA-6: el cliente no puede pedir productos de otro agente', async () => {
    const client = await connect(consumer, published);
    try {
      const other = await client.callTool({
        name: 'get_product',
        arguments: { product_id: 'jabón de avena' },
      });
      expect(other.isError).toBe(true);
      expect(text(other)).toBe('Producto no encontrado');
    } finally {
      await client.close();
    }
  });

  it.each([
    ['un consumidor a un Borrador', () => consumer, () => draft],
    ['otro admin', () => '', () => published],
    ['un agente que no existe', () => admin, () => 'no-existe'],
  ])('CA-16: %s → 404 sin revelar si existe', async (_, token, agent) => {
    const bearer = token() || (await tokenFor(ctx, secondAdmin));
    const res = await ctx
      .http()
      .post(`/mcp/agents/${agent()}`)
      .set('Authorization', `Bearer ${bearer}`)
      .set('Accept', 'application/json, text/event-stream')
      .send({ jsonrpc: '2.0', id: 1, method: 'tools/list' })
      .expect(404);
    expect(res.body.message).toBe('No encontramos este agente');
  });

  it('CA-16: sin sesión → 401; el cliente del SDK falla al conectar', async () => {
    await ctx
      .http()
      .post(`/mcp/agents/${published}`)
      .send({ jsonrpc: '2.0', id: 1, method: 'tools/list' })
      .expect(401);
    await expect(connect(null, published)).rejects.toThrow();
  });

  it('GET y DELETE → 405 (sin sesión)', async () => {
    for (const method of ['get', 'delete'] as const) {
      const res = await ctx
        .http()
        [method](`/mcp/agents/${published}`)
        .set('Authorization', `Bearer ${consumer}`)
        .expect(405);
      expect(res.headers.allow).toBe('POST');
    }
  });

  it('CA-5: un agente Informativo no tiene herramientas', async () => {
    const informative = await seedAgent(ctx.prisma, validAdmin.email, {
      name: 'Ayuda',
    });
    const client = await connect(consumer, informative);
    try {
      expect(client.getServerCapabilities()?.tools).toBeUndefined();
    } finally {
      await client.close();
    }
  });
});
