import { InvalidUrlError, normalizeUrl } from './url-normalizer.js';

describe('normalizeUrl (CA-16, CA-18)', () => {
  it.each([
    ['  https://Docs.Ejemplo.com/Guia  ', 'https://docs.ejemplo.com/Guia'],
    [
      'HTTPS://EJEMPLO.COM/Docs?Tab=1#seccion',
      'https://ejemplo.com/Docs?Tab=1',
    ],
    ['https://ejemplo.com:443/a', 'https://ejemplo.com/a'],
    ['http://ejemplo.com:80', 'http://ejemplo.com/'],
    ['https://ejemplo.com:8443/a', 'https://ejemplo.com:8443/a'],
  ])('%j → %j', (input, expected) => {
    expect(normalizeUrl(input)).toBe(expected);
  });

  it('dos formas de la misma URL quedan idénticas (detección de duplicados)', () => {
    expect(normalizeUrl('HTTPS://Ejemplo.com/Docs#a')).toBe(
      normalizeUrl('https://ejemplo.com/Docs'),
    );
  });

  it('la ruta distingue mayúsculas', () => {
    expect(normalizeUrl('https://x.com/Docs')).not.toBe(
      normalizeUrl('https://x.com/docs'),
    );
  });

  it.each([
    '',
    'ejemplo.com',
    'ftp://ejemplo.com/archivo',
    'file:///etc/passwd',
    'javascript:alert(1)',
    'https://',
    `https://ejemplo.com/${'a'.repeat(2100)}`,
  ])('rechaza %j', (input) => {
    expect(() => normalizeUrl(input)).toThrow(InvalidUrlError);
  });
});
