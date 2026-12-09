/**
 * Spec 012 (RN-12.1): marcas de control internas del modelo que nunca deben llegar al usuario,
 * como `antml:reasoning_effort=5` o las etiquetas `<…>` y `</…>`. Un `<` común o una
 * etiqueta sin ese prefijo son texto normal.
 *
 * `ControlMarkFilter` recibe la respuesta en fragmentos y devuelve solo el texto seguro: retiene
 * lo que podría ser el comienzo de una marca hasta saber si lo es, así una marca nunca sale,
 * aunque llegue partida (CA-1). Quita la marca junto con los espacios que la siguen (CA-2) y
 * los espacios del comienzo de la respuesta.
 */

const PREFIX = 'antml:';
/** Etiquetas `<…>` y `</…>`: siempre con el prefijo. */
const TAG_PREFIXES = [`<${PREFIX}`, `</${PREFIX}`];
/** Más que esto sin cerrarse no es una marca: se emite como texto. */
const MAX_MARK_LENGTH = 200;
/** Las marcas se registran recortadas (CA-8). */
const MAX_LOGGED_MARK = 80;

const NAME = /^[A-Za-z_][\w.-]*/;
const WORD_CHAR = /[\p{L}\p{N}_]/u;
const SPACE = /\s/;

type Match =
  | { kind: 'text' }
  | { kind: 'wait' }
  | { kind: 'mark'; mark: string; end: number };

export class ControlMarkFilter {
  private buffer = '';
  /** El último carácter ya procesado (para saber si `antml` empieza una palabra). */
  private previous = '';
  /** Ya salió el primer carácter visible: antes, los espacios no se emiten. */
  private started = false;
  /** Las marcas quitadas, recortadas, para el registro. */
  readonly marks: string[] = [];

  /** Agrega un fragmento y devuelve el texto que ya es seguro mostrar. */
  push(delta: string): string {
    this.buffer += delta;
    return this.drain(false);
  }

  /** Al terminar la respuesta: lo retenido que no era una marca. */
  flush(): string {
    return this.drain(true);
  }

  private drain(final: boolean): string {
    let out = '';
    let i = 0;
    while (i < this.buffer.length) {
      const match = this.matchAt(i, final);
      if (match.kind === 'wait') break;
      if (match.kind === 'mark') {
        this.marks.push(match.mark.slice(0, MAX_LOGGED_MARK));
        this.previous = this.buffer[match.end - 1];
        i = match.end;
        continue;
      }
      out += this.buffer[i];
      this.previous = this.buffer[i];
      i++;
    }
    this.buffer = this.buffer.slice(i);
    return this.emit(out);
  }

  private emit(text: string): string {
    if (this.started) return text;
    const visible = text.trimStart();
    if (visible) this.started = true;
    return visible;
  }

  /** ¿Empieza una marca en `start`? `wait` si todavía no se puede saber. */
  private matchAt(start: number, final: boolean): Match {
    const buffer = this.buffer;
    const rest = buffer.slice(start);
    const char = buffer[start];

    if (char === '<') {
      if (TAG_PREFIXES.some((p) => p.startsWith(rest) && p !== rest)) {
        return final ? { kind: 'text' } : { kind: 'wait' };
      }
      if (!TAG_PREFIXES.some((p) => rest.startsWith(p)))
        return { kind: 'text' };
      const close = rest.search(/[>\n]/);
      if (close === -1) {
        return final || rest.length > MAX_MARK_LENGTH
          ? { kind: 'text' }
          : { kind: 'wait' };
      }
      if (rest[close] !== '>' || close + 1 > MAX_MARK_LENGTH) {
        return { kind: 'text' };
      }
      return this.withTrailingSpace(start, start + close + 1, final);
    }

    if (char === 'a') {
      const before = start === 0 ? this.previous : buffer[start - 1];
      if (before && WORD_CHAR.test(before)) return { kind: 'text' };
      if (PREFIX.startsWith(rest) && rest !== PREFIX) {
        return final ? { kind: 'text' } : { kind: 'wait' };
      }
      if (!rest.startsWith(PREFIX)) return { kind: 'text' };
      const afterPrefix = rest.slice(PREFIX.length);
      if (!afterPrefix) return final ? { kind: 'text' } : { kind: 'wait' };
      const name = NAME.exec(afterPrefix);
      if (!name) return { kind: 'text' };
      let end = PREFIX.length + name[0].length;
      if (rest[end] === '=') {
        end++;
        while (end < rest.length && !SPACE.test(rest[end])) end++;
      }
      if (end > MAX_MARK_LENGTH) return { kind: 'text' };
      // El nombre o el valor pueden seguir en el próximo fragmento.
      if (end === rest.length && !final) return { kind: 'wait' };
      return this.withTrailingSpace(start, start + end, final);
    }

    return { kind: 'text' };
  }

  /** La marca termina en `end`; también se quitan los espacios que la siguen (CA-2). */
  private withTrailingSpace(start: number, end: number, final: boolean): Match {
    let next = end;
    while (next < this.buffer.length && SPACE.test(this.buffer[next])) next++;
    if (next === this.buffer.length && !final) return { kind: 'wait' };
    return { kind: 'mark', mark: this.buffer.slice(start, end), end: next };
  }
}

/**
 * La versión de una sola pasada. Da exactamente lo mismo que unir todo lo que emite el filtro:
 * lo que se guarda es lo que se mostró (CA-2, CA-3).
 */
export function stripControlMarks(text: string): {
  text: string;
  marks: string[];
} {
  const filter = new ControlMarkFilter();
  const clean = filter.push(text) + filter.flush();
  return { text: clean, marks: filter.marks };
}
