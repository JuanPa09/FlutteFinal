# ADR-0002 — Runtime del agente y arquitectura MCP

- **Estado:** Aceptado (2026-12-08, con la spec 007; detalles en el [ADR-0009](0009-herramientas-del-agente-mcp-interno.md))
- **Fecha:** 2026-11-17

## Contexto
Cada agente responde con base en la documentación de su admin. Los agentes de Ventas deben crear pedidos y algunos
agentes deben usar servidores MCP de terceros. Además, el proyecto exige un **MCP interno** propio.

## Decisión

```
 App Flutter ──HTTPS/SSE──▶ Backend NestJS
                              │
                              ├─ ChatModule (runtime del agente)
                              │    ├─ arma el system prompt (config + documentación como datos)
                              │    ├─ llama a Claude (Messages API, streaming, tool use)
                              │    └─ actúa como CLIENTE MCP de:
                              │         ├─ MCP interno  (/mcp en el mismo backend)
                              │         └─ MCP externos (aprobados por el admin)
                              │
                              └─ McpModule = SERVIDOR MCP interno (Streamable HTTP)
                                   tools: search_products, get_product,
                                          propose_order, get_order_status
```

1. **El backend es el cliente MCP** de todos los servidores (interno y externos). Toma sus tools, se las pasa a
   Claude como herramientas y ejecuta el ciclo `tool_use → tool_result`.
   - Ventaja frente al *MCP connector* de la API de Claude (donde Anthropic se conecta directamente al MCP): funciona en
     local sin URL pública, y permite meter **puertas de confirmación** antes de acciones con efecto e **inyectar la
     identidad** del usuario en las llamadas.
2. **MCP interno** como módulo NestJS que expone `/mcp` con el SDK oficial. Es un servidor MCP real, que se puede
   probar con MCP Inspector y reutilizar en el futuro desde otros clientes.
3. **Confirmación de pedidos:** la tool `propose_order` no crea el pedido. Devuelve una propuesta que la app muestra
   como tarjeta. El pedido se crea en `Pendiente` solo cuando el consumidor toca "Confirmar" (endpoint REST normal).
4. **Modelo:** `claude-opus-5-5` por defecto (configurable por env), con streaming y pensamiento adaptativo.

## Alternativas consideradas
- **MCP connector de la API de Claude** para los MCP externos: menos código, pero sin control previo sobre acciones
  con efecto. Se puede reconsiderar en la spec 010.
- **Tools nativas sin MCP** para el catálogo/pedidos: más simple, pero no cumple el requisito de MCP interno.

## Consecuencias
- (+) Un único punto controla seguridad, identidad y confirmaciones.
- (−) El backend mantiene el ciclo de tool use (o usa el Tool Runner del SDK).
