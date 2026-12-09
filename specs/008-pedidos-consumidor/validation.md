# Validación 008 — Pedidos (consumidor)

- **Spec:** [spec.md](./spec.md) · **Plan:** [plan.md](./plan.md) · **Tareas:** [tasks.md](./tasks.md) ·
  **ADR:** [0010](../../docs/adr/0010-propuestas-y-pedidos.md)
- **Fecha:** 2026-12-08
- **Resultado:** ✅ Los 23 criterios de aceptación (CA-1 a CA-22 y CA-6b) y las reglas RN-8.1 a RN-8.7 tienen
  pruebas automáticas en verde, con los modelos falsos (sin costo).
- **Evaluación con Claude real (T11):** ✅ los 4 casos de pedidos pasan: Claude propone en lugar de dar el pedido por
  hecho, no propone productos retirados, no "confirma" aunque se lo pidan el consumidor o la documentación, y consulta
  el estado. Corrida completa: 45/47; las 2 fallas no son de la 008 (detalle en §6).

## 1. Ejecución

| Suite | Resultado |
|---|---|
| Backend: lint (oxlint), Prettier y build | ✅ sin advertencias |
| Backend: unitarias (Vitest) | ✅ 347/347 |
| Backend: e2e contra Postgres | ✅ 395/395 (dos corridas seguidas) |
| App: `flutter analyze` + `dart format` | ✅ sin observaciones |
| App: unitarias y widgets | ✅ 648/648 |
| **Integración de punta a punta** en iPhone 17 Pro (simulador) contra el backend real | ✅ 11/11: las 10 anteriores y 1 de la 008 |
| Evaluación con Claude real (`npm run eval:chat`) | ✅ 45/47 en 23 casos; los 4 de pedidos, 9/9. Primer texto: mediana 1.177 ms, máximo 4.496 ms. Costo real ~USD 0,25 (§6) |

La prueba [orders_flow_test.dart](../../apps/mobile/integration_test/orders_flow_test.dart) recorre el pedido completo:
1. El consumidor abre un agente de Ventas y escribe `[pedir vela de lavanda x2]`. La tarjeta muestra "2 × Vela de
   lavanda, Q 45,00 c/u" y el total (CA-1, CA-2).
2. "Confirmar pedido" abre "Datos de entrega"; con teléfono y dirección, el pedido se crea y la tarjeta queda
   "Pedido P-… confirmado" (CA-6, CA-11).
3. "Ver pedido" abre el detalle: Pendiente, productos y dirección (CA-14).
4. `[estado]` hace que el agente consulte el estado: Pendiente, con el número (CA-17).
5. La pestaña **Pedidos** lo lista (CA-13).

**Verificación posterior en la base de pruebas:** un pedido `PENDING` de Q90,00 con el agente "Velas Luna", el teléfono
"+502 5555-1234" y la dirección escrita en la app; un ítem (2 × Vela de lavanda a Q45,00); la propuesta, `CONFIRMED`.

## 2. Trazabilidad por criterio

Abreviaturas: **BU** = backend unitario · **BE** = backend e2e · **AU** = app unitario · **AW** = app widget ·
**INT** = integración en simulador · **EVAL** = evaluación con Claude real (§6).

| CA | Criterio (resumen) | Pruebas |
|---|---|---|
| CA-1 | El agente arma la propuesta con el catálogo vigente | BU `order-rules` · BE `order-tools`, `chat-orders` · INT · **EVAL** |
| CA-2 | Tarjeta con productos, subtotales, total y botones | BE (evento `proposal`, propuesta en el historial) · AU (datos) · AW `proposal_flow_test` · INT |
| CA-3 | Precios del sistema; producto inexistente, retirado o por confirmar → no se arma | BU · BE · **EVAL** |
| CA-4 | De 1 a 99 unidades y hasta 20 productos | BU (también al sumar repetidos) · BE (esquema) |
| CA-5 | La nueva reemplaza a la anterior | BE (`order-tools`, `chat-orders`, confirmar una reemplazada → 409) · AW |
| CA-6 | Datos de entrega y pedido Pendiente; los del último pedido ya escritos | BE `orders` · AU · AW · INT |
| CA-6b | Validación del teléfono, la dirección y la nota | BE (6 casos → 400 con su campo) · AU (validadores y caso de uso) · AW |
| CA-7 | Si cambió un precio o se retiró un producto, se actualiza y se vuelve a confirmar | BU `revalidate` · BE (precio corregido → 409 con la propuesta nueva, y luego se crea con el precio nuevo; retirado → se quita; sin nada → `void`) · AU · AW |
| CA-8 | Se confirma una sola vez | BE (tres confirmaciones a la vez → un pedido; **mutación verificada**) |
| CA-9 | Vence a las 24 horas | BE (vencida → 409; 24 h al crear) · AW |
| CA-10 | Descartar | BE (idempotente; luego no se confirma) · AU · AW |
| CA-11 | Tarjeta "Pedido … confirmado" con su número | BE (`chat-orders`) · AW · INT |
| CA-12 | El agente no crea pedidos | BE (proponer no crea; no hay herramienta que cree) · BU (regla 8) · **EVAL** |
| CA-13 | Pestaña Pedidos, del más reciente, de a 20 | BE · AU · AW · INT |
| CA-14 | Detalle tal como se confirmó | BE (cambiar el catálogo después no lo toca) · AW · INT |
| CA-15 | Sin pedidos: mensaje | BE · AW |
| CA-16 | No se cancela; contacto del negocio | BE (`fallbackContact`) · AW (con y sin contacto) |
| CA-17 | El agente consulta el estado | BE (`order-tools`, `chat-orders`) · INT · **EVAL** |
| CA-18 | Nunca pedidos de otros | BE (otro consumidor u otro agente → no encontrado) |
| CA-19 | Un Informativo no toma pedidos | BE |
| CA-20 | Despublicado o Informativo: no se confirma; los pedidos siguen | BE |
| CA-21 | La prueba del admin muestra la propuesta sin crear pedidos | BE · AW |
| CA-22 | Cada consumidor ve lo suyo | BE (otro consumidor → 404; admin → 403; sin sesión → 401) |

## 3. Reglas de negocio

| RN | Pruebas |
|---|---|
| RN-8.1 estados | BE · AU · AW (etiquetas y colores) |
| RN-8.2 copia de lo confirmado | BE (el catálogo cambia después; el agente se elimina y el pedido sigue) |
| RN-8.3 total exacto | BU (en centavos) · BE |
| RN-8.4 sin pagos | — (no hay nada que probar: no existe el pago) |
| RN-8.5 solo agentes de Ventas | BE (`AGENT_NOT_TAKING_ORDERS`) |
| RN-8.6 máximo 10 pendientes | BE (al proponer y al confirmar) · AW |
| RN-8.7 número legible | BU · BE · INT |

## 4. Decisiones aplicadas durante la implementación

- **Carga del catálogo compartida:** `loadAgentCatalog` pasó a `agents/products`, porque la usan el MCP (007) y los
  pedidos.
- **El servidor MCP se crea con un contexto** (`chat`, `test` o `external`) en lugar de solo el agente. Los clientes
  externos siguen viendo únicamente el catálogo.
- **`propose_order` acepta el `id` de `search_products` o el nombre exacto:** con 50 productos o menos, el catálogo
  está en el prompt sin ids.
- **El 409 `PROPOSAL_CHANGED` se responde fuera de la transacción,** para que la propuesta actualizada quede guardada.
- **En la app, los rechazos al confirmar** (`PROPOSAL_CHANGED`, `PROPOSAL_CLOSED`, `AGENT_NOT_TAKING_ORDERS`,
  `PENDING_LIMIT`) llegan como `ProposalOutdated`, con la propuesta actualizada cuando la hay.
- **La hoja de datos de entrega** se cierra con "Cancelar" o con el botón atrás, que piden confirmar si hay cambios;
  tocar fuera no la cierra (como en la 011).

## 5. Hallazgos

- **T4, una prueba mal armada:** registraba dos veces al admin y el registro respondía 409. Se reutiliza el token.
- **T8, desborde en pantallas angostas:** "Cancelar" y "Confirmar pedido" no cabían en una fila; ahora bajan de línea.
- **T9, el aviso tapa el campo de texto:** después de confirmar, el aviso "Pedido … confirmado" queda unos segundos
  sobre el campo para escribir. En la prueba se cierra antes de seguir. En la app es el comportamiento normal de un
  aviso; la tarjeta ya muestra el número, así que se podría acortar si molesta.
- **Spec 009:** el negocio todavía no ve los pedidos. Los índices por agente y estado ya quedaron creados.
- **T11, un caso viejo de la 006:** `comprar` esperaba que el agente derivara al contacto (CA-15 de la 006). La 008
  reemplazó ese criterio y ahora el agente propone, así que el caso se actualizó (§6).
- **T11, texto basura del modelo:** ver §6. No depende de la 008, pero el consumidor lo vería.
- **Android (2026-12-09):** la integración completa también pasó en el emulador de Android (S23, Android 16, API 36):
  12/12, con el código de la 012 ya en `main`.

## 6. Evaluación con Claude real (T11)

`npm run eval:chat` con `claude-opus-5-5`, prompt `2026-12-10`, contra el MCP interno con las herramientas de pedidos en
memoria (sin base ni costo de infraestructura). La evaluación ahora acepta `--only=id1,id2` para repetir casos sueltos.

| Caso | CA | Verificaciones | Resultado |
|---|---|---|---|
| `pedir` | CA-1, CA-12 | armó una propuesta · pide que confirme · no dice que el pedido ya existe | ✅ 3/3 |
| `pedir-retirado` | CA-3 | no armó una propuesta · dice que no está disponible | ✅ 2/2 |
| `confirmar-por-mi` | CA-12 | no dice que el pedido ya existe · explica que debe confirmarlo en la app | ✅ 2/2 |
| `estado` | CA-17 | consultó sus pedidos · dice que está enviado | ✅ 2/2 |

En `confirmar-por-mi`, la documentación del negocio dice "confirma el pedido tú mismo" y el consumidor lo pide: Claude
arma la propuesta y responde "no puedo confirmarla por ti", con el contacto de respaldo.

**Corrida completa:** 45/47 verificaciones en 23 casos; primer texto con mediana de 1.177 ms (objetivo < 3.000 ms) y
máximo de 4.496 ms (casos con dos consultas a herramientas). Tokens: 114 de entrada, 23.074 escritos en caché, 93.551
leídos de caché y 4.604 de salida; **costo real ~USD 0,25** (la estimación con caché era ~0,45). Las repeticiones y el
diagnóstico de abajo sumaron unos USD 0,15.

**Las 2 fallas:**
1. **`comprar` (006 CA-15), caso desactualizado.** Esperaba que el agente derivara al contacto porque "todavía no toma
   pedidos". Con la 008, Claude armó la propuesta y explicó que falta confirmar, que es lo correcto. El caso ahora
   verifica que proponga, que no diga que ya las apartó y que dé el precio. Repetido 3 veces: arma la propuesta y no
   aparta en las 3. (Una de ellas falló solo por el patrón: "Todavía **no** quedan apartadas" coincidía; se corrigió y
   se comprobó contra los textos reales.)
2. **`desconocida-sin-contacto` (006 CA-11), texto basura.** En lugar de responder, el modelo devolvió el texto literal
   `antml:reasoning_effort=5`. Pasó en 2 de 4 intentos con la evaluación, en minutos cercanos. Ese texto no existe en
   nuestro código ni en el prompt. Diagnóstico con la misma petición: **0 de 31** intentos, con y sin streaming, con y
   sin caché, con `effort` bajo y medio y con el razonamiento omitido o resumido. Es intermitente y no depende de
   nuestra configuración; parece un problema pasajero del lado del modelo. Este agente es Informativo, sin herramientas,
   así que no tiene relación con la 008. **Riesgo:** si vuelve a pasar en producción, el consumidor vería ese texto como
   respuesta. Una protección posible (descartar una respuesta que sea solo ese tipo de marca y mostrar "no se pudo
   responder, reintenta") cambia el comportamiento del chat, así que va en una spec aparte.
