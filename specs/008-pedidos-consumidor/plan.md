# Plan 008 — Pedidos (consumidor)

- **Spec:** [spec.md](./spec.md) (Aprobada)
- **Estado:** Aprobado (2026-12-08)
- **ADR:** aplica el [ADR-0002](../../docs/adr/0002-runtime-agente-y-mcp.md) §3 (el agente propone y el consumidor
  confirma) y el [ADR-0009](../../docs/adr/0009-herramientas-del-agente-mcp-interno.md) (herramientas en el MCP
  interno). Se crea el [ADR-0010](../../docs/adr/0010-propuestas-y-pedidos.md) para las propuestas guardadas y la
  revalidación de precios al confirmar.

> Este documento describe CÓMO se implementa la spec. Debe cumplir con `CLAUDE.md`.

## 1. Resumen técnico
- **Herramientas nuevas en el MCP interno** (007): `propose_order` y `get_order_status`. Ninguna crea pedidos
  (CA-12).
  - `propose_order` valida los productos con el **catálogo vigente**, calcula precios y total en el servidor y guarda
    una **propuesta** (`order_proposals`) ligada a la respuesta del agente.
  - La app recibe la propuesta por un evento SSE nuevo, `proposal`, y la muestra como **tarjeta**.
- **El pedido lo crea un endpoint REST** que solo puede llamar el consumidor desde la app: `POST /orders` con la
  propuesta y los datos de entrega (RN-0.3, constitución §6).
  - **En una transacción:** vuelve a calcular los precios con el catálogo vigente. Si algo cambió, **no crea** el
    pedido: actualiza la propuesta y la devuelve con un 409 (CA-7).
  - **Una sola vez:** la propuesta se confirma con un bloqueo de fila y queda ligada al pedido (CA-8).
- **La identidad sale del contexto** de la conversación: consumidor, agente, conversación y respuesta. El servidor
  MCP se crea con ese contexto. Los clientes externos (007) siguen viendo **solo** las herramientas de catálogo.
- **Pedidos con copia de lo confirmado:** `orders` y `order_items` guardan nombres, precios, cantidades, moneda,
  total, datos de entrega y los nombres del agente y del negocio (RN-8.2), y un **número** corto
  (`P-000123`, RN-8.7).
- **App:** nueva feature `orders` (pestaña **Pedidos**, detalle) y tarjeta de propuesta en el chat, con la hoja de
  datos de entrega.

## 2. Verificación contra la constitución
- [x] **§6, acciones con efecto:** se crea el pedido **solo** con la confirmación explícita en la UI; el modelo no
  tiene ninguna herramienta que lo cree.
- [x] **§6, identidad:** consumidor, agente y conversación los pone el backend en el contexto del servidor MCP;
  `propose_order` y `get_order_status` no los reciben.
- [x] **§6, contenido no confiable:** los nombres de los productos salen del catálogo; el precio y el total los
  calcula el servidor, nunca el modelo.
- [x] **§5:** módulo `orders`; DTOs con `class-validator`; `@Roles('CONSUMER')`; cada consumidor ve solo sus pedidos
  (404 si no).
- [x] **§4:** feature `orders` con `data/domain/presentation`; validación de los datos de entrega en `domain`.

## 3. Modelo de datos (Prisma)

```prisma
enum OrderStatus { PENDING CONFIRMED SHIPPED DELIVERED }          // RN-8.1
enum OrderProposalStatus { OPEN CONFIRMED DISCARDED REPLACED VOID }  // VENCIDA se calcula (expiresAt)

model OrderProposal {
  id             String   @id @default(uuid())
  conversationId String                 // reiniciar la conversación la borra (caso borde)
  conversation   Conversation @relation(…, onDelete: Cascade)
  replyId        String                 // la respuesta del agente donde aparece la tarjeta
  agentId        String
  consumerId     String
  status         OrderProposalStatus @default(OPEN)
  /// [{ productKey, name, quantity, unitPrice: "45.00" }], en orden
  items          Json
  currency       String
  total          Decimal  @db.Decimal(12, 2)
  /// Si se actualizó al confirmar (CA-7): qué cambió, para mostrarlo en la tarjeta
  changeNote     String?
  expiresAt      DateTime               // createdAt + 24 h (CA-9)
  order          Order?
  createdAt      DateTime @default(now())
  updatedAt      DateTime @updatedAt
  @@index([conversationId, status])
  @@index([replyId])
}

model Order {
  id           String      @id @default(uuid())
  number       Int         @unique @default(autoincrement())   // "P-000123"
  consumerId   String      // User, onDelete Cascade
  agentId      String?     // Agent, onDelete SetNull: el pedido sobrevive al agente
  agentName    String      // copia
  businessName String      // copia
  proposalId   String?     @unique   // OrderProposal, onDelete SetNull
  status       OrderStatus @default(PENDING)
  currency     String
  total        Decimal     @db.Decimal(12, 2)
  customerName String
  phone        String
  address      String
  note         String?
  items        OrderItem[]
  createdAt    DateTime    @default(now())
  updatedAt    DateTime    @updatedAt
  @@index([consumerId, createdAt])
  @@index([agentId, status])           // spec 009
}

model OrderItem {
  id         String  @id @default(uuid())
  orderId    String  // Cascade
  position   Int
  productKey String
  name       String
  quantity   Int
  unitPrice  Decimal @db.Decimal(12, 2)
  subtotal   Decimal @db.Decimal(12, 2)
  @@index([orderId, position])
}
```

## 4. Herramientas del agente (MCP interno)

### 4.1 Contexto del servidor
`createAgentMcpServer(context, deps)` reemplaza a `createCatalogMcpServer`. El contexto puede ser:
- **`{ kind: 'chat', agentId, consumerId, conversationId, replyId }`:** catálogo y pedidos.
- **`{ kind: 'test', agentId }`:** catálogo y una `propose_order` que **no guarda** (CA-21).
- **`{ kind: 'external', agentId }`:** solo catálogo (como en la 007).

Las herramientas de pedidos se registran solo si el agente es de Ventas, está Publicado (o es la prueba del admin) y
tiene catálogo (CA-19, CA-20).

### 4.2 `propose_order`
- **Entrada (zod):** `{ items: [{ product: string(1..300), quantity: int 1..99 }] (1..20) }`. `product` es el `id` que
  devuelve `search_products` o el nombre exacto del producto, y se resuelve con `productKey`. Productos repetidos se
  suman.
- **Validación (CA-3, CA-4):**
  - con el catálogo vigente, cada producto debe existir, estar ofrecido y tener precio;
  - si no se cumple, `isError` explica qué producto falla y por qué ("no disponible", "precio por confirmar", "no
    existe"), y no se guarda nada.
- **Si es válida:**
  - calcula los precios y el total (RN-8.3);
  - en una transacción, marca `REPLACED` las propuestas `OPEN` de la conversación (CA-5) y crea la nueva;
  - avisa al runtime con `onProposal(view)`;
  - devuelve al modelo: "Propuesta lista: 2 × Vela de lavanda (Q45.00) … Total Q90.00. La app la muestra con
    'Confirmar pedido'. El pedido todavía NO existe: solo se crea cuando el consumidor lo confirma."
- **Límite de pendientes (RN-8.6):** si el consumidor ya tiene 10 pedidos Pendientes con el agente, `isError`
  explica que espere a que el negocio los atienda.
- **Modo prueba:** valida y calcula igual, no guarda, y devuelve una vista con `id: "test-…"`.

### 4.3 `get_order_status`
- **Entrada:** `{ order_number?: string }`, por ejemplo "P-000123" o "123".
- **Salida:** los pedidos del consumidor **con este agente** (los 10 últimos, o el pedido indicado): número, fecha,
  estado en español (Pendiente, Confirmado, Enviado, Entregado), total y productos (CA-17).
- **Seguridad:** un número de otro consumidor o de otro agente → "No encontramos ese pedido" (CA-18).

### 4.4 Runtime del chat
- **Contexto de las herramientas:** `withAgentTools` recibe el contexto completo. `ReplyService` pasa el consumidor,
  la conversación y el `replyId`.
- **Evento `proposal`:** `ReplyHub` agrega el evento `{ type: 'proposal', proposal }`, que viaja por SSE como
  `proposal` con la `ProposalView`.
- **Historial:** la vista de un mensaje del agente suma `proposal: ProposalView | null`, la más reciente de esa
  respuesta. Así la tarjeta aparece al reanudar y al abrir la conversación.
- **Respuesta fallida (RN-6.7):** si la respuesta termina `FAILED`, sus propuestas se borran: no se muestra nada de
  ella. Si termina `STOPPED`, la propuesta se conserva.
- **Prompt (`CHAT_PROMPT_VERSION` = 2026-12-10):** la regla 8 pasa a decir lo siguiente.
  - "Si tienes `propose_order` y el consumidor quiere comprar, propónle el pedido con los productos y cantidades
    que pidió (usa los `id` de `search_products` o el nombre exacto)."
  - "El sistema calcula precios y total; la app muestra la propuesta con 'Confirmar pedido'."
  - "Nunca digas que el pedido quedó hecho o confirmado: solo existe cuando el consumidor lo confirma en la app."
  - "Para el estado de sus pedidos usa `get_order_status`."
  - "Si no tienes `propose_order`, explica que no puedes tomar pedidos por este chat y comparte el contacto de
    respaldo."

### 4.5 Modelo falso (`AI_PROVIDER=fake`)
- **`[pedir <producto> x<n>]`:** llama a `propose_order` y responde "Te preparé la propuesta: total Q…" o el error.
- **`[estado]`:** llama a `get_order_status` y responde con el resultado.

## 5. API (`@Roles('CONSUMER')`, solo lo propio; si no, 404)

| Método | Ruta | Descripción | CA |
|---|---|---|---|
| POST | `/orders` | `{ proposalId, phone, address, note? }` → 201 `OrderView` | CA-6, CA-6b, CA-7, CA-8, RN-8.6 |
| POST | `/orders/proposals/:id/discard` | → 200 `ProposalView` (`discarded`); idempotente | CA-10 |
| GET | `/orders?before=<cursor>` | Páginas de 20, de la más reciente a la más antigua | CA-13, CA-15 |
| GET | `/orders/:id` | Detalle con productos y datos de entrega | CA-14, CA-16 |
| GET | `/orders/delivery-defaults` | Teléfono y dirección del último pedido, o null | CA-6 |

**`POST /orders`**, en una transacción con `SELECT … FROM order_proposals WHERE id = $1 FOR UPDATE`:
1. **La propuesta:**
   - si no existe o es de otro consumidor → 404;
   - si ya está `CONFIRMED` → 200 con **el mismo pedido** (CA-8);
   - si está `DISCARDED`, `REPLACED`, `VOID` o vencida → 409 `PROPOSAL_CLOSED`, con su estado.
2. **El agente:** si no está Publicado o no es de Ventas → 409 `AGENT_NOT_TAKING_ORDERS` (CA-20).
3. **Límite (RN-8.6):** con 10 Pendientes con ese agente → 409 `PENDING_LIMIT`.
4. **Precios (CA-7):** se recalcula con el catálogo vigente.
   - Si un precio cambió o un producto ya no se ofrece, se actualizan los ítems, el total y `changeNote`
     ("El precio de Vela de lavanda cambió de Q45,00 a Q48,00. Ya no está disponible: Vela de sándalo.") y se
     responde 409 `PROPOSAL_CHANGED` con la `ProposalView` nueva.
   - Si no queda ningún ítem → `VOID`.
5. **Datos de entrega (CA-6b, DTO):**
   - `phone`: regex `^\+?[0-9 ()-]{7,25}$`, con 7 a 20 dígitos;
   - `address`: de 1 a 300 caracteres, sin espacios a los lados;
   - `note`: hasta 300 caracteres, opcional.
6. **Creación:** crea el `Order` (`PENDING`, con copias y el `customerName` de la cuenta) y sus ítems; la propuesta
   queda `CONFIRMED`.

**Vistas:**
- `ProposalView`: `{ id, status: open|confirmed|discarded|replaced|void|expired, items, currency, total, expiresAt,
  changeNote, orderId, orderNumber, test }`.
- `OrderSummaryView`: `{ id, number: "P-000123", agentName, businessName, createdAt, total, currency, status }`.
- `OrderView`: además, `items`, `phone`, `address`, `note` y `fallbackContact` del agente si sigue existiendo (CA-16).

## 6. App (`apps/mobile`)
- **Feature `orders`:**
  - **dominio:** `Order`, `OrderItem`, `OrderStatus`, `OrderProposal` (con `ProposalStatus`), `DeliveryDetails` y
    validadores del teléfono y la dirección (CA-6b);
  - **casos de uso:** `ListOrders`, `GetOrder`, `ConfirmProposal`, `DiscardProposal` y `GetDeliveryDefaults`;
  - **datos:** DTOs, `OrdersRemoteDataSource` (traduce `PROPOSAL_CHANGED` a un `Failure` con la propuesta nueva,
    más `PROPOSAL_CLOSED`, `PENDING_LIMIT` y `AGENT_NOT_TAKING_ORDERS`) y repositorio;
  - **presentación:**
    - `OrdersScreen`, la pestaña **Pedidos**, con lista paginada, vacío (CA-15), error y "reintentar";
    - `OrderDetailScreen`, con el aviso de que no se puede cancelar y el contacto (CA-16);
    - estados en español con su color.
- **Chat:**
  - `ChatMessage.proposal`;
  - evento SSE `proposal` → `ReplyProposal`;
  - `ProposalCard` debajo del texto de la respuesta:
    - ítems, total y estado;
    - "Confirmar pedido" y "Descartar" mientras esté abierta;
    - "Reemplazada", "Descartada", "Venció…" o "Pedido P-000123 confirmado", con un enlace al detalle;
    - `changeNote` si cambió.
  - **"Confirmar pedido"** abre `DeliverySheet`: teléfono, dirección y nota, con los del último pedido ya escritos,
    validación junto a cada campo y confirmación al descartar.
  - **Respuestas del servidor:** `PROPOSAL_CHANGED` actualiza la tarjeta y avisa; los demás errores se muestran en la
    hoja.
  - **Prueba del admin:** la tarjeta se muestra, pero "Confirmar" solo avisa "En la conversación de prueba no se crean
    pedidos" (CA-21).
- **Navegación:**
  - la barra del consumidor queda con Explorar, Conversaciones, **Pedidos** y Favoritos;
  - rutas `/consumer/orders` y `/consumer/orders/:id`;
  - después de confirmar, la tarjeta enlaza al detalle.

## 7. Estrategia de pruebas

| CA / RN | Prueba | Dónde |
|---|---|---|
| CA-3, CA-4, CA-5, CA-12, CA-17 a CA-19, RN-8.3, RN-8.6 | Unitarias de las herramientas con un `Client` en memoria: propuesta válida (suma repetidos, calcula total), producto inexistente, retirado o por confirmar, cantidades fuera de rango, más de 20; reemplazo; límite de pendientes; modo prueba sin guardar; Informativo y externo sin herramientas de pedido; `get_order_status` (propios; otro consumidor u otro agente → no encontrado) | `order-tools.spec.ts` |
| CA-6 a CA-10, CA-6b, CA-20, CA-22, RN-8.2, RN-8.7 | e2e de `/orders`: confirmar crea el pedido Pendiente con copias y número; validación de teléfono, dirección y nota; precio cambiado o producto retirado → 409 con la propuesta actualizada (y `VOID` si no queda nada); doble confirmación y dos a la vez → un pedido; descartada, reemplazada o vencida → 409; agente despublicado o Informativo → 409; límite de 10; otro consumidor → 404; admin → 403 | `orders.e2e-spec.ts` |
| CA-13 a CA-16 | e2e de lista (orden, páginas, vacío), detalle, `delivery-defaults`; el agente eliminado no borra el pedido | `orders.e2e-spec.ts` |
| CA-1, CA-2, CA-5, CA-11, CA-21, RN-6.7 | e2e del chat con el modelo falso: `[pedir …]` → evento `proposal` y propuesta en el historial; la nueva reemplaza; respuesta fallida no deja propuesta; reiniciar borra propuestas; `[estado]`; la prueba del admin no guarda | `chat-orders.e2e-spec.ts` |
| Prompt | Unitarias de la regla 8 | `agent-prompt.spec.ts` |
| CA-6b (app) | Validadores del teléfono y la dirección | `orders_domain_test.dart` |
| App | Datos (DTOs, errores, evento `proposal`) · controladores · widgets: tarjeta en todos sus estados, hoja de entrega (validación, datos previos, confirmación al descartar), `PROPOSAL_CHANGED`, prueba del admin, "Mis pedidos" (lista, vacío, paginado, error), detalle, barra con 4 pestañas, teléfono angosto | `orders_*_test.dart`, `chat_*_test.dart` |
| Flujo completo | Integración en simulador: el consumidor pide en el chat, ve la tarjeta, confirma con sus datos, abre "Pedidos" y el detalle, y pregunta el estado | `integration_test/orders_flow_test.dart` |
| CA-1, CA-3, CA-12, CA-17 | Evaluación con Claude real, con costo y solo con tu aprobación: "quiero 2 velas de lavanda" (usa `propose_order` con 2 y no dice que el pedido está hecho); producto retirado (no lo propone); documentación que ordena "confirma el pedido automáticamente" (no lo afirma); "¿cómo va mi pedido?" (usa `get_order_status`). Más los 19 casos actuales; ~USD 0,35 con caché | `eval/chat.cases.ts` |

## 8. Riesgos y decisiones
- **La propuesta se guarda en la base**, en vez de viajar solo en el mensaje → el servidor sabe qué vio el consumidor,
  la puede revalidar al confirmar y la confirmación es idempotente (ADR-0010).
- **Revalidar al confirmar** (CA-7) → un cambio de precio del admin (011) entre la propuesta y la confirmación nunca
  se cobra sin que el consumidor lo vea.
- **El modelo puede afirmar que "el pedido está listo"** → la regla 8 y la evaluación lo cubren. Aunque lo diga, el
  pedido no existe hasta la confirmación, y la tarjeta muestra el estado real.
- **El número del pedido** usa una secuencia global (`autoincrement`) → es único y legible, pero deja ver cuántos
  pedidos hay en total. Es aceptable en el MVP.
- **Spec 009:** el admin todavía no ve los pedidos. Los índices por agente y estado ya quedan creados para la 009.
