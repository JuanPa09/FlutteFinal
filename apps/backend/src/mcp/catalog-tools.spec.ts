import type { CatalogItem } from '../agents/products/effective-catalog.js';
import {
  AgentCatalog,
  CatalogTools,
  productDetail,
  searchCatalog,
} from './catalog-tools.js';

const item = (
  name: string,
  price: string | null,
  extra: Partial<CatalogItem> = {},
): CatalogItem => ({
  key: name.toLowerCase(),
  name,
  price,
  documentPrices: price ? [price] : [],
  corrected: false,
  withdrawn: false,
  review: 'NONE',
  currency: null,
  description: null,
  uses: null,
  precautions: null,
  ...extra,
});

const catalog: AgentCatalog = {
  currency: 'GTQ',
  items: [
    item('Jabón de avena', '25.00', { uses: 'Piel sensible' }),
    item('Crema de manos con avena', '30.00'),
    item('Vela de lavanda', '42.00', { corrected: true }),
    item('Vela de eucalipto', '48.00', { withdrawn: true }),
    item('Miel', null, {
      review: 'DUPLICATE',
      documentPrices: ['60.00', '65.00'],
    }),
    item('Aceite', '15.00', {
      description: 'Ideal para piel sensible y seca',
      currency: 'USD',
    }),
  ],
};

describe('searchCatalog (spec 007, CA-1, CA-3, CA-4)', () => {
  it('busca en nombre, descripción y usos, sin tildes ni mayúsculas', () => {
    expect(
      searchCatalog(catalog, 'PIEL sensíble').products.map((p) => p.name),
    ).toEqual(['Jabón de avena', 'Aceite']);
  });

  it('exige todos los términos', () => {
    expect(searchCatalog(catalog, 'vela avena').total).toBe(0);
  });

  it('ordena: texto completo en el nombre, términos en el nombre, el resto', () => {
    const result = searchCatalog(
      {
        currency: 'GTQ',
        items: [
          item('Exfoliante', '1.00', { uses: 'con avena y miel' }),
          item('Avena para el baño con miel', '2.00'),
          item('Miel con avena', '3.00'),
        ],
      },
      'miel avena',
    );
    expect(result.products.map((p) => p.name)).toEqual([
      'Avena para el baño con miel',
      'Miel con avena',
      'Exfoliante',
    ]);
    expect(
      searchCatalog(
        {
          currency: null,
          items: [
            item('Jabón con miel y avena', '1.00'),
            item('Miel avena', '2.00'),
          ],
        },
        'miel avena',
      ).products[0].name,
    ).toBe('Miel avena');
  });

  it('CA-3: precio vigente; retirado sin precio y "no disponible"; duplicado "por confirmar"', () => {
    const byName = (q: string) => searchCatalog(catalog, q).products[0];
    expect(byName('lavanda')).toEqual({
      id: 'vela de lavanda',
      name: 'Vela de lavanda',
      price: '42.00',
      currency: 'GTQ',
      availability: 'disponible',
    });
    expect(byName('eucalipto')).toMatchObject({
      price: null,
      availability: 'no disponible',
    });
    expect(byName('miel')).toMatchObject({
      price: null,
      availability: 'precio por confirmar',
    });
    expect(byName('aceite').currency).toBe('USD');
  });

  it('CA-4: sin resultados lo dice', () => {
    expect(searchCatalog(catalog, 'chocolate')).toEqual({
      total: 0,
      products: [],
      note: 'No hay productos que coincidan',
    });
  });

  it('texto vacío: los primeros productos ofrecidos (sin retirados)', () => {
    const result = searchCatalog(catalog, '   ');
    expect(result.total).toBe(5);
    expect(result.products.map((p) => p.name)).not.toContain(
      'Vela de eucalipto',
    );
  });

  it('RN-7.5: a lo sumo 10, con el total real; 1.000 productos responde rápido', () => {
    const big: AgentCatalog = {
      currency: 'GTQ',
      items: Array.from({ length: 1000 }, (_, i) => item(`Vela ${i}`, '10.00')),
    };
    const started = performance.now();
    const result = searchCatalog(big, 'vela');
    expect(performance.now() - started).toBeLessThan(200);
    expect(result.total).toBe(1000);
    expect(result.products).toHaveLength(10);
  });
});

describe('productDetail (CA-2)', () => {
  it('devuelve el detalle con el precio vigente', () => {
    expect(productDetail(catalog, 'jabón de avena')).toEqual({
      id: 'jabón de avena',
      name: 'Jabón de avena',
      price: '25.00',
      currency: 'GTQ',
      availability: 'disponible',
      description: null,
      uses: 'Piel sensible',
      precautions: null,
    });
  });

  it('un id que no está en este catálogo → null', () => {
    expect(productDetail(catalog, 'chocolate')).toBeNull();
  });
});

describe('CatalogTools (RN-7.1)', () => {
  it('consulta solo el catálogo del agente que se le indica', async () => {
    const asked: string[] = [];
    const tools = new CatalogTools((agentId) => {
      asked.push(agentId);
      return Promise.resolve(agentId === 'a1' ? catalog : null);
    });
    expect((await tools.search('a1', 'lavanda')).total).toBe(1);
    expect((await tools.search('a2', 'lavanda')).total).toBe(0);
    expect(await tools.get('a2', 'vela de lavanda')).toBeNull();
    expect(await tools.hasCatalog('a1')).toBe(true);
    expect(await tools.hasCatalog('a2')).toBe(false);
    expect(asked).toEqual(['a1', 'a2', 'a2', 'a1', 'a2']);
  });
});
