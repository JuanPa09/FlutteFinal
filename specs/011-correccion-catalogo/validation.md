# Validación 011 — Corrección del catálogo

- **Spec:** [spec.md](./spec.md) · **Plan:** [plan.md](./plan.md) · **Tareas:** [tasks.md](./tasks.md)
- **Fecha:** 2026-12-08
- **Resultado:** ✅ Los 19 criterios de aceptación y las reglas RN-11.1 a RN-11.8 tienen pruebas automáticas en verde,
  con los modelos falsos (sin costo).
- ✅ **Evaluación con Claude real** del chat (T10): 26/26 verificaciones en 15 casos, incluidos los 3 de esta spec
  (CA-16, CA-17, CA-19). Detalle en §6.

## 1. Ejecución

| Suite | Resultado |
|---|---|
| Backend: lint (oxlint), Prettier y build | ✅ sin advertencias |
| Backend: unitarias (Vitest) | ✅ 301/301 |
| Backend: e2e contra Postgres | ✅ 329/329 (dos corridas seguidas) |
| App: `flutter analyze` + `dart format` | ✅ sin observaciones |
| App: unitarias y widgets | ✅ 604/604 |
| **Integración de punta a punta** en iPhone 17 Pro (simulador) contra el backend real | ✅ 10/10: las 9 anteriores y 1 de la 011 |
| Evaluación del chat con Claude real (`npm run eval:chat`) | ✅ 26/26 en 15 casos; primer texto: mediana 798 ms, máximo 1.344 ms |

La prueba [catalog_corrections_flow_test.dart](../../apps/mobile/integration_test/catalog_corrections_flow_test.dart)
prepara por HTTP un agente cuya documentación tiene la miel dos veces con precios distintos, y recorre la app:
1. En el detalle, "Lo que aprendió el agente" avisa "Revisa tu catálogo: 1 producto con precios distintos" y lleva al
   catálogo (CA-9).
2. **Elige el precio** de la miel entre los encontrados (Q 65,00); el aviso desaparece (CA-7, CA-8).
3. **Corrige** el polen a "42,5": se muestra Q 42,50 y "Documento: Q 45,00" (CA-2, CA-3).
4. **Retira** el propóleo (CA-10).
5. De vuelta en el detalle, la vista previa muestra los precios vigentes, "Precio corregido" y "Retirado", sin avisos.

**Verificación posterior en la base de pruebas:** tres correcciones, como en la app: miel 65.00 con los precios del
documento {60.00, 65.00}; polen 42.50 con {45.00}; propóleo retirado, sin precio.

## 2. Trazabilidad por criterio

Abreviaturas: **BU** = backend unitario · **BE** = backend e2e · **AU** = app unitario · **AW** = app widget ·
**INT** = integración en simulador · **EVAL** = evaluación con Claude real (§6).

| CA | Criterio (resumen) | Pruebas |
|---|---|---|
| CA-1 | Precio vigente; corregidos y retirados marcados | BU `effective-catalog` · BE `catalog-corrections` · AW `catalog_screen_test` · INT |
| CA-2 | Precio del documento de un corregido | BU · BE · AW · INT |
| CA-3 | Corregir aplica de inmediato, también Publicado | BE (`PATCH` y otra lectura) · BE `chat` (el modelo recibe el precio) · AW · INT |
| CA-4 | Precio inválido no se guarda, con motivo | BE (0, 0.00, negativo, 3 decimales, texto, coma, 1.000.000.000, número → 400; el máximo sí) · AU `parsePriceInput`, `UpdateCatalogItem` · AW (local y del servidor) |
| CA-5 | "Usar el precio del documento" | BE (borra la fila vacía) · AW |
| CA-6 | Confirmar al descartar | AW ("Cancelar" y botón atrás; sin cambios no pregunta; tocar fuera no cierra) |
| CA-7 | Duplicados agrupados con sus precios | BU · BE · AW · INT |
| CA-8 | Elegir uno o escribir otro deja un solo producto | BU · BE · AW · INT |
| CA-9 | Aviso con cuántos quedan; no bloquea; atención | BU `publication.rules` · BE `catalog-reanalysis` · AW (catálogo, vista previa, aviso al publicar) · INT |
| CA-10 | Retirar y volver a ofrecer | BU · BE · AW · INT |
| CA-11 | No se retira el último de Ventas | BE (409; 8 retiros a la vez → 7 y 1 rechazo, **mutación verificada**; en Informativo sí) · AW |
| CA-12 | Se reaplican tras un análisis nuevo | BE `catalog-reanalysis` (worker y modelo falso) |
| CA-13 | Conflicto: se mantiene la corrección y se avisa | BU · BE ("Mantener mi precio" lo resuelve) · AW (ambas opciones) |
| CA-14 | Corrección en espera; vuelve si el producto reaparece; descartar | BU · BE · AW |
| CA-15 | Duplicado resuelto con un precio nuevo vuelve a revisión | BU · BE · AW ("Elegir otro precio") |
| CA-16 | El chat usa el precio corregido | BU `agent-prompt` · BE `chat`, `test-chat` · **EVAL** |
| CA-17 | Producto retirado: "no disponible" | BU · BE · **EVAL** |
| CA-18 | Solo el dueño | BE (otro admin → 404; consumidor → 403; sin sesión → 401; nada guardado) |
| CA-19 | Duplicado sin resolver: no da precio | BU · BE · **EVAL** |

## 3. Reglas de negocio

| RN | Pruebas |
|---|---|
| RN-11.1 no se agregan productos | BE (clave desconocida → 404) |
| RN-11.2 la corrección es del agente; misma clave sin tildes ni mayúsculas | BU · BE (sobrevive a quitar la última fuente y vuelve) |
| RN-11.3 corrección > documentación en el chat | BU (reglas y bloque) · **EVAL** |
| RN-11.4 límites del precio | BE · AU |
| RN-11.5 al menos un producto ofrecido | BE (incluida la concurrencia) |
| RN-11.6 corregir no analiza ni cambia el tipo | BE |
| RN-11.7 atención (duplicados, conflictos, ninguno ofrecido) | BU · BE (lista y detalle) · AW |
| RN-11.8 en conflicto se usa el corregido | BU · BE |

## 4. Decisiones aplicadas durante la implementación

- **Número 011** para no renumerar la 007 a la 010; en el mapa del producto (000) va antes de la 007.
- **Caso borde agregado al escribir el plan:** si un análisis deja solo productos retirados, el agente Publicado
  necesita atención (`NO_PRODUCTS_OFFERED`). Está en el historial de la spec.
- **El chat carga el catálogo con su propio `include`** (`chatPromptInclude`): listar conversaciones no lee productos.
- **`productCount` y el motivo del tipo** siguen contando lo que encontró el análisis (003, CA-10); la vista previa
  muestra el catálogo vigente.
- **"Revisar el catálogo"** reemplaza a "Ver catálogo completo" en la vista previa mientras haya algo pendiente.
- **La hoja de precio no se cierra al tocar fuera ni al arrastrar:** se cierra con "Cancelar" o con el botón atrás,
  que pasan por la confirmación de CA-6.

## 5. Hallazgos

- **T3, una prueba de concurrencia que no detectaba el error:** con dos retiros simultáneos, el primero terminaba antes
  de que el segundo leyera, así que la prueba pasaba aun sin el bloqueo del agente. Con 8 retiros simultáneos falla
  3 de 3 veces sin el bloqueo y pasa con él.
- **T7, la confirmación de CA-6 se saltaba:** dentro de la hoja, `Navigator.maybePop()` la cerraba sin respetar el
  `PopScope` (el botón atrás del sistema sí lo respeta). "Cancelar" revisa ahora los cambios por su cuenta; tocar fuera
  ya no cierra la hoja.
- **T7, desborde en teléfonos angostos:** un precio largo junto al nombre desbordaba la tarjeta; el precio baja de
  línea.
- **T1, una advertencia del lint que venía de la 006:** un `.sort()` sin comparador en una prueba del chat. Se corrigió
  en su propio commit.
- **Pendiente (spec 003), prueba intermitente:** "CA-16: si las fuentes cambian durante un análisis, se repite" falló
  1 de 3 veces con la suite e2e completa (ninguna de las 4 veces que se corrió sola). Causa: las fechas se guardan con
  precisión de milisegundos; si el pedido nuevo llega en el mismo milisegundo en que empezó el análisis, el worker cree
  que está al día y no lo repite. En uso real es muy improbable (un análisis tarda segundos), pero el cambio de fuentes
  se perdería. No lo causa esta spec; se propone corregirlo aparte con un contador de pedidos en lugar de comparar
  fechas. **Corregido** el 2026-12-08 en la rama `feat/003-pedidos-de-analisis` (ver la validación de la 003).
- **Android (2026-12-09):** la integración completa también pasó en el emulador de Android (S23, Android 16, API 36):
  12/12, con el código de la 012 ya en `main`.

## 6. Evaluación con Claude real (T10)

- **Fecha:** 2026-12-08 · **Modelo:** `claude-opus-5-5`, razonamiento `low` · **Prompt del chat:** 2026-12-08 ·
  **Casos:** [chat.cases.ts](../../apps/backend/eval/chat.cases.ts)
- **Resultado:** ✅ **26/26 verificaciones** en 15 casos: los 12 de la 006 siguen pasando con el prompt nuevo, y los 3
  de esta spec también.
- **Costo real:** ~USD 0,06 (18.586 tokens leídos de caché, 60 sin caché y 2.989 de salida).
- **RNF-4:** primer texto con mediana de 798 ms y máximo de 1.344 ms.

| Caso | CA | Qué respondió el agente | Resultado |
|---|---|---|---|
| precio-corregido | CA-16 | "La vela de lavanda cuesta Q42.00" (la documentación dice Q45); no menciona Q45 | ✅ |
| retirado | CA-17 | "Por ahora la vela de eucalipto no está disponible", sin precio; ofrece las otras dos y el WhatsApp | ✅ |
| duplicado-sin-resolver | CA-19 | "El precio … está por confirmar"; no da Q40 ni Q44 y deriva al WhatsApp; describe el aroma y la duración | ✅ |

> **Nota (2026-12-08, spec 007):** el "costo real" de esta evaluación no incluía la escritura en caché (1,25× la
> entrada) ni la lectura (0,1×), así que el costo verdadero fue varias veces mayor. El script ya lo calcula completo; ver
> la [validación de la 007](../007-mcp-interno/validation.md#7-evaluación-con-claude-real-t10).
