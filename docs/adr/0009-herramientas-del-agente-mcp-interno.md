# ADR-0009 — Herramientas del agente vía el MCP interno

- **Estado:** Aceptado
- **Fecha:** 2026-12-08
- **Spec:** [007 — MCP interno](../../specs/007-mcp-interno/spec.md) · amplía el [ADR-0002](0002-runtime-agente-y-mcp.md)

## Contexto
La spec 007 pide que el agente de Ventas consulte el catálogo vigente con herramientas. Las herramientas no pueden
recibir la identidad desde el modelo (constitución §6). El servidor tiene que ser un MCP real, al que también se puedan
conectar clientes externos con la sesión de la app. Las respuestas siguen siendo por streaming (ADR-0008) y se pueden
detener.

## Decisión
1. **Un servidor MCP por agente.** `createCatalogMcpServer(agentId)` crea un `McpServer` del SDK oficial con
   `search_products` y `get_product`, que ya tienen el `agentId` incorporado. Ninguna herramienta acepta un agente,
   un negocio ni un usuario como argumento.
2. **El chat es cliente de ese servidor dentro del mismo proceso**, con `InMemoryTransport.createLinkedPair()`. Se
   abre por respuesta y se cierra al terminar. Es el mismo servidor que ven los clientes externos, sin red ni
   autenticación interna de por medio.
3. **Clientes externos por Streamable HTTP sin sesión** en `/mcp/agents/:agentId`. El JWT de la app y las reglas de
   acceso de siempre aplican (el admin, a sus agentes; el consumidor, a los Publicados). GET y DELETE → 405.
4. **El ciclo de herramientas vive en `ClaudeChatModel`.** El backend arma `tool_use → tool_result` con un máximo de
   5 consultas por respuesta; después, la última llamada va con `tool_choice: none`, con un tope de 6 llamadas en
   total. Un fallo de herramienta vuelve como `is_error` y la respuesta sigue.
5. **Evento SSE `activity`** (`searching` / `writing`) para que la app muestre "Consultando el catálogo…". Entra en el
   `snapshot` de reanudar.
6. **Catálogo en el prompt hasta 50 productos;** con más, solo las herramientas.

## Alternativas consideradas
- **Llamar al MCP interno por HTTP desde el propio backend:** agrega red, autenticación interna y latencia, sin
  ventaja frente a la conexión en memoria.
- **Tool Runner del SDK de Claude:** encapsula el ciclo, pero el límite de consultas, el aviso a la app y la detención
  a mitad de una herramienta quedan más claros en un ciclo propio y corto.
- **Herramientas nativas sin MCP:** más simple, pero no cumple el requisito de un MCP interno real (ADR-0002).
- **HTTP con sesiones:** permitiría notificaciones del servidor, que estas herramientas no necesitan, a cambio de
  estado que limpiar.

## Consecuencias
- (+) La identidad la pone siempre el backend; un cliente externo no ve más que la app.
- (+) La 008 agrega sus herramientas (proponer pedido y estado del pedido) al mismo servidor.
- (−) Cada consulta suma una llamada a Claude: más latencia y costo, acotados por el límite de 5.
