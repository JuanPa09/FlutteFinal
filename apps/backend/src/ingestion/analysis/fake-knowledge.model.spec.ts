import { FakeKnowledgeModel } from './fake-knowledge.model.js';

describe('FakeKnowledgeModel (modo sin costo)', () => {
  it('detecta productos, moneda y servidores MCP de forma determinista', async () => {
    const { analysis } = await new FakeKnowledgeModel().analyze([
      {
        title: 'catalogo.txt',
        text: 'Tienda Natural\nCatálogo 2026\nJabón de avena — Q25.00\nChampú de romero - Q48,50\n',
      },
      { title: 'productos.csv', text: 'nombre,precio\nCrema de manos,30\n' },
      {
        title: 'api.md',
        text: 'Nuestro servidor MCP: https://mcp.aerolinea.com/mcp',
      },
    ]);
    expect(analysis.products.map((p) => [p.name, p.price])).toEqual([
      ['Jabón de avena', 25],
      ['Champú de romero', 48.5],
      ['Crema de manos', 30],
    ]);
    expect(analysis.currency).toBe('GTQ');
    expect(analysis.mcpServers).toEqual([
      {
        url: 'https://mcp.aerolinea.com/mcp',
        description: 'Servidor MCP declarado en la documentación',
      },
    ]);
  });

  it('documentación sin precios → sin productos ni moneda', async () => {
    const { analysis } = await new FakeKnowledgeModel().analyze([
      { title: 'faq', text: 'Para cambiar tu contraseña abre Ajustes.' },
    ]);
    expect(analysis.products).toEqual([]);
    expect(analysis.currency).toBeNull();
  });
});
