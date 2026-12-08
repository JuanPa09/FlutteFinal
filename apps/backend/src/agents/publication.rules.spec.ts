import {
  attentionReasons,
  defaultWelcomeMessage,
  PublicationInput,
  publicationRequirements,
  publicationView,
} from './publication.rules.js';

/** Un Borrador listo para publicar: cada test cambia solo lo que prueba. */
const ready = (
  overrides: Partial<PublicationInput> = {},
): PublicationInput => ({
  status: 'DRAFT',
  description: 'Tienda de jabones artesanales',
  sourceStatuses: ['READY'],
  analysisStatus: null,
  hasSnapshot: true,
  effectiveType: 'INFORMATIVE',
  currency: null,
  allowedMcpServers: 0,
  publishedAt: null,
  ...overrides,
});

const reasonOf = (input: PublicationInput, key: string) =>
  publicationRequirements(input).find((r) => r.key === key)?.reason;

describe('requisitos para publicar (RN-4.4)', () => {
  it('un agente Informativo completo cumple los tres requisitos', () => {
    const view = publicationView(ready());
    expect(view.canPublish).toBe(true);
    expect(view.requirements).toEqual([
      { key: 'DESCRIPTION', met: true, reason: null },
      { key: 'KNOWLEDGE', met: true, reason: null },
      { key: 'IDLE', met: true, reason: null },
    ]);
  });

  it.each([null, '', '   '])(
    'requisito 1: sin descripción (%j) no se publica',
    (description) => {
      const input = ready({ description });
      expect(reasonOf(input, 'DESCRIPTION')).toBe('DESCRIPTION_MISSING');
      expect(publicationView(input).canPublish).toBe(false);
    },
  );

  describe('requisito 2: conocimiento', () => {
    it('sin fuentes Listas → NO_READY_SOURCES, aunque haya instantánea', () => {
      expect(reasonOf(ready({ sourceStatuses: ['FAILED'] }), 'KNOWLEDGE')).toBe(
        'NO_READY_SOURCES',
      );
      expect(reasonOf(ready({ sourceStatuses: [] }), 'KNOWLEDGE')).toBe(
        'NO_READY_SOURCES',
      );
    });

    it('el análisis falló → ANALYSIS_FAILED, aunque haya uno anterior', () => {
      expect(reasonOf(ready({ analysisStatus: 'FAILED' }), 'KNOWLEDGE')).toBe(
        'ANALYSIS_FAILED',
      );
    });

    it('fuentes Listas pero todavía sin análisis → ANALYSIS_MISSING', () => {
      expect(reasonOf(ready({ hasSnapshot: false }), 'KNOWLEDGE')).toBe(
        'ANALYSIS_MISSING',
      );
    });

    it('una fuente Con error no impide publicar si hay otra Lista', () => {
      expect(
        publicationView(ready({ sourceStatuses: ['READY', 'FAILED'] }))
          .canPublish,
      ).toBe(true);
    });
  });

  describe('requisito 3: nada en curso', () => {
    it.each(['PENDING', 'PROCESSING'] as const)(
      'una fuente %s bloquea la publicación',
      (status) => {
        const input = ready({ sourceStatuses: ['READY', status] });
        expect(reasonOf(input, 'IDLE')).toBe('PROCESSING');
        expect(publicationView(input).canPublish).toBe(false);
      },
    );

    it.each(['PENDING', 'RUNNING'] as const)(
      'un análisis %s bloquea la publicación (aunque haya uno anterior)',
      (analysisStatus) => {
        const input = ready({ analysisStatus });
        expect(reasonOf(input, 'KNOWLEDGE')).toBeNull();
        expect(reasonOf(input, 'IDLE')).toBe('PROCESSING');
      },
    );
  });

  describe('requisito 4: moneda (solo Ventas)', () => {
    it('Ventas sin moneda → CURRENCY_MISSING', () => {
      const input = ready({ effectiveType: 'SALES', currency: null });
      expect(reasonOf(input, 'CURRENCY')).toBe('CURRENCY_MISSING');
      expect(publicationView(input).canPublish).toBe(false);
    });

    it('Ventas con moneda cumple', () => {
      const input = ready({ effectiveType: 'SALES', currency: 'GTQ' });
      expect(reasonOf(input, 'CURRENCY')).toBeNull();
      expect(publicationView(input).canPublish).toBe(true);
    });

    it('un agente Informativo no lista el requisito de moneda', () => {
      expect(publicationRequirements(ready()).map((r) => r.key)).not.toContain(
        'CURRENCY',
      );
    });
  });

  it('un agente nuevo sin nada informa todos los motivos', () => {
    const view = publicationView(
      ready({
        description: null,
        sourceStatuses: [],
        hasSnapshot: false,
        effectiveType: null,
      }),
    );
    expect(view.requirements.map((r) => r.reason)).toEqual([
      'DESCRIPTION_MISSING',
      'NO_READY_SOURCES',
      null,
    ]);
    expect(view.canPublish).toBe(false);
  });
});

describe('avisos que no bloquean (CA-15)', () => {
  it('cuenta las fuentes Con error y los MCP pendientes de aprobación', () => {
    const view = publicationView(
      ready({
        sourceStatuses: ['READY', 'FAILED', 'FAILED'],
        allowedMcpServers: 1,
      }),
    );
    expect(view.warnings).toEqual({
      failedSources: 2,
      pendingMcpServers: 1,
      catalogReview: 0,
    });
    expect(view.canPublish).toBe(true);
  });
});

describe('"Necesita atención" (RN-4.8)', () => {
  const published = (overrides: Partial<PublicationInput> = {}) =>
    ready({ status: 'PUBLISHED', ...overrides });

  it('un Publicado sano no necesita atención', () => {
    expect(attentionReasons(published())).toEqual([]);
  });

  it('un Borrador nunca necesita atención', () => {
    expect(
      attentionReasons(ready({ analysisStatus: 'FAILED', sourceStatuses: [] })),
    ).toEqual([]);
  });

  it.each([
    [{ analysisStatus: 'FAILED' as const }, ['ANALYSIS_FAILED']],
    [{ sourceStatuses: ['FAILED' as const] }, ['NO_READY_SOURCES']],
    [{ effectiveType: 'SALES' as const, currency: null }, ['CURRENCY_MISSING']],
    [
      {
        analysisStatus: 'FAILED' as const,
        sourceStatuses: [],
        effectiveType: 'SALES' as const,
      },
      ['ANALYSIS_FAILED', 'NO_READY_SOURCES', 'CURRENCY_MISSING'],
    ],
  ])('%o → %o', (overrides, expected) => {
    expect(attentionReasons(published(overrides))).toEqual(expected);
  });

  it('no avisa mientras se vuelve a procesar todo (las fuentes están Pendientes)', () => {
    expect(
      attentionReasons(published({ sourceStatuses: ['PENDING', 'PENDING'] })),
    ).toEqual([]);
    expect(
      attentionReasons(
        published({ sourceStatuses: [], analysisStatus: 'RUNNING' }),
      ),
    ).toEqual([]);
  });

  it('la vista incluye la fecha de publicación y la atención', () => {
    const publishedAt = new Date('2026-12-01T10:00:00Z');
    const view = publicationView(
      published({ publishedAt, analysisStatus: 'FAILED' }),
    );
    expect(view.publishedAt).toBe(publishedAt);
    expect(view.attention).toEqual(['ANALYSIS_FAILED']);
  });
});

describe('catálogo (spec 011, RN-11.7, P5)', () => {
  const catalog = (overrides = {}) => ({
    offered: 3,
    duplicates: 0,
    conflicts: 0,
    ...overrides,
  });
  const sales = (overrides: Partial<PublicationInput> = {}) =>
    ready({
      status: 'PUBLISHED',
      effectiveType: 'SALES',
      currency: 'GTQ',
      catalog: catalog(),
      ...overrides,
    });

  it('un catálogo sin pendientes no necesita atención', () => {
    expect(attentionReasons(sales())).toEqual([]);
  });

  it.each([
    [{ duplicates: 1 }, ['CATALOG_REVIEW']],
    [{ conflicts: 2 }, ['CATALOG_REVIEW']],
    [{ offered: 0 }, ['NO_PRODUCTS_OFFERED']],
  ])('%o → %o', (overrides, expected) => {
    expect(attentionReasons(sales({ catalog: catalog(overrides) }))).toEqual(
      expected,
    );
  });

  it('solo cuenta en agentes de Ventas', () => {
    expect(
      attentionReasons(
        sales({
          effectiveType: 'INFORMATIVE',
          catalog: catalog({ duplicates: 1, offered: 0 }),
        }),
      ),
    ).toEqual([]);
  });

  it('P5: no bloquea publicar; se muestra como aviso', () => {
    const view = publicationView(
      sales({
        status: 'DRAFT',
        catalog: catalog({ duplicates: 1, conflicts: 1 }),
      }),
    );
    expect(view.canPublish).toBe(true);
    expect(view.warnings.catalogReview).toBe(2);
    expect(view.attention).toEqual([]);
  });
});

describe('bienvenida predeterminada (CA-2)', () => {
  it('usa el nombre del agente', () => {
    expect(defaultWelcomeMessage('Tienda Sofía')).toBe(
      '¡Hola! Soy Tienda Sofía. ¿En qué te puedo ayudar?',
    );
  });
});
