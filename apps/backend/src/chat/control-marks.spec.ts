import { ControlMarkFilter, stripControlMarks } from './control-marks.js';

const P = 'antml:';
/** Etiquetas con el prefijo (RN-12.1). */
const open = (name: string) => `<${P}${name}>`;
const close = (name: string) => `</${P}${name}>`;

/** Pasa `chunks` por un filtro nuevo y devuelve lo emitido y cada emisión. */
function stream(chunks: string[]) {
  const filter = new ControlMarkFilter();
  const emitted = chunks.map((c) => filter.push(c));
  emitted.push(filter.flush());
  return { text: emitted.join(''), emitted, marks: filter.marks };
}

/** Todas las formas de partir `text` en 2 y en 3 fragmentos. */
function* splits(text: string): Generator<string[]> {
  for (let i = 0; i <= text.length; i++) {
    yield [text.slice(0, i), text.slice(i)];
    for (let j = i; j <= text.length; j++) {
      yield [text.slice(0, i), text.slice(i, j), text.slice(j)];
    }
  }
}

describe('marcas de control (spec 012)', () => {
  describe('RN-12.1: qué es una marca', () => {
    it.each([
      ['antml:reasoning_effort=5', ''],
      ['antml:reasoning_effort=5\n\nantml:reasoning_effort=5', ''],
      ['  \n antml:foo \n\n', ''],
      [open('thinking'), ''],
      [close('function_calls'), ''],
      ['antml:x=5\n\nLa vela cuesta Q45.', 'La vela cuesta Q45.'],
      ['Hola.\n\nantml:x=5\n\nAdiós.', 'Hola.\n\nAdiós.'],
      ['Hola. antml:max_tokens=10 ¿Algo más?', 'Hola. ¿Algo más?'],
      [`Hola.${open('x')}Adiós.`, 'Hola.Adiós.'],
      ['Precio: Q45 antml:reasoning_effort=5', 'Precio: Q45'],
    ])('quita %j', (input, expected) => {
      expect(stripControlMarks(input).text).toBe(expected);
    });

    it.each([
      'La santml:x no es una marca',
      'xantml:reasoning=5',
      'Cuesta menos de Q50: a < b y b > c.',
      'Usa <b>negritas</b> y <br>.',
      'Escribe a antml.soporte@ejemplo.com',
      'antml: con espacio no es marca',
      'antml:=5 sin nombre',
      '<sin cierre\n en la misma línea>',
      'Mi pedido < 3 velas',
    ])('no toca un texto normal: %j', (input) => {
      expect(stripControlMarks(input).text).toBe(input);
    });

    it('guarda las marcas quitadas, recortadas a 80', () => {
      const long = `antml:x=${'9'.repeat(100)}`;
      const { marks } = stripControlMarks(
        `antml:reasoning_effort=5 Hola ${open('y')} ${long}`,
      );
      expect(marks).toEqual([
        'antml:reasoning_effort=5',
        open('y'),
        long.slice(0, 80),
      ]);
    });

    it('una "marca" de más de 200 caracteres sin cerrar es texto', () => {
      const text = `<${P}${'x'.repeat(250)} sigue`;
      expect(stripControlMarks(text).text).toBe(text);
    });
  });

  describe('CA-1: en fragmentos, nunca sale una marca', () => {
    const samples = [
      'antml:reasoning_effort=5',
      'antml:reasoning_effort=5\n\nantml:reasoning_effort=5',
      'Hola.\n\nantml:x=5\n\nLa vela de lavanda cuesta Q45.',
      `Hola.${open('x')}Adiós. a < b, <b>ok</b> ${close('x')}fin`,
      'xantml:y quedó y antml: también',
      '  Sin marcas, con espacios al inicio.',
    ];

    it.each(samples)('%j: igual en cualquier corte', (sample) => {
      const whole = stream([sample]).text;
      expect(whole.trimEnd()).toBe(stripControlMarks(sample).text);
      for (const chunks of splits(sample)) {
        const { emitted } = stream(chunks);
        expect(emitted.join('')).toBe(whole);
        // Lo mostrado hasta cada momento es siempre el comienzo del texto limpio:
        // nunca aparece algo que después se quite.
        let shown = '';
        for (const piece of emitted) {
          shown += piece;
          expect(whole.startsWith(shown)).toBe(true);
        }
      }
    });

    it('de a un carácter', () => {
      const sample = 'antml:reasoning_effort=5\n\nHola, ¿en qué te ayudo?';
      const { text } = stream([...sample]);
      expect(text).toBe('Hola, ¿en qué te ayudo?');
    });

    it('solo retiene lo que podría ser una marca', () => {
      const filter = new ControlMarkFilter();
      expect(filter.push('La vela ')).toBe('La vela ');
      expect(filter.push('cuesta Q45 y a')).toBe('cuesta Q45 y ');
      expect(filter.push('demás <')).toBe('además ');
      expect(filter.push('b>')).toBe('<b>');
      expect(filter.push(' y <an')).toBe(' y ');
      expect(filter.push('tes')).toBe('<antes');
      expect(filter.flush()).toBe('');
    });

    it('una respuesta con solo marcas y espacios no emite nada', () => {
      const { emitted } = stream([
        '  ',
        'antml:reas',
        'oning_effort=5',
        '\n\n',
        ' ',
      ]);
      expect(emitted.join('')).toBe('');
    });
  });
});
