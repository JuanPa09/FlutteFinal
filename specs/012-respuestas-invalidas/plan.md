# Plan 012 — Protección contra respuestas inválidas del modelo

- **Spec:** [spec.md](./spec.md) (Aprobada)
- **Estado:** Aprobado

> Este documento describe CÓMO se implementa la spec. Debe cumplir con `CLAUDE.md`.

## 1. Resumen técnico
Todo pasa en el backend, en `ReplyHub`. Es el único lugar por el que pasan las respuestas del chat del consumidor y de
la conversación de prueba del admin (CA-9), con cualquier modelo (Claude o el falso). Tiene tres piezas:

1. **Un filtro de fragmentos:** una función pura con estado (`ControlMarkFilter`) que recibe los fragmentos del modelo
   y deja pasar solo el texto seguro. Se guarda lo que *podría* ser el comienzo de una marca hasta saber si lo es, así
   que la marca nunca sale, ni partida entre fragmentos (CA-1).
2. **El reintento:** si al terminar el texto limpio está vacío y no hubo propuesta de pedido, `ReplyHub` vuelve a
   llamar al productor **una vez**. Si vuelve a salir vacío, la respuesta falla con un código nuevo,
   `AI_INVALID_REPLY` (CA-4, CA-5).
3. **El registro:** un `warn` en los logs por cada caso, con datos que no son del consumidor (CA-8).

La app no cambia. Al terminar, reemplaza el texto por el que guardó el servidor, y los errores muestran el mensaje que
manda el servidor (006).

## 2. Verificación contra la constitución
- [x] **Flutter (§4):** sin cambios.
- [x] **Backend (§5):** en el módulo `chat`; sin endpoints nuevos.
- [x] **LLM y MCP (§6):** la salida del modelo se trata como no confiable también hacia el usuario. El reintento no
  ejecuta acciones con efecto: una respuesta con propuesta nunca se reintenta (CA-6), y la propuesta sigue necesitando
  la confirmación del consumidor.
- [x] **Secretos:** ninguno nuevo.

## 3. Modelo de datos
Sin cambios. El texto guardado ya es el limpio (CA-3), y un fallo se guarda como cualquier otro (`status = FAILED`,
`failureCode = AI_INVALID_REPLY`, sin texto, RN-6.7).

## 4. Filtro de marcas (`chat/control-marks.ts`)
- **Formas (RN-12.1):**
  - `antml:` seguido de un nombre (`[A-Za-z_][\w.-]*`) y opcionalmente `=valor` (hasta el siguiente espacio);
  - `<…>` y `</…>` (hasta el `>` de la misma línea).
  - Solo cuenta si `antml` empieza una palabra: al inicio, o después de un carácter que no sea letra, dígito ni `_`.
- **Espacios:** la marca se quita junto con los espacios y saltos de línea que la siguen, así no quedan líneas vacías
  sobrantes (CA-2). Los espacios del comienzo de la respuesta se guardan hasta que aparece el primer carácter visible:
  una respuesta que solo trae marcas y espacios no emite nada.
- **`ControlMarkFilter`:**
  - `push(delta)` devuelve el texto seguro para emitir. Retiene el final del búfer si es un prefijo posible de una
    marca (por ejemplo, `ant`, `<an`) o una marca todavía abierta (sin terminar el valor o sin `>`).
  - `flush()` al terminar entrega lo retenido que no era marca.
  - `marks` guarda las marcas quitadas, recortadas a 80 caracteres, para el registro.
  - Si algo retenido pasa de 200 caracteres sin cerrarse, se emite como texto: no era una marca.
- **`stripControlMarks(text)`:** la versión de una sola pasada, que se usa para el texto que se guarda. Las pruebas
  verifican que da lo mismo que unir todo lo que emite el filtro con fragmentos de cualquier tamaño.

## 5. `ReplyHub`
- `start(id, produce, persist, info)`: `info` agrega `{ kind: 'chat' | 'test', agentId }` solo para el registro.
- Por intento:
  - se crea un filtro nuevo y `onText` pasa por él;
  - `reply.text` acumula solo lo emitido;
  - la propuesta y la actividad siguen igual.
- Al terminar un intento sin abortar:
  - si `stripControlMarks(textoCrudo).trim()` está vacío y no hubo propuesta, y es el **primer** intento, se registra y
    se reintenta (RN-12.2). Durante el reintento la actividad sigue en "escribiendo";
  - si es el segundo, la respuesta falla con `AI_INVALID_REPLY`.
- **Uso de tokens:** se suman los dos intentos (el costo real), y se guardan como hoy.
- **Detener (CA-7):** si se aborta durante cualquier intento, el resultado es `STOPPED` con el texto limpio emitido. Si
  no se emitió nada, queda `STOPPED` sin texto, igual que una respuesta detenida antes de empezar a escribir (006).
- **Texto guardado:** exactamente lo emitido, sin marcas (CA-2, CA-3). *(Cambio en la implementación: no se recorta el final, porque la 006 exige que lo transmitido sea igual a lo guardado; ver validación §3.)*
- **Registro (CA-8):** `logger.warn` con un JSON: `{ event: 'reply_control_marks', replyId, kind, agentId, marks,
  attempt, action }`, donde `action` es `cleaned`, `retried` o `failed`. Sin texto del consumidor ni de la respuesta.

## 6. Errores
- `ChatFailureCode` suma `AI_INVALID_REPLY`.
- `failureMessage('AI_INVALID_REPLY')` devuelve "El agente no pudo responder. Intenta de nuevo." (CA-5). El límite
  diario se libera como en cualquier fallo (RN-6.4).

## 7. Modelo falso (`AI_PROVIDER=fake`)
- `[marca]` responde con una marca partida en varios fragmentos y después texto normal ("Respuesta con una marca
  quitada.").
- `[basura]` responde solo con marcas y espacios, en varios fragmentos. Como el reintento también responde basura,
  termina en `AI_INVALID_REPLY`.

## 8. Estrategia de pruebas
| CA | Tipo | Dónde |
|---|---|---|
| CA-1, CA-2, RN-12.1 | Unitarias | `control-marks.spec.ts`: formas, falsos positivos (`xantml:`, `a < b`, `<b>`, correos), espacios, marcas partidas, el texto en **todos los cortes posibles** de fragmentos, el límite de 200, `flush` |
| CA-4 a CA-7, RN-12.2 | Unitarias | `reply-hub.spec.ts`: basura y luego texto bueno → se recupera sin emitir basura; dos veces basura → `AI_INVALID_REPLY`; con propuesta → no reintenta; detener durante el reintento; uso sumado; registro sin texto |
| CA-1 a CA-5, CA-9 | e2e | `chat-control-marks.e2e-spec.ts` con el modelo falso: `[marca]` → el SSE no trae `antml:` y lo guardado está limpio; `[basura]` → error `AI_INVALID_REPLY`, nada guardado y el límite liberado; lo mismo en la conversación de prueba |
| CA-3 | e2e | Después de `[marca]`, el siguiente turno no lleva la marca en el historial que recibe el modelo |
| CA-8 | Unitarias | El registro tiene la marca y la acción, y no el texto |

No hay evaluación con Claude real: el fallo no se reproduce a voluntad (008, §6).

## 9. Riesgos y decisiones
- **Demora en el streaming:** solo se retienen los caracteres que podrían ser una marca, normalmente 0 y como mucho
  unos 20. No se nota.
- **Un falso positivo** quitaría `antml:algo` escrito a propósito. Es improbable y queda en el registro (spec, §6).
- **Costo del reintento:** a lo sumo una llamada más, solo en este caso raro.
- **No hace falta un ADR:** es un cambio acotado a `ReplyHub` y no cambia la arquitectura.
