# Tareas 007 — MCP interno

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|test|chore(mcp|chat|mobile): … [spec-007]`. Las pruebas automáticas usan los modelos
> falsos; la evaluación con Claude real (T10) tiene costo y se corre solo con aprobación.

## Backend (`apps/backend`)
- [x] **T1** — Dependencia `@modelcontextprotocol/sdk` 1.32.2; `CatalogToolsService`: búsqueda y detalle sobre el catálogo vigente + tests · CA-1 a CA-4, RN-7.1, RN-7.5
- [x] **T2** — Servidor MCP por agente (`createCatalogMcpServer`) y `McpClientFactory` en memoria + tests con un `Client` · CA-5 a CA-8, CA-17
- [x] **T3** — `/mcp/agents/:agentId` por Streamable HTTP sin sesión, con acceso por rol + e2e con el cliente del SDK · CA-16, CA-17
- [x] **T4** — Ciclo de herramientas en `ClaudeChatModel` (límite, `tool_choice: none`, errores, detener, actividad) + tests · CA-9 a CA-12
- [x] **T5** — Runtime: herramientas en el chat y la prueba del admin, evento SSE `activity`, prompt 2026-12-09 (umbral de 50), modelo falso con `[buscar …]` + e2e · CA-3, CA-5, CA-6, CA-9, CA-13 a CA-15

## App (`apps/mobile`)
- [x] **T6** — Evento `activity` (datos, dominio, controladores del chat y de la prueba) + tests · CA-9
- [x] **T7** — "Consultando el catálogo…" en el chat y en la prueba del admin + tests · CA-9

## Validación
- [x] **T8** — Integración en simulador (paso `[buscar …]`), prueba manual con MCP Inspector documentada, README · todos
- [x] **T9** — `validation.md` y todas las suites · todos
- [ ] **T10** — Evaluación con Claude real (4 casos nuevos con 60 productos + los 15 actuales; estimación sin caché ~USD 0,62): **script listo**; falta la corrida, con tu aprobación · CA-1 a CA-4, CA-8, CA-10
