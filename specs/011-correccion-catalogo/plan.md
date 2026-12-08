# Plan 011 — Corrección del catálogo

- **Spec:** [spec.md](./spec.md) (Aprobada)
- **Estado:** Aprobado (2026-12-08)

> Este documento describe CÓMO se implementa la spec. Debe cumplir con `CLAUDE.md`.

## 1. Resumen técnico
- Las correcciones se guardan en una tabla propia, **`product_corrections`**, ligada al agente y no al análisis. Cada
  fila se identifica por la **clave del producto**: su nombre normalizado, con la misma regla que ya detecta duplicados
  en la 003 (RN-11.2).
- El **catálogo vigente** no se guarda: lo calcula una **función pura**, `effectiveCatalog(productos del análisis,
  correcciones)`, en cada lectura, igual que las reglas de publicación de la 004. Lo usan:
  - la pantalla del catálogo del admin;
  - la vista previa del catálogo en el detalle del agente;
  - los avisos de "Necesita atención";
  - el prompt del chat;
  - más adelante, el MCP interno (007) y los pedidos (008).
- Un análisis nuevo no toca las correcciones; la función las vuelve a aplicar sola (CA-12). Así no hay que acordarse
  de "reaplicar" en cada camino que cambia la instantánea vigente.
- Un solo endpoint de escritura (`PATCH`) corrige o restablece el precio, retira o vuelve a ofrecer, y descarta las
  correcciones en espera.
- El chat recibe un bloque nuevo con el **catálogo vigente**, que tiene prioridad sobre los precios de la
  documentación (RN-11.3).

## 2. Verificación contra la constitución
- [x] **Flutter (§4):** entidades y validación del precio en `domain`; la red pasa por repositorio, caso de uso y
  provider; los widgets no contienen reglas.
- [x] **Backend (§5):** el DTO se valida con `class-validator`; ruta `@Roles('ADMIN')`; solo el dueño (si no, 404,
  como en la 003).
- [x] **LLM (§6):** los nombres de los productos vienen de la documentación y son **no confiables**. Van dentro de su
  propio bloque, con las etiquetas neutralizadas, y el prompt los marca como datos.
- [x] **Secretos:** nada nuevo en la app.
- [x] **Calidad (§7):** pruebas unitarias de la función pura, e2e de los endpoints, widget tests por criterio,
  integración en simulador y evaluación con Claude real para el chat.

## 3. Modelo de datos (Prisma)

```prisma
/// Spec 011: correcciones del admin sobre el catálogo extraído. Pertenecen al agente (RN-11.2).
model ProductCorrection {
  id             String   @id @default(uuid())
  agentId        String
  agent          Agent    @relation(fields: [agentId], references: [id], onDelete: Cascade)
  /// productKey(name): minúsculas, sin tildes ni espacios repetidos
  nameKey        String
  /// Nombre visible al corregir; se muestra si el producto ya no aparece (CA-14)
  name           String
  /// null = sin corrección de precio (solo retirado)
  price          Decimal? @db.Decimal(12, 2)
  /// Precios que decía la documentación cuando el admin decidió ("60.00"), ordenados. Detectan CA-13 y CA-15
  documentPrices String[] @default([])
  withdrawn      Boolean  @default(false)
  createdAt      DateTime @default(now())
  updatedAt      DateTime @updatedAt

  @@unique([agentId, nameKey])
  @@map("product_corrections")
}
```

- **Invariante:** una fila existe solo si tiene `price` o `withdrawn = true`. Si una escritura deja las dos cosas
  vacías, la fila se borra.
- **`Agent.productCorrections`:** se borra en cascada con el agente (caso borde de la spec).
- **`productKey(name)`:** se mueve desde `analysis.postprocessor.ts` a `src/core/catalog/product-key.ts`, para que la
  usen la ingesta y el catálogo con la misma regla. No cambia su comportamiento.
- **Migración:** `prisma migrate diff`, revisada y aplicada con `migrate deploy` (como en las specs anteriores).

## 4. Catálogo vigente (`src/agents/products/effective-catalog.ts`)

```ts
effectiveCatalog(products: CatalogProductInput[], corrections: CorrectionInput[]): EffectiveCatalog
```

1. **Agrupar** los productos del análisis por `productKey(name)`, en el orden de su primera aparición. Cada grupo
   es un **ítem**. Sus `documentPrices` son los precios distintos del grupo, ordenados. Los textos (nombre,
   descripción, usos, precauciones y moneda) salen del primer producto que los tenga.
2. **Aplicar la corrección** del ítem, si existe:

   | Corrección | Precios del documento | `review` | Precio vigente |
   |---|---|---|---|
   | no hay | uno | `NONE` | el del documento |
   | no hay | varios | `DUPLICATE` (CA-7) | `null`: el chat no da precio (CA-19) |
   | con precio | iguales a `documentPrices`, o el documento ya dice el precio corregido | `NONE` | el corregido (CA-3, CA-8) |
   | con precio | distintos (uno o varios) | `CONFLICT` (CA-13, CA-15) | el corregido (RN-11.8) |

   `withdrawn` se copia de la corrección (CA-10). Un ítem retirado no cuenta como pendiente de revisión.
3. **En espera (CA-14):** las correcciones cuya clave no está en ningún ítem.
4. **Resumen:** `offered` (ítems no retirados), `duplicates`, `conflicts` y `waiting`.

Las comparaciones usan los precios como texto con 2 decimales (`"45.00"`), nunca como flotantes.

## 5. API

Todas con `@Roles('ADMIN')`; un agente ajeno o inexistente → 404 "No encontramos este agente" (003, CA-20).

| Método | Ruta | Descripción | CA |
|---|---|---|---|
| GET | `/agents/:id/catalog` | **Cambia de forma:** `{ currency, items: CatalogItemView[], waiting: WaitingCorrectionView[], summary }` | CA-1, CA-2, CA-7, CA-9, CA-13, CA-14 |
| PATCH | `/agents/:id/catalog/items` | `{ key, price?: string \| null, withdrawn?: boolean }` (al menos uno). Responde el catálogo completo | CA-3 a CA-5, CA-8, CA-10, CA-11, CA-13, CA-14 |

```ts
interface CatalogItemView {
  key: string; name: string;
  price: string | null;          // vigente; null = duplicado sin resolver
  documentPrices: string[];      // lo que dice la documentación (CA-2, CA-7, CA-13)
  corrected: boolean; withdrawn: boolean;
  review: 'NONE' | 'DUPLICATE' | 'CONFLICT';
  currency: string | null; description: string | null; uses: string | null; precautions: string | null;
}
interface WaitingCorrectionView { key: string; name: string; price: string | null; withdrawn: boolean }
```

**Reglas del `PATCH`**, en una transacción con `SELECT … FROM agents WHERE id = $1 FOR UPDATE`, para que dos retiros
simultáneos no dejen el catálogo vacío:
- **`price: "45.50"`:** la cadena debe cumplir `^\d{1,9}(\.\d{1,2})?$` y ser mayor que 0; si no, 400
  `VALIDATION_ERROR` con "El precio debe ser mayor que 0 y tener hasta 2 decimales" (CA-4, RN-11.4). Se guarda con
  `documentPrices` = los precios actuales del ítem. Así, "Elegir el precio" (CA-8) y "Mantener mi precio" (CA-13) son
  la misma operación.
- **`price: null`:** quita la corrección de precio. Es "Usar el precio del documento" (CA-5, CA-13).
- **`withdrawn: true`:** si el tipo efectivo es Ventas y el ítem es el último ofrecido → 409 `LAST_PRODUCT`: "No
  puedes retirar el último producto. Si ya no quieres vender, cambia el agente a Informativo." (CA-11).
- **`withdrawn: false`:** vuelve a ofrecer el producto (CA-10).
- **Clave desconocida** → 404 `PRODUCT_NOT_FOUND`: "Este producto ya no está en el catálogo".
- **Corrección en espera:** solo acepta descartarla (`{ price: null, withdrawn: false }`, CA-14); cualquier otra
  escritura → 409 `PRODUCT_NOT_IN_DOCUMENT`.
- **Análisis en curso:** no bloquea. La corrección se guarda y se aplica también al resultado nuevo (caso borde).
- **Último cambio:** gana el último que se guarda (caso borde de dos teléfonos).

**Cambios en las vistas existentes:**
- **Detalle del agente:** `analysis.productsPreview` pasa a ser los 3 primeros `CatalogItemView` vigentes. Se agrega
  `analysis.catalogReview` con `{ duplicates, conflicts, waiting }` para el aviso de la sección "Lo que aprendió el
  agente". `productCount` y `typeReason` siguen contando lo que encontró el análisis (003, CA-10).
- **Atención (RN-11.7):** `AttentionReason` agrega `CATALOG_REVIEW` (duplicados o conflictos sin resolver) y
  `NO_PRODUCTS_OFFERED`. Solo cuentan si el agente está Publicado y su tipo efectivo es Ventas, y se calculan en la
  lista y en el detalle con un `select` acotado (nombre y precio de los productos y las correcciones).
- **Publicación:** sin requisitos nuevos (P5: no bloquea). `warnings` agrega `catalogReview` (número) para el aviso que
  no bloquea en la pantalla de publicar.

## 6. Chat (LLM)

### 6.1 Prompt (`CHAT_PROMPT_VERSION` = 2026-12-08)
- **Bloques del system:**
  1. reglas de la plataforma, que cambian;
  2. documentación (caché);
  3. **catálogo vigente**, nuevo y solo en agentes de Ventas, con su propio punto de caché porque cambia poco;
  4. configuración del agente.
- **Bloque del catálogo** (`catalogBlock`), dentro de `<catalogo_vigente>`, con una línea por ítem:
  - `- Jabón de avena: Q25.00`
  - `- Vela de lavanda: no disponible`
  - `- Miel de abeja 500 g: precio por confirmar`

  Los nombres pasan por `neutralizeTags`, que ahora también neutraliza `catalogo_vigente`. Tope: 1.000 ítems, el
  mismo de la 003.
- **Reglas de la plataforma:**
  - **regla 1:** "con base en la documentación y el catálogo vigente";
  - **regla nueva:** los precios y la disponibilidad del catálogo vigente **están por encima** de los de la
    documentación;
  - **"no disponible":** el agente dice que no está disponible por ahora, no da precio y ofrece otros productos o el
    contacto (CA-17);
  - **"precio por confirmar":** no da ningún precio, aunque la documentación lo tenga, y comparte el contacto
    (CA-19);
  - **regla 8:** "dale los precios del catálogo vigente".
- **Carga:** `chatAgentInclude` suma los productos del análisis vigente (nombre, precio y posición) y las
  correcciones. La prueba del admin usa lo mismo.

### 6.2 Modelo falso
Sin cambios. Las pruebas e2e revisan el **prompt** que recibe el `RecordingChatModel`: el precio corregido, "no
disponible" y "precio por confirmar".

### 6.3 Evaluación con Claude real (con costo; solo con tu aprobación)
`eval/chat.cases.ts` agrega 3 casos con un catálogo vigente distinto de la documentación:
- **precio corregido** (CA-16): responde Q42 y no Q45;
- **retirado** (CA-17): dice que no está disponible y no menciona su precio;
- **duplicado sin resolver** (CA-19): no da Q60 ni Q65 y comparte el contacto.

Además, se vuelven a correr los 12 casos de la 006 para confirmar que el cambio de prompt no rompió nada. Estimado:
~USD 0,06.

## 7. App (`apps/mobile`)

### 7.1 Dominio (`features/agents/domain`)
- **Entidades:**
  - `CatalogItem`: `key`, `name`, `price?`, `documentPrices`, `corrected`, `withdrawn`, `review` (`none`,
    `duplicate`, `conflict`), `currency?`, `description?`, `uses?`, `precautions?`;
  - `WaitingCorrection`;
  - `CatalogReview`: `duplicates`, `conflicts`, `waiting`;
  - `Catalog` pasa a `{currency, items, waiting}`.
- **Cambios en la vista previa:** `AgentAnalysis.productsPreview` pasa a `List<CatalogItem>` y se agrega
  `catalogReview`. `Product` deja de usarse y se elimina.
- **`parsePriceInput(String) → String?`** (CA-4): acepta "45", "45.5" y "45,50", y devuelve "45.50". Rechaza vacío,
  0, negativos, más de 2 decimales y 1.000.000.000 o más.
- **Casos de uso:** `UpdateCatalogItem(agentId, key, {price, withdrawn})` → `Catalog`.
- **`AttentionReason`:** agrega `catalogReview` y `noProductsOffered`, con sus textos.

### 7.2 Datos
- DTOs freezed de las vistas nuevas.
- `AgentsRemoteDataSource.updateCatalogItem` traduce `LAST_PRODUCT`, `PRODUCT_NOT_FOUND`,
  `PRODUCT_NOT_IN_DOCUMENT` y `VALIDATION_ERROR` a `Failure` con su mensaje.

### 7.3 Presentación
- **`catalogProvider`:** pasa a `AsyncNotifierProvider.autoDispose.family` con los métodos `setPrice`,
  `usePriceFromDocument`, `withdraw`, `offer` y `discardWaiting`. Cada uno reemplaza el estado con el catálogo que
  responde el servidor e invalida el detalle del agente, que tiene la vista previa y la atención.
- **`CatalogScreen`:**
  - **Avisos de arriba:** moneda, como hoy; "N productos con precios distintos: elige el precio" (CA-9);
    "N precios cambiaron en tu documentación" (CA-13); "N correcciones de productos que ya no están" (CA-14).
  - **Tarjeta de producto:** precio vigente.
    - **Corregido:** etiqueta "Precio corregido" y "Documento: Q50,00" (CA-1, CA-2).
    - **Retirado:** atenuada, con la etiqueta "Retirado" (CA-10).
    - **Menú:** "Corregir precio", "Usar el precio del documento", "Retirar" y "Volver a ofrecer".
  - **Duplicado (CA-7):** la tarjeta muestra "Precios encontrados: Q60,00 · Q65,00" y el botón "Elegir el precio".
  - **Conflicto (CA-13):** "Tu documento ahora dice Q50,00. Tu precio: Q45,00", con "Mantener mi precio" y "Usar el
    del documento".
  - **En espera (CA-14):** sección al final con "Ya no encontramos «X» en tu documentación" y "Descartar corrección".
- **Hoja "Corregir precio":**
  - campo con teclado decimal y prefijo de moneda;
  - en un duplicado, opciones con los precios encontrados y "Otro precio" (CA-8);
  - error junto al campo (CA-4);
  - si hay cambios sin guardar, cerrarla pide confirmación para descartarlos (CA-6).
- **Retirar el último producto:** muestra el mensaje del 409 (CA-11).
- **`knowledge_section`:** la vista previa usa los ítems vigentes, con la etiqueta de revisión, y muestra un aviso si
  `catalogReview` tiene pendientes.

## 8. Estrategia de pruebas

| CA / RN | Prueba | Dónde |
|---|---|---|
| CA-1, CA-2, CA-7, CA-12 a CA-15, RN-11.2, RN-11.8 | Unitarias de `effectiveCatalog`: agrupar; con y sin corrección; duplicados; conflicto con uno y con varios precios; el documento ya dice el precio corregido; en espera; retirado sin revisión; tildes y mayúsculas en la clave | `effective-catalog.spec.ts` |
| CA-3 a CA-5, CA-8, CA-10, CA-11, CA-14, CA-18 | e2e del `PATCH`: corregir, validar, restablecer, elegir en un duplicado, retirar, el último → 409, dos retiros a la vez (uno 409), descartar en espera, clave desconocida, borrar la fila vacía, otro admin → 404, consumidor → 403 | `catalog-corrections.e2e-spec.ts` |
| CA-12 a CA-15, casos borde | e2e con el worker y el modelo falso: corregir, cambiar la fuente y volver a procesar; la corrección sigue; precio cambiado → conflicto; producto quitado → en espera y vuelve; solo retirados → `NO_PRODUCTS_OFFERED` | `catalog-corrections.e2e-spec.ts` |
| RN-11.7 | Unitarias de `attentionReasons` con los motivos nuevos; e2e de la lista y el detalle | `publication.rules.spec.ts`, e2e |
| CA-16, CA-17, CA-19, RN-11.3 | Unitarias de `catalogBlock` y de las reglas; e2e: el `RecordingChatModel` recibe el precio corregido, "no disponible" y "precio por confirmar" | `agent-prompt.spec.ts`, `chat.e2e-spec.ts` |
| CA-16, CA-17, CA-19 | Evaluación con Claude real (§6.3) | `eval/chat.cases.ts` |
| CA-4 | `parsePriceInput` | `catalog_usecases_test.dart` |
| CA-1 a CA-14 (UI) | Widgets: etiquetas, avisos, hoja de precio con validación y confirmación al salir, duplicado con opciones, conflicto, retirado, en espera, error del último producto | `catalog_screen_test.dart` |
| — | Datos: DTOs y errores | `agents_data_test.dart` |
| Flujo completo | Integración en simulador: un agente con un precio repetido, resolverlo, corregir otro precio, retirar un producto y verlo en la vista previa | `integration_test/catalog_corrections_flow_test.dart` |

Las pruebas actuales de la 003, la 004 y la 006 que usan el catálogo o `productsPreview` se actualizan a la forma
nueva.

## 9. Riesgos y decisiones
- **Calcular en cada lectura en vez de guardar el catálogo corregido** → nunca queda desactualizado y no hay que
  tocar el worker de la 003. Costo: la lista de agentes carga nombre y precio de los productos de cada agente para
  calcular la atención. Con el tope de 1.000 productos y pocos agentes por admin, es aceptable. Si se vuelve lento, se
  guarda un contador al terminar cada análisis y cada corrección.
- **La clave es el nombre normalizado** → si la documentación renombra un producto ("Miel 500 g" → "Miel de abeja
  500 g"), la corrección queda en espera (CA-14) y el admin la ve. Es preferible a aplicarla a un producto que quizá
  no es el mismo.
- **Un solo `PATCH`** → "Elegir el precio", "Mantener mi precio" y "Corregir precio" son la misma operación, así que
  hay una sola regla que probar.
- **El catálogo entra al prompt** → el texto del bloque aumenta en agentes con muchos productos (unos 15.000 tokens
  con 1.000). Por eso lleva su propio punto de caché y solo se envía en agentes de Ventas.
- **No hace falta un ADR:** es un cálculo más sobre el modelo de la 003 y no cambia el stack ni la arquitectura.
