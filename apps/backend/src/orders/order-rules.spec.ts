import type { CatalogItem } from '../agents/products/effective-catalog.js';
import {
  buildProposal,
  formatMoney,
  orderNumberLabel,
  parseOrderNumber,
  revalidate,
  subtotalOf,
  totalOf,
} from './order-rules.js';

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

const catalog = [
  item('Vela de lavanda', '45.00'),
  item('Vela de vainilla', '40.50'),
  item('Vela de eucalipto', '48.00', { withdrawn: true }),
  item('Miel', null, { review: 'DUPLICATE' }),
];

describe('buildProposal (spec 008, CA-3, CA-4, RN-8.3)', () => {
  it('arma las líneas con el precio vigente y el total exacto', () => {
    expect(
      buildProposal(catalog, [
        { product: 'vela de lavanda', quantity: 2 },
        { product: 'Vela de Vainilla', quantity: 3 },
      ]),
    ).toEqual({
      ok: true,
      lines: [
        {
          productKey: 'vela de lavanda',
          name: 'Vela de lavanda',
          quantity: 2,
          unitPrice: '45.00',
        },
        {
          productKey: 'vela de vainilla',
          name: 'Vela de vainilla',
          quantity: 3,
          unitPrice: '40.50',
        },
      ],
      total: '211.50',
    });
  });

  it('suma los productos repetidos', () => {
    const result = buildProposal(catalog, [
      { product: 'vela de lavanda', quantity: 1 },
      { product: '  VELA de lavanda ', quantity: 2 },
    ]);
    expect(result.ok && result.lines).toEqual([
      expect.objectContaining({ quantity: 3 }),
    ]);
  });

  it.each([
    ['inexistente', 'chocolate', '"chocolate" no está en el catálogo'],
    ['retirado', 'vela de eucalipto', '"Vela de eucalipto" no está disponible'],
    ['por confirmar', 'miel', '"Miel" tiene el precio por confirmar'],
  ])('CA-3: un producto %s la invalida y lo explica', (_, product, problem) => {
    expect(
      buildProposal(catalog, [
        { product: 'vela de lavanda', quantity: 1 },
        { product, quantity: 1 },
      ]),
    ).toEqual({ ok: false, problems: [problem] });
  });

  it('CA-4: cantidades de 1 a 99 (también al sumar) y hasta 20 productos', () => {
    expect(
      buildProposal(catalog, [{ product: 'vela de lavanda', quantity: 0 }]).ok,
    ).toBe(false);
    expect(
      buildProposal(catalog, [{ product: 'vela de lavanda', quantity: 1.5 }])
        .ok,
    ).toBe(false);
    const over = buildProposal(catalog, [
      { product: 'vela de lavanda', quantity: 60 },
      { product: 'vela de lavanda', quantity: 40 },
    ]);
    expect(over).toEqual({
      ok: false,
      problems: ['La cantidad de "Vela de lavanda" no puede pasar de 99'],
    });
    expect(
      buildProposal(catalog, [{ product: 'vela de lavanda', quantity: 99 }]).ok,
    ).toBe(true);

    const many = Array.from({ length: 21 }, (_, i) => item(`P${i}`, '1.00'));
    expect(
      buildProposal(
        many,
        many.map((p) => ({ product: p.key, quantity: 1 })),
      ),
    ).toEqual({
      ok: false,
      problems: ['Un pedido puede tener hasta 20 productos distintos'],
    });
    expect(buildProposal(catalog, [])).toEqual({
      ok: false,
      problems: ['El pedido no tiene productos'],
    });
  });
});

describe('revalidate (CA-7)', () => {
  const lines = [
    {
      productKey: 'vela de lavanda',
      name: 'Vela de lavanda',
      quantity: 2,
      unitPrice: '45.00',
    },
    {
      productKey: 'vela de eucalipto',
      name: 'Vela de eucalipto',
      quantity: 1,
      unitPrice: '48.00',
    },
  ];

  it('sin cambios no informa nada', () => {
    expect(revalidate(lines.slice(0, 1), catalog, 'GTQ')).toEqual({
      lines: lines.slice(0, 1),
      total: '90.00',
      changes: [],
    });
  });

  it('actualiza precios y quita lo que ya no se ofrece, explicando qué cambió', () => {
    const current = [
      item('Vela de lavanda', '48.00'),
      item('Vela de eucalipto', '48.00', { withdrawn: true }),
    ];
    expect(revalidate(lines, current, 'GTQ')).toEqual({
      lines: [{ ...lines[0], unitPrice: '48.00' }],
      total: '96.00',
      changes: [
        'El precio de Vela de lavanda cambió de Q45,00 a Q48,00.',
        'Ya no está disponible: Vela de eucalipto.',
      ],
    });
  });

  it('si no queda nada, el total es cero', () => {
    expect(revalidate(lines, [], 'GTQ')).toMatchObject({
      lines: [],
      total: '0.00',
    });
  });
});

describe('montos y números', () => {
  it('suma en centavos sin errores de flotantes', () => {
    const line = (unitPrice: string, quantity: number) => ({
      productKey: 'x',
      name: 'x',
      quantity,
      unitPrice,
    });
    expect(totalOf([line('0.10', 3), line('0.20', 1)])).toBe('0.50');
    expect(subtotalOf(line('999999999.99', 99))).toBe('98999999999.01');
  });

  it('formatea el dinero como lo ve el consumidor', () => {
    expect(formatMoney('1250.5', 'GTQ')).toBe('Q1.250,50');
    expect(formatMoney('45.00', 'USD')).toBe('US$45,00');
    expect(formatMoney('45.00', 'XYZ')).toBe('XYZ 45,00');
  });

  it('RN-8.7: número legible y su lectura', () => {
    expect(orderNumberLabel(123)).toBe('P-000123');
    expect(parseOrderNumber('P-000123')).toBe(123);
    expect(parseOrderNumber('p123')).toBe(123);
    expect(parseOrderNumber(' 45 ')).toBe(45);
    expect(parseOrderNumber('pedido 4')).toBeNull();
  });
});
