import {
  comparePrices,
  CorrectionInput,
  effectiveCatalog,
  uniquePrices,
} from './effective-catalog.js';

const product = (
  name: string,
  price: string,
  position: number,
  extra = {},
) => ({
  name,
  price,
  position,
  ...extra,
});

const correction = (
  nameKey: string,
  fields: Partial<CorrectionInput> = {},
): CorrectionInput => ({
  nameKey,
  name: nameKey,
  price: null,
  documentPrices: [],
  withdrawn: false,
  ...fields,
});

describe('effectiveCatalog (plan 011 §4)', () => {
  it('CA-1: sin correcciones, cada producto con el precio del documento', () => {
    const { items, waiting, summary } = effectiveCatalog(
      [product('Jabón de avena', '25.00', 0), product('Champú', '40.00', 1)],
      [],
    );
    expect(items.map((i) => [i.key, i.price, i.review, i.corrected])).toEqual([
      ['jabon de avena', '25.00', 'NONE', false],
      ['champu', '40.00', 'NONE', false],
    ]);
    expect(waiting).toEqual([]);
    expect(summary).toEqual({
      offered: 2,
      duplicates: 0,
      conflicts: 0,
      waiting: 0,
    });
  });

  it('respeta el orden del análisis y toma los textos del primer producto que los tenga', () => {
    const { items } = effectiveCatalog(
      [
        product('Miel', '65.00', 2, { description: 'De febrero' }),
        product('Polen', '45.00', 1),
        product('Miel', '60.00', 0, { currency: 'GTQ' }),
      ],
      [],
    );
    expect(items.map((i) => i.name)).toEqual(['Miel', 'Polen']);
    expect(items[0]).toMatchObject({
      currency: 'GTQ',
      description: 'De febrero',
      uses: null,
      precautions: null,
    });
  });

  it('RN-11.2: reconoce el producto sin tildes, mayúsculas ni espacios repetidos', () => {
    const { items } = effectiveCatalog(
      [product('  JABÓN   de Avena ', '25.00', 0)],
      [
        correction('jabon de avena', {
          price: '22.00',
          documentPrices: ['25.00'],
        }),
      ],
    );
    expect(items[0]).toMatchObject({ price: '22.00', corrected: true });
  });

  it('CA-7, CA-19: precios distintos con el mismo nombre → un ítem sin precio vigente', () => {
    const { items, summary } = effectiveCatalog(
      [
        product('Miel de abeja 500 g', '65.00', 0),
        product('Polen', '45.00', 1),
        product('Miel de abeja 500 g', '60.00', 2),
      ],
      [],
    );
    expect(items[0]).toMatchObject({
      price: null,
      documentPrices: ['60.00', '65.00'],
      review: 'DUPLICATE',
    });
    expect(summary.duplicates).toBe(1);
  });

  it('CA-3, CA-2: el precio corregido es el vigente y se conserva el del documento', () => {
    const { items } = effectiveCatalog(
      [product('Vela', '50.00', 0)],
      [correction('vela', { price: '45.00', documentPrices: ['50.00'] })],
    );
    expect(items[0]).toMatchObject({
      price: '45.00',
      documentPrices: ['50.00'],
      corrected: true,
      review: 'NONE',
    });
  });

  it('CA-8: elegir el precio de un duplicado lo resuelve', () => {
    const { items, summary } = effectiveCatalog(
      [product('Miel', '60.00', 0), product('Miel', '65.00', 1)],
      [
        correction('miel', {
          price: '65.00',
          documentPrices: ['65.00', '60.00'],
        }),
      ],
    );
    expect(items[0]).toMatchObject({ price: '65.00', review: 'NONE' });
    expect(summary.duplicates).toBe(0);
  });

  it('CA-13, RN-11.8: el documento cambia el precio → conflicto, sigue el corregido', () => {
    const { items, summary } = effectiveCatalog(
      [product('Vela', '55.00', 0)],
      [correction('vela', { price: '45.00', documentPrices: ['50.00'] })],
    );
    expect(items[0]).toMatchObject({
      price: '45.00',
      documentPrices: ['55.00'],
      review: 'CONFLICT',
    });
    expect(summary.conflicts).toBe(1);
  });

  it('CA-13: si el documento ya dice el precio corregido, no hay conflicto', () => {
    const { items } = effectiveCatalog(
      [product('Vela', '45.00', 0)],
      [correction('vela', { price: '45.00', documentPrices: ['50.00'] })],
    );
    expect(items[0].review).toBe('NONE');
  });

  it('CA-15: un duplicado resuelto que trae un precio nuevo vuelve a revisión con el elegido', () => {
    const { items } = effectiveCatalog(
      [
        product('Miel', '60.00', 0),
        product('Miel', '65.00', 1),
        product('Miel', '70.00', 2),
      ],
      [
        correction('miel', {
          price: '65.00',
          documentPrices: ['60.00', '65.00'],
        }),
      ],
    );
    expect(items[0]).toMatchObject({
      price: '65.00',
      documentPrices: ['60.00', '65.00', '70.00'],
      review: 'CONFLICT',
    });
  });

  it('CA-10: retirado; no cuenta como ofrecido ni como pendiente de revisión', () => {
    const { items, summary } = effectiveCatalog(
      [
        product('Miel', '60.00', 0),
        product('Miel', '65.00', 1),
        product('Polen', '45.00', 2),
      ],
      [correction('miel', { withdrawn: true })],
    );
    expect(items[0]).toMatchObject({
      withdrawn: true,
      corrected: false,
      review: 'DUPLICATE',
    });
    expect(summary).toEqual({
      offered: 1,
      duplicates: 0,
      conflicts: 0,
      waiting: 0,
    });
  });

  it('CA-14: una corrección sin producto queda en espera y vuelve a aplicarse si reaparece', () => {
    const corrections = [
      correction('vela', {
        name: 'Vela',
        price: '45.00',
        documentPrices: ['50.00'],
      }),
    ];
    const gone = effectiveCatalog([product('Polen', '45.00', 0)], corrections);
    expect(gone.waiting).toEqual([
      { key: 'vela', name: 'Vela', price: '45.00', withdrawn: false },
    ]);
    expect(gone.summary.waiting).toBe(1);

    const back = effectiveCatalog([product('Vela', '50.00', 0)], corrections);
    expect(back.waiting).toEqual([]);
    expect(back.items[0]).toMatchObject({ price: '45.00', review: 'NONE' });
  });

  it('un análisis sin productos deja todo en espera', () => {
    const { items, summary } = effectiveCatalog(
      [],
      [correction('vela', { withdrawn: true })],
    );
    expect(items).toEqual([]);
    expect(summary).toEqual({
      offered: 0,
      duplicates: 0,
      conflicts: 0,
      waiting: 1,
    });
  });
});

describe('precios como texto', () => {
  it('ordena por valor sin pasar por flotantes', () => {
    expect(['100.00', '9.50', '9.05', '45.00'].sort(comparePrices)).toEqual([
      '9.05',
      '9.50',
      '45.00',
      '100.00',
    ]);
    expect(comparePrices('999999999.99', '999999999.98')).toBeGreaterThan(0);
  });

  it('quita repetidos', () => {
    expect(uniquePrices(['65.00', '60.00', '65.00'])).toEqual([
      '60.00',
      '65.00',
    ]);
  });
});
