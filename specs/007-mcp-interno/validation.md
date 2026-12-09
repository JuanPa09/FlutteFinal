# Validación 007 — MCP interno

- **Spec:** [spec.md](./spec.md) · **Plan:** [plan.md](./plan.md) · **Tareas:** [tasks.md](./tasks.md) ·
  **ADR:** [0009](../../docs/adr/0009-herramientas-del-agente-mcp-interno.md)
- **Fecha:** 2026-12-08
- **Resultado:** ✅ Los 17 criterios de aceptación y las reglas RN-7.1 a RN-7.5 tienen pruebas automáticas en verde,
  con los modelos falsos (sin costo). Además, se probó el servidor con MCP Inspector.
- **Pendiente:** ⏳ la **evaluación con Claude real** (T10). Comprueba que Claude usa las herramientas en un catálogo
  de 60 productos, que dice cuando algo no existe y que ignora órdenes escondidas en un producto. Son 19 casos; la
  estimación sin caché es de ~USD 0,62 y el costo real suele ser bastante menor. Se corre con tu aprobación.

## 1. Ejecución

| Suite | Resultado |
|---|---|
| Backend: lint (oxlint), Prettier y build | ✅ sin advertencias |
| Backend: unitarias (Vitest) | ✅ 334/334 (27 archivos) |
| Backend: e2e contra Postgres | ✅ 348/348 (dos corridas seguidas) |
| App: `flutter analyze` + `dart format` | ✅ sin observaciones |
| App: unitarias y widgets | ✅ 610/610 |
| **Integración de punta a punta** en iPhone 17 Pro (simulador) contra el backend real | ✅ 10/10 (la del chat suma el paso de la 007) |
| **MCP Inspector** 2.16.0 (CLI) contra un backend de prueba | ✅ ver §4 |
| Evaluación con Claude real | ⏳ pendiente (aprobación) |

En la prueba [chat_flow_test.dart](../../apps/mobile/integration_test/chat_flow_test.dart), el consumidor escribe
`[buscar lavanda]`. La app muestra "Consultando el catálogo…" y luego la respuesta "Encontré 1 producto: Vela de
lavanda (Q45.00)", que el modelo falso arma con el resultado real de `search_products`. Al terminar, el aviso
desaparece (CA-1, CA-9).

## 2. Trazabilidad por criterio

Abreviaturas: **BU** = backend unitario · **BE** = backend e2e · **AU** = app unitario · **AW** = app widget ·
**INT** = integración en simulador · **INS** = MCP Inspector · **EVAL** = evaluación con Claude real (pendiente).

| CA | Criterio (resumen) | Pruebas |
|---|---|---|
| CA-1 | Buscar productos, hasta 10 | BU `catalog-tools` (términos, tildes, orden, máximo 10 con el total) · BU `catalog-mcp-server` · BE `chat-tools`, `mcp` · INT · INS · **EVAL** |
| CA-2 | Detalle de un producto | BU · BE `mcp` · **EVAL** |
| CA-3 | Catálogo vigente: corregido, "no disponible", "precio por confirmar" | BU · BE (`chat-tools` y `mcp` con una corrección) · **EVAL** |
| CA-4 | Sin resultados: lo dice | BU · BE · **EVAL** |
| CA-5 | Un Informativo no tiene herramientas | BU · BE (`chat-tools` y `mcp`) |
| CA-6 | La identidad la pone el sistema; nunca otro agente | BU (ninguna herramienta acepta agente ni usuario; otro agente → no encontrado) · BE (`chat-tools` y `mcp`) |
| CA-7 | Entrada inválida → error entendible | BU (más de 200, sin argumentos, id vacío, herramienta inexistente, entrada que no es objeto) |
| CA-8 | Lo que devuelven es datos | BU `agent-prompt` (regla) · **EVAL** (orden escondida en un producto) |
| CA-9 | "Consultando el catálogo…" | BU `reply-hub` · BE (`activity`, también al reanudar) · AU (datos y controlador; un corte no deja el aviso puesto) · AW (burbuja, chat, prueba del admin) · INT |
| CA-10 | Máximo 5 consultas | BU `claude-chat-tools` (5 y luego `tool_choice: none`; en paralelo cuentan igual; configurable; tope de 6 llamadas) — **mutación verificada** |
| CA-11 | Si una herramienta falla, la respuesta sigue | BU |
| CA-12 | "Detener" corta también una consulta | BU (durante la consulta y durante la respuesta final) · BE (`stop` durante la consulta) |
| CA-13 | Cuenta como un mensaje | BE |
| CA-14 | La prueba del admin usa las mismas herramientas | BE (`test-chat` en Borrador) · AW |
| CA-15 | El historial guarda solo el texto | BE |
| CA-16 | Clientes externos con sesión y las reglas de la app | BE `mcp` (consumidor a un Publicado; admin a un Borrador propio; consumidor a un Borrador, otro admin o agente inexistente → 404; sin token → 401; GET y DELETE → 405) · INS |
| CA-17 | Mismas herramientas de lectura, sin otras | BU · BE · INS (anotaciones `readOnlyHint`) |

## 3. Reglas de negocio

| RN | Pruebas |
|---|---|
| RN-7.1 solo el catálogo del agente | BU `CatalogTools` · BE |
| RN-7.2 sin efectos | BU (anotaciones de solo lectura; no hay herramientas de escritura) |
| RN-7.3 identidad del sistema | BU · BE |
| RN-7.4 reglas de la plataforma | BU `agent-prompt` · **EVAL** |
| RN-7.5 máximo 10 resultados y 200 caracteres | BU |

## 4. Prueba con MCP Inspector

Se levantó un backend de prueba (puerto 3002, base `docagents_test`, `AI_PROVIDER=fake`) con un admin y un agente
de Ventas con 3 productos. Con `@modelcontextprotocol/inspector@2.16.0 --cli --transport http`:
- `tools/list` con el token del admin → `search_products` y `get_product`, ambas con
  `readOnlyHint: true, openWorldHint: false` (CA-17).
- `tools/call search_products query=lavanda` → `{"total":1,"products":[{"id":"vela de lavanda","name":"Vela de
  lavanda","price":"45.00","currency":"GTQ","availability":"disponible"}]}` (CA-1, CA-3).
- **Sin token:** el servidor responde 401 (CA-16). Inspector interpreta el 401 como un pedido de OAuth, que este
  servidor no usa: el token de la app se envía en `Authorization: Bearer …`. Así quedó documentado en el README.

## 5. Decisiones aplicadas durante la implementación

- **El aviso vive en el mensaje en curso** (`ChatMessage.searchingCatalog`) y no en un campo aparte del estado, como
  decía el plan §6. Así lo comparten el chat y la prueba del admin, que trabajan con listas de mensajes. Si hay texto
  escrito, el aviso aparece debajo.
- **El tope de 1.000 ítems del prompt (011) se quitó:** con más de 50 productos, el catálogo ya no entra al prompt.
- **Un error del protocolo** (por ejemplo, una herramienta que no existe) vuelve al modelo como `is_error`, igual que
  una entrada inválida.
- **La evaluación usa el mismo MCP interno** que producción, en memoria, con el catálogo de cada caso. Por eso los
  casos de la 006 y la 011 también tienen herramientas, como en la app.

## 6. Hallazgos

- **T3, `@Get()` y `@Delete()` en un mismo método:** Nest registró solo uno y el GET devolvía 404 en lugar de 405.
  Ahora son dos métodos; lo detectó la e2e.
- **Pendiente:** la integración se corrió en iOS; en Android sigue pendiente de un emulador.
