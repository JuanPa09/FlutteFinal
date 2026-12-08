/**
 * Clave con la que se reconoce un producto entre fuentes y entre análisis (003, posibles
 * duplicados; 011, RN-11.2): sin tildes, en minúsculas y sin espacios repetidos.
 */
export function productKey(name: string): string {
  return name
    .normalize('NFD')
    .replace(/\p{Diacritic}/gu, '')
    .toLowerCase()
    .replace(/\s+/g, ' ')
    .trim();
}
